/*
 * arduino_hil_piper16.ino
 *
 * Controlador longitudinal e latero-direcional do Piper J-3 Cub 1/6 (Item 8 - EA-291)
 * Discretizado por Tustin (bilinear) a 50 Hz (Ts = 0.02 s) a partir de discretizar_item8.m.
 * Alvo: Arduino Mega 2560 (ou compativel) em float32.
 *
 * Protocolo serial binario (UART0 @ 115200 baud, little-endian):
 *   RX (PC -> Arduino): [0xAA 0x55] + 14 floats (56 bytes) = 58 bytes totais
 *     [0..4]   LONG_INPUTS : VT, alpha, q, theta, H
 *     [5..9]   LAT_INPUTS  : beta, p, r, phi, psi
 *     [10..12] REF_GUIAGEM : VT_ref, H_ref, psi_ref
 *     [13]     t_sim       : tempo de simulacao [s] (t_sim < 0.001 s reseta estados)
 *
 *   TX (Arduino -> PC): [0x55 0xAA] + 4 floats (16 bytes) = 18 bytes totais
 *     dU = [du_throttle, du_elevator, du_aileron, du_rudder]
 *     (Perturbacoes em torno de Ue; o bloco "+ Ue" no Simulink soma o equilibrio.)
 */

#include <Arduino.h>
#include <string.h>

// ----------------- Constantes geradas por discretizar_item8.m -----------------
static const float TS         = 0.020000f;
static const float THETA_EQ   = -0.122165f;
static const float UE_THR     = 0.592144f;
static const float UE_ELEV    = 0.023315f;
static const float LIM_SUP    = 0.436332f;   // +/- 25 deg [rad]

static const float KQ         = 0.000000f;
static const float KP_SAS     = 0.206522f;
static const float KR         = -0.022883f;
static const float C_PSI      = 0.040485f;

static const float VEL_KP     = 0.058818f; static const float VEL_KI = 0.128633f;
static const float ALT_KP     = 0.022235f; static const float ALT_KI = 0.007515f;
static const float TH_KP      = 0.418932f; static const float TH_KI  = 0.411399f;
static const float PHI_KP     = 3.828824f; static const float PHI_KI = 0.030155f;

// Washout Tustin: y[k] = WASH_B0*(r[k] - r[k-1]) - WASH_A1*y[k-1]
static const float WASH_B0    = 0.990099f;
static const float WASH_A1    = -0.980198f;

// Limites de perturbacao da manete (para que U(1) = du_T + UE_THR fique em [0, 1])
static const float DTHR_LO    = -UE_THR;
static const float DTHR_HI    = 1.0f - UE_THR;
static const float DELEV_LO   = -LIM_SUP - UE_ELEV;
static const float DELEV_HI   =  LIM_SUP - UE_ELEV;

// ----------------- Estrutura PI discreto (Tustin + Anti-windup) -----------------
typedef struct {
  float Kp;
  float Ki;
  float I;
  float e_prev;
} PI_Ctrl;

static PI_Ctrl pi_vel = { VEL_KP, VEL_KI, 0.0f, 0.0f };
static PI_Ctrl pi_alt = { ALT_KP, ALT_KI, 0.0f, 0.0f };
static PI_Ctrl pi_th  = { TH_KP,  TH_KI,  0.0f, 0.0f };
static PI_Ctrl pi_phi = { PHI_KP, PHI_KI, 0.0f, 0.0f };

// Estados do filtro washout de guinada
static float r_prev = 0.0f;
static float yw_prev = 0.0f;
static float t_prev = -1.0f;

static inline float clampf(float x, float lo, float hi) {
  if (x < lo) return lo;
  if (x > hi) return hi;
  return x;
}

static void reset_controllers(void) {
  pi_vel.I = 0.0f; pi_vel.e_prev = 0.0f;
  pi_alt.I = 0.0f; pi_alt.e_prev = 0.0f;
  pi_th.I  = 0.0f; pi_th.e_prev  = 0.0f;
  pi_phi.I = 0.0f; pi_phi.e_prev = 0.0f;
  r_prev   = 0.0f;
  yw_prev  = 0.0f;
}

static float pi_step_tustin(PI_Ctrl* c, float e, float lo, float hi) {
  float I_cand = c->I + 0.5f * c->Ki * TS * (e + c->e_prev);
  float u_raw  = c->Kp * e + I_cand;
  float u_sat  = clampf(u_raw, lo, hi);

  // Anti-windup por clamping condicional (so integra se nao saturado ou reduzindo saturacao)
  if ((u_raw == u_sat) || (u_raw > hi && e < 0.0f) || (u_raw < lo && e > 0.0f)) {
    c->I = I_cand;
  }
  c->e_prev = e;
  return u_sat;
}

// ----------------- Buffer Serial Binario -----------------
static const uint8_t FRAME_RX_BYTES = 2 + 14 * 4;  // 58 bytes
static uint8_t rxbuf[96];
static uint8_t rxlen = 0;

static void drain_serial(void) {
  while (Serial.available() > 0) {
    uint8_t b = (uint8_t)Serial.read();
    if (rxlen < sizeof(rxbuf)) {
      rxbuf[rxlen++] = b;
    } else {
      memmove(rxbuf, rxbuf + 1, sizeof(rxbuf) - 1);
      rxbuf[sizeof(rxbuf) - 1] = b;
    }
  }
}

static bool try_parse_frame(float out[14]) {
  if (rxlen < FRAME_RX_BYTES) return false;
  for (uint8_t i = 0; (uint8_t)(i + FRAME_RX_BYTES) <= rxlen; i++) {
    if (rxbuf[i] == 0xAA && rxbuf[i + 1] == 0x55) {
      memcpy(out, &rxbuf[i + 2], 14 * 4);
      uint8_t consumed = i + FRAME_RX_BYTES;
      uint8_t remain = rxlen - consumed;
      memmove(rxbuf, rxbuf + consumed, remain);
      rxlen = remain;
      return true;
    }
  }
  if (rxlen > 80) rxlen = 0;
  return false;
}

static void send_actuators(const float dU[4]) {
  uint8_t hdr[2] = { 0x55, 0xAA };
  Serial.write(hdr, 2);
  Serial.write((const uint8_t*)dU, 16);
}

void setup(void) {
  Serial.begin(115200);
  delay(50);
  reset_controllers();
}

void loop(void) {
  drain_serial();

  float pkt[14];
  if (!try_parse_frame(pkt)) return;

  // Desempacotamento: LONG_INPUTS (5), LAT_INPUTS (5), REF_GUIAGEM (3), t_sim (1)
  float VT      = pkt[0];
  // float alpha = pkt[1];
  float q       = pkt[2];
  float theta   = pkt[3];
  float H       = pkt[4];

  // float beta  = pkt[5];
  float p       = pkt[6];
  float r       = pkt[7];
  float phi     = pkt[8];
  float psi     = pkt[9];

  float VT_ref  = pkt[10];
  float H_ref   = pkt[11];
  float psi_ref = pkt[12];
  float t_sim   = pkt[13];

  // Reset automatico dos integradores no inicio de cada nova simulacao
  if (t_sim < 0.001f || (t_prev >= 0.0f && t_sim < t_prev)) {
    reset_controllers();
  }
  t_prev = t_sim;

  // ---- 1. Longitudinal: Velocidade -> perturbacao de manete (du_T) ----
  float e_vel = VT_ref - VT;
  float du_T  = pi_step_tustin(&pi_vel, e_vel, DTHR_LO, DTHR_HI);

  // ---- 2. Longitudinal: Altitude -> theta_ref -> perturbacao de profundor (du_e) ----
  float e_alt     = H_ref - H;
  float dth_ref   = pi_step_tustin(&pi_alt, e_alt, -LIM_SUP, LIM_SUP);
  float theta_ref = THETA_EQ + dth_ref;

  float e_th = theta_ref - theta;
  float u_th = pi_step_tustin(&pi_th, e_th, DELEV_LO, DELEV_HI);
  float du_e = clampf(u_th - KQ * q, DELEV_LO, DELEV_HI);

  // ---- 3. Latero-Direcional: Guinada -> phi_ref -> perturbacao de aileron (du_a) ----
  float e_psi   = psi_ref - psi;
  float phi_ref = clampf(C_PSI * e_psi, -LIM_SUP, LIM_SUP);

  float e_phi = phi_ref - phi;
  float u_phi = pi_step_tustin(&pi_phi, e_phi, -LIM_SUP, LIM_SUP);
  float du_a  = clampf(u_phi - KP_SAS * p, -LIM_SUP, LIM_SUP);

  // ---- 4. Latero-Direcional: Yaw Damper com filtro washout -> perturbacao de leme (du_r) ----
  float yw   = WASH_B0 * (r - r_prev) - WASH_A1 * yw_prev;
  r_prev     = r;
  yw_prev    = yw;
  float du_r = clampf(-KR * yw, -LIM_SUP, LIM_SUP);

  float dU[4] = { du_T, du_e, du_a, du_r };
  send_actuators(dU);
}

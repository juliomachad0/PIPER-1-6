/*
 * esp32_pa_piper16.ino
 *
 * Piloto Automatico Completo Embarcado (Guiagem + Controle) — Piper J-3 Cub 1/6
 * Trabalho 3 (EA-291) — Alvo: ESP32-S3 (ou Arduino compativel) em float32.
 *
 * Funcionalidades embarcadas:
 *   1. Controle Longitudinal e Latero-Direcional discretizado por Tustin (50 Hz padrao),
 *      com os ganhos exatos do Piper 1/6 sintetizados no Trabalho 2 (item5_projeto_controle.m /
 *      discretizar_item8.m), identicos aos utilizados nos Itens 8 e 9.
 *   2. Bloco de Guiagem (Guidance_Star) embarcado com:
 *        - Upload dinamico de Waypoints via serial (sem WPs fixos no firmware);
 *        - Troca automatica de waypoint por raio de aceitacao R_accept;
 *        - Unwrap continuo de psi_ref + Rate Limiter discreto de +/- 6 deg/s (igual Item 9);
 *        - Dois modos de comportamento no ultimo WP (Item 1.2):
 *            loiter_mode = 0 : LOS continuo com unwrap + Rate Limiter +/-6 deg/s (comportamento Item 9)
 *            loiter_mode = 1 : Orbita circular controlada por campo vetorial (Nelson et al., 2007)
 *                              com raio seguro R_loiter (padrao 120 m), evitando inversoes de 180 deg.
 *
 * Protocolo Serial Binario (UART @ 115200 baud, little-endian):
 *   [Upload de Missao — compativel com HIL_MatlabBridge]
 *     PC  -> MCU WP_UPLOAD : [0xBB 0x66] + uint8 N + N*(4 floats LE: N, E, Alt, VT)
 *     MCU -> PC  WP_ACK    : [0x66 0xBB] + uint8 N
 *
 *   [Configuracao Dinamica Opcional — R_accept, modo loiter, R_loiter, Ts]
 *     PC  -> MCU CFG_UPLOAD: [0xCC 0x77] + float R_accept + uint8 loiter_mode + float R_loiter + float Ts
 *     MCU -> PC  CFG_ACK   : [0x77 0xCC]
 *
 *   [Passo de Controle — Modo A: Item 1 Simulink (item1_HIl_with_guidance_embedded.slx)]
 *     PC  -> MCU STEP_T3   : [0xAA 0x56] + 13 floats LE (54 bytes totais)
 *                            [VT, alpha, q, theta, H, beta, p, r, phi, psi, xN, xE, t_sim]
 *     MCU -> PC  ACT_DU    : [0x56 0xAA] + 4 floats LE (18 bytes totais)
 *                            dU = [du_T, du_e, du_a, du_r] (perturbacoes; Simulink soma +Ue)
 *
 *   [Passo de Controle — Modo B: Compatibilidade direta HIL_MatlabBridge / X-Plane]
 *     PC  -> MCU SENSORS15 : [0xAA 0x55] + 15 floats LE (62 bytes totais)
 *                            [p, q, r, u, v, w, phi, theta, psi, VT, alpha, beta, xN, xE, alt]
 *     MCU -> PC  ACT_U     : [0x55 0xAA] + 4 floats LE (18 bytes totais)
 *                            U  = [thr, elev, ail, rud] (comandos totais ja somados a Ue)
 */

#include <Arduino.h>
#include <string.h>
#include <math.h>

// ----------------- Configuracao Serial -----------------
static const uint32_t BAUDRATE = 115200;

// ----------------- Parametros do Controlador (discretizar_item8.m - Piper 1/6) -----------------
static const float THETA_EQ    = -0.122165f;
static const float UE_THR      =  0.592144f;
static const float UE_ELEV     =  0.023315f;
static const float LIM_SUP     =  0.436332f;   // +/- 25 deg [rad]

static const float KQ          =  0.000000f;
static const float KP_SAS      =  0.206522f;
static const float KR          = -0.022883f;
static const float K_ARI       = -0.371598f;   // Interconexao Aileron-Leme (-B_lat(3,1)/B_lat(3,2)) p/ cancelar guinada adversa
static const float C_PSI       =  0.250000f;   // Ganho de proa p/ curvas mais fechadas no X-Plane (com ARI)

static const float VEL_KP      =  0.058818f; static const float VEL_KI = 0.128633f;
static const float ALT_KP      =  0.022235f; static const float ALT_KI = 0.007515f;
static const float TH_KP       =  0.418932f; static const float TH_KI  = 0.411399f;
static const float PHI_KP      =  3.828824f; static const float PHI_KI = 0.030155f;

// Limites de perturbacao (para que U = dU + Ue respeite [0, 1] e +/- 25 deg)
static const float DTHR_LO     = -UE_THR;
static const float DTHR_HI     =  1.0f - UE_THR;
static const float DELEV_LO    = -LIM_SUP - UE_ELEV;
static const float DELEV_HI    =  LIM_SUP - UE_ELEV;

// Taxa maxima de variacao da referencia de proa (igual Rate Limiter do Item 9: +/- 6 deg/s)
static const float PSI_RATE_LIM = 0.10471976f; // deg2rad(6.0) [rad/s]

// Ganho do campo vetorial da orbita circular (Item 1.2 - loiter_mode = 1)
static const float K_ORBIT     =  1.5f;

// Fallbacks de seguranca caso nenhum WP tenha sido enviado ainda
static const float H_REF_DEF   =  100.0f;
static const float VT_REF_DEF  =  15.0f;

// ----------------- Parametros Dinamicos (atualizaveis via CFG_UPLOAD) -----------------
static float   g_ts          = 0.020000f;      // 50 Hz padrao
static float   g_wash_b0     = 0.990099f;      // 2 / (2 + Ts)
static float   g_wash_a1     = -0.980198f;     // (Ts - 2) / (2 + Ts)
static float   g_r_accept    = 80.0f;          // Raio de aceitacao [m]
static uint8_t g_loiter_mode = 1;              // 0 = LOS Item 9 | 1 = Orbita circular campo vetorial
static float   g_r_loiter    = 150.0f;         // Raio de orbita segura [m]

// ----------------- Armazenamento de Waypoints (carregados via Serial) -----------------
#define MAX_WPS 32
static float   WPs[MAX_WPS][4];                // [Norte, Leste, Altitude, Velocidade]
static uint8_t n_wps          = 0;
static uint8_t wp_idx         = 1;             // indice 0-based (1 => WP2, pois WP1 = origem)
static bool    loiter_active  = false;

// Estados da Guiagem (unwrap + Rate Limiter + unwrap da medicao de psi)
static float psi_prev         = 0.0f;
static bool  psi_prev_init    = false;
static float psi_ref_rl       = 0.0f;
static bool  psi_rl_init      = false;
static float psi_meas_prev    = 0.0f;
static float psi_meas_unwrap  = 0.0f;
static bool  psi_meas_init    = false;

// ----------------- Estrutura PI Discreto (Tustin + Anti-windup Clamping) -----------------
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

// Estados do filtro washout de guinada e detector de reinicio de simulacao
static float r_prev  = 0.0f;
static float yw_prev = 0.0f;
static float t_prev  = -1.0f;

static inline float clampf(float x, float lo, float hi) {
  if (x < lo) return lo;
  if (x > hi) return hi;
  return x;
}

static void update_washout_coeffs(void) {
  g_wash_b0 = 2.0f / (2.0f + g_ts);
  g_wash_a1 = (g_ts - 2.0f) / (2.0f + g_ts);
}

static void reset_pa_states(void) {
  pi_vel.I = 0.0f; pi_vel.e_prev = 0.0f;
  pi_alt.I = 0.0f; pi_alt.e_prev = 0.0f;
  pi_th.I  = 0.0f; pi_th.e_prev  = 0.0f;
  pi_phi.I = 0.0f; pi_phi.e_prev = 0.0f;
  r_prev   = 0.0f;
  yw_prev  = 0.0f;

  wp_idx          = 1;
  loiter_active   = false;
  psi_prev        = 0.0f;
  psi_prev_init   = false;
  psi_ref_rl      = 0.0f;
  psi_rl_init     = false;
  psi_meas_prev   = 0.0f;
  psi_meas_unwrap = 0.0f;
  psi_meas_init   = false;
}

static float pi_step_tustin(PI_Ctrl* c, float e, float lo, float hi) {
  float I_cand = c->I + 0.5f * c->Ki * g_ts * (e + c->e_prev);
  float u_raw  = c->Kp * e + I_cand;
  float u_sat  = clampf(u_raw, lo, hi);

  // Anti-windup por clamping condicional
  if ((u_raw == u_sat) || (u_raw > hi && e < 0.0f) || (u_raw < lo && e > 0.0f)) {
    c->I = I_cand;
  }
  c->e_prev = e;
  return u_sat;
}

// ----------------- Bloco de Guiagem Embarcado (Guidance_Star + Loiter) -----------------
static void guidance_step(float pos_n, float pos_e,
                          float* psi_ref_out, float* h_ref_out, float* v_ref_out) {
  if (n_wps < 2) {
    *psi_ref_out = 0.0f;
    *h_ref_out   = H_REF_DEF;
    *v_ref_out   = VT_REF_DEF;
    return;
  }

  if (wp_idx >= n_wps) {
    wp_idx = (uint8_t)(n_wps - 1);
  }

  float target_n = WPs[wp_idx][0];
  float target_e = WPs[wp_idx][1];
  float dist_err = sqrtf((target_n - pos_n) * (target_n - pos_n) +
                         (target_e - pos_e) * (target_e - pos_e));

  // Troca de waypoint ou ativacao do modo loiter no ultimo WP
  if (dist_err <= g_r_accept) {
    if (wp_idx < (uint8_t)(n_wps - 1)) {
      wp_idx++;
      target_n = WPs[wp_idx][0];
      target_e = WPs[wp_idx][1];
    } else if (g_loiter_mode == 1) {
      loiter_active = true;
    }
  }

  // Referencias de altitude e velocidade do WP ativo
  *h_ref_out = WPs[wp_idx][2];
  *v_ref_out = WPs[wp_idx][3];

  // Calculo da proa bruta (psi_raw)
  float psi_raw = 0.0f;
  if (g_loiter_mode == 1 && loiter_active) {
    // Campo vetorial de orbita circular horaria (CW) de raio g_r_loiter em torno do ultimo WP
    float dn_c  = pos_n - target_n;
    float de_c  = pos_e - target_e;
    float d_c   = sqrtf(dn_c * dn_c + de_c * de_c);
    float gamma = atan2f(de_c, dn_c);
    float r_orb = (g_r_loiter > 20.0f) ? g_r_loiter : 120.0f;
    psi_raw     = gamma + 1.57079633f + atanf(K_ORBIT * (d_c - r_orb) / r_orb);
  } else {
    // Line-of-Sight puro (identico a Guidance_Star do Item 9)
    float delta_n = target_n - pos_n;
    float delta_e = target_e - pos_e;
    psi_raw = atan2f(delta_e, delta_n);
  }

  // Unwrap continuo de psi_ref
  if (!psi_prev_init) {
    psi_prev      = psi_raw;
    psi_prev_init = true;
  }
  float dpsi          = atan2f(sinf(psi_raw - psi_prev), cosf(psi_raw - psi_prev));
  float psi_unwrapped = psi_prev + dpsi;
  psi_prev            = psi_unwrapped;

  // Rate Limiter discreto (+/- 6 deg/s, identico ao bloco Simulink do Item 9)
  if (!psi_rl_init) {
    psi_ref_rl  = psi_unwrapped;
    psi_rl_init = true;
  } else {
    float max_step = PSI_RATE_LIM * g_ts;
    psi_ref_rl += clampf(psi_unwrapped - psi_ref_rl, -max_step, max_step);
  }

  *psi_ref_out = psi_ref_rl;
}

// ----------------- Passo Completo do PA (Guiagem + Controle) -----------------
static void compute_pa_step(float VT, float q, float theta, float H,
                            float p, float r, float phi, float psi_in,
                            float xN, float xE, float dU_out[4]) {
  // Garante continuidade (unwrap) de psi medido tanto para MNL quanto para X-Plane
  if (!psi_meas_init) {
    psi_meas_prev   = psi_in;
    psi_meas_unwrap = psi_in;
    psi_meas_init   = true;
  } else {
    float dpsi_m = atan2f(sinf(psi_in - psi_meas_prev), cosf(psi_in - psi_meas_prev));
    psi_meas_unwrap += dpsi_m;
    psi_meas_prev    = psi_in;
  }

  // 1. Guiagem embarcada -> referencias [psi_ref, H_ref, VT_ref]
  float psi_ref = 0.0f, H_ref = H_REF_DEF, VT_ref = VT_REF_DEF;
  guidance_step(xN, xE, &psi_ref, &H_ref, &VT_ref);

  // 2. Longitudinal: Velocidade -> perturbacao de manete (du_T)
  float e_vel = VT_ref - VT;
  float du_T  = pi_step_tustin(&pi_vel, e_vel, DTHR_LO, DTHR_HI);

  // 3. Longitudinal: Altitude -> theta_ref -> perturbacao de profundor (du_e)
  float e_alt     = H_ref - H;
  float dth_ref   = pi_step_tustin(&pi_alt, e_alt, -LIM_SUP, LIM_SUP);
  float theta_ref = THETA_EQ + dth_ref;

  float e_th = theta_ref - theta;
  float u_th = pi_step_tustin(&pi_th, e_th, DELEV_LO, DELEV_HI);
  float du_e = clampf(u_th - KQ * q, DELEV_LO, DELEV_HI);

  // 4. Latero-Direcional: Guinada -> phi_ref -> perturbacao de aileron (du_a)
  float e_psi   = psi_ref - psi_meas_unwrap;
  float phi_ref = clampf(C_PSI * e_psi, -LIM_SUP, LIM_SUP);

  float e_phi = phi_ref - phi;
  float u_phi = pi_step_tustin(&pi_phi, e_phi, -LIM_SUP, LIM_SUP);
  float du_a  = clampf(u_phi - KP_SAS * p, -LIM_SUP, LIM_SUP);

  // 5. Latero-Direcional: Yaw Damper (washout Tustin) + ARI (cancelamento de guinada adversa) -> leme (du_r)
  float yw   = g_wash_b0 * (r - r_prev) - g_wash_a1 * yw_prev;
  r_prev     = r;
  yw_prev    = yw;
  float du_r = clampf(-KR * yw + K_ARI * du_a, -LIM_SUP, LIM_SUP);

  dU_out[0] = du_T;
  dU_out[1] = du_e;
  dU_out[2] = du_a;
  dU_out[3] = du_r;
}

// ----------------- Buffer Serial Binario -----------------
// 3 + 32*16 = 515 bytes no maior WP_UPLOAD -> buffer de 560 bytes
static uint8_t  rxbuf[560];
static uint16_t rxlen = 0;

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

static void consume_bytes(uint16_t count) {
  if (count >= rxlen) {
    rxlen = 0;
  } else {
    uint16_t remain = rxlen - count;
    memmove(rxbuf, rxbuf + count, remain);
    rxlen = remain;
  }
}

// Retornos:
//   0 = nenhum pacote completo ainda
//   1 = STEP_T3   ([0xAA 0x56] + 13 floats) -> copia em buf15[0..12]
//   2 = SENSORS15 ([0xAA 0x55] + 15 floats) -> copia em buf15[0..14]
//   3 = WP_UPLOAD ou CFG_UPLOAD ja tratado e respondido com ACK
static uint8_t try_parse_frame(float buf15[15]) {
  for (uint16_t i = 0; i + 1 < rxlen; i++) {
    uint8_t h0 = rxbuf[i];
    uint8_t h1 = rxbuf[i + 1];

    // --- 1) STEP_T3: [0xAA 0x56] + 13 floats (54 bytes) ---
    if (h0 == 0xAA && h1 == 0x56) {
      const uint16_t need = 2 + 13 * 4;
      if ((uint16_t)(i + need) > rxlen) return 0;
      memcpy(buf15, &rxbuf[i + 2], 13 * 4);
      consume_bytes(i + need);
      return 1;
    }

    // --- 2) SENSORS15 (HIL_MatlabBridge / X-Plane): [0xAA 0x55] + 15 floats (62 bytes) ---
    if (h0 == 0xAA && h1 == 0x55) {
      const uint16_t need = 2 + 15 * 4;
      if ((uint16_t)(i + need) > rxlen) return 0;
      memcpy(buf15, &rxbuf[i + 2], 15 * 4);
      consume_bytes(i + need);
      return 2;
    }

    // --- 3) WP_UPLOAD: [0xBB 0x66] + uint8 N + N*(4 floats) ---
    if (h0 == 0xBB && h1 == 0x66) {
      if ((uint16_t)(i + 3) > rxlen) return 0;
      uint8_t N = rxbuf[i + 2];
      if (N == 0 || N > MAX_WPS) {
        consume_bytes(i + 3);
        return 0;
      }
      uint16_t need = 3 + (uint16_t)N * 16;
      if ((uint16_t)(i + need) > rxlen) return 0;
      memcpy(WPs, &rxbuf[i + 3], (uint16_t)N * 16);
      n_wps  = N;
      t_prev = -1.0f;
      reset_pa_states();
      uint8_t ack[3] = { 0x66, 0xBB, N };
      Serial.write(ack, 3);
      consume_bytes(i + need);
      return 3;
    }

    // --- 4) CFG_UPLOAD: [0xCC 0x77] + float R_accept + uint8 loiter_mode + float R_loiter + float Ts (15 bytes) ---
    if (h0 == 0xCC && h1 == 0x77) {
      const uint16_t need = 2 + 4 + 1 + 4 + 4;
      if ((uint16_t)(i + need) > rxlen) return 0;
      float r_acc = 80.0f, r_loi = 120.0f, ts_new = 0.02f;
      uint8_t lmode = 1;
      memcpy(&r_acc,  &rxbuf[i + 2],  4);
      lmode = rxbuf[i + 6];
      memcpy(&r_loi,  &rxbuf[i + 7],  4);
      memcpy(&ts_new, &rxbuf[i + 11], 4);
      if (r_acc > 5.0f && r_acc < 2000.0f)   g_r_accept    = r_acc;
      if (lmode <= 1)                        g_loiter_mode = lmode;
      if (r_loi > 20.0f && r_loi < 2000.0f)  g_r_loiter    = r_loi;
      if (ts_new >= 0.005f && ts_new <= 0.2f) {
        g_ts = ts_new;
        update_washout_coeffs();
      }
      t_prev = -1.0f;
      reset_pa_states();
      uint8_t ack[2] = { 0x77, 0xCC };
      Serial.write(ack, 2);
      consume_bytes(i + need);
      return 3;
    }
  }

  // Se buffer encheu sem header valido, descarta 1 byte para ressincronizar
  if (rxlen >= sizeof(rxbuf) - 1) {
    consume_bytes(1);
  }
  return 0;
}

static void send_reply(uint8_t h0, uint8_t h1, const float vec4[4]) {
  uint8_t hdr[2] = { h0, h1 };
  Serial.write(hdr, 2);
  Serial.write((const uint8_t*)vec4, 16);
}

// ----------------- Setup & Loop -----------------
void setup(void) {
  Serial.begin(BAUDRATE);
  delay(50);
  update_washout_coeffs();
  reset_pa_states();
}

void loop(void) {
  drain_serial();

  float pkt[15];
  uint8_t kind = try_parse_frame(pkt);

  if (kind == 1) {
    // Modo A (Trabalho 3 Item 1 - item1_HIl_with_guidance_embedded.slx): retorna dU
    float VT    = pkt[0];
    float q     = pkt[2];
    float theta = pkt[3];
    float H     = pkt[4];
    float p     = pkt[6];
    float r     = pkt[7];
    float phi   = pkt[8];
    float psi   = pkt[9];
    float xN    = pkt[10];
    float xE    = pkt[11];
    float t_sim = pkt[12];

    if (t_sim < 0.001f || (t_prev >= 0.0f && t_sim < t_prev)) {
      reset_pa_states();
    }
    t_prev = t_sim;

    float dU[4];
    compute_pa_step(VT, q, theta, H, p, r, phi, psi, xN, xE, dU);
    send_reply(0x56, 0xAA, dU);

  } else if (kind == 2) {
    // Modo B (HIL_MatlabBridge / X-Plane - Guidance_HIL_XPlane.slx): retorna U total
    float p     = pkt[0];
    float q     = pkt[1];
    float r     = pkt[2];
    float phi   = pkt[6];
    float theta = pkt[7];
    float psi   = pkt[8];
    float VT    = pkt[9];
    float xN    = pkt[12];
    float xE    = pkt[13];
    float alt   = pkt[14];

    float dU[4];
    compute_pa_step(VT, q, theta, alt, p, r, phi, psi, xN, xE, dU);

    float U[4];
    U[0] = clampf(dU[0] + UE_THR,  0.0f,     1.0f);
    U[1] = clampf(dU[1] + UE_ELEV, -LIM_SUP, LIM_SUP);
    U[2] = clampf(dU[2],           -LIM_SUP, LIM_SUP);
    U[3] = clampf(dU[3],           -LIM_SUP, LIM_SUP);
    send_reply(0x55, 0xAA, U);
  }
}

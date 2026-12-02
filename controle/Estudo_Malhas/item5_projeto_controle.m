%% item5_projeto_controle.m - Analise de Autovalores e Projeto via Margens (Item 5)
matrizes_malhas; % Carrega A_long, B_long, C_long, D_long, A_lat, B_lat, C_lat, D_lat, Xe, Ue
par_aero_prop_constructor; % Constroi par_gen, par_aero, par_prop a partir do workspace

Ye_long = [VT0; alpha0; 0; theta0; H0];

%% 1. ANALISE DE ESTABILIDADE EM MALHA ABERTA
disp('=== AUTOVALORES LONGITUDINAIS (MALHA ABERTA) ===');
damp(A_long)
disp('=== AUTOVALORES LATERO-DIRECIONAIS (MALHA ABERTA) ===');
damp(A_lat)

%% 2. PROJETO LONGITUDINAL VIA FUNCAO MARGIN
s = tf('s');
% Saidas fisicas longitudinais: [u; w; q; theta; h] (h = -zn -> C_long(5,5) = -1)
C_long_fis = eye(5);
C_long_fis(5,5) = -1;
G_long = ss(A_long, B_long, C_long_fis, zeros(5,2));

% 2.1 SAS de Arfagem (q -> delta_e): avalia margem de fase da realimentacao de q
G_q_de = tf(G_long(3, 2));
Kq = sintonizar_ganho_por_margem(G_q_de, 0.05, 60, false);
% No Simulink, Kq entra no '-' do Sum; no feedback() do MATLAB, B_long(3,2) < 0 exige -Kq
G_long_sas = feedback(G_long, [0, 0, -Kq, 0, 0; 0, 0, 0, 0, 0]);

% 2.2 Controle de Arfagem (theta_ref -> delta_e): PI calculado a partir de margin
G_theta = tf(G_long_sas(4, 2));
[Gm_th, Pm_th, ~, Wcg_th] = margin(G_theta);
if ~isfinite(Wcg_th) || Wcg_th <= 0
    Wcg_th = 2.0;
end
% Sinal negativo pois G_theta tem ganho negativo e o Sum faz (theta_ref - theta)
sinal_th = sign(dcgain(G_theta));
if sinal_th == 0, sinal_th = -1; end
Kp_th_base = sinal_th * 0.45 * Gm_th;
if ~isfinite(Kp_th_base) || abs(Kp_th_base) < 1e-4
    Kp_th_base = sinal_th * 0.3;
end
Ki_th_base = Kp_th_base * (Wcg_th / 3.0);
[C_theta, T_theta] = refinar_pi_por_margem(G_theta, Kp_th_base, Ki_th_base, 50);

% 2.3 Controle de Altitude em cascata (H_ref -> theta_ref): PI via margin
G_H_de = tf(G_long_sas(5, 2)); % Ja com sinal de altitude h = -zn
G_H = minreal(T_theta * (G_H_de / G_theta));
[~, ~, ~, Wcg_H] = margin(G_H);
if ~isfinite(Wcg_H) || Wcg_H <= 0
    Wcg_H = 0.5;
end
sinal_H = sign(dcgain(G_H));
if sinal_H == 0, sinal_H = 1; end
Kp_H_base = sinal_H * 0.02;
Ki_H_base = Kp_H_base * (Wcg_H / 5.0);
[C_alt, T_alt] = refinar_pi_por_margem(G_H, Kp_H_base, Ki_H_base, 55);

% 2.4 Controle de Velocidade em paralelo (VT_ref -> Pi): PI via margin
G_vel = tf(G_long_sas(1, 1));
[~, ~, ~, Wcg_v] = margin(G_vel);
if ~isfinite(Wcg_v) || Wcg_v <= 0
    Wcg_v = 0.6;
end
sinal_v = sign(dcgain(G_vel));
if sinal_v == 0, sinal_v = 1; end
Kp_v_base = sinal_v * 0.03;
Ki_v_base = Kp_v_base * (Wcg_v / 4.0);
[C_vel, T_vel] = refinar_pi_por_margem(G_vel, Kp_v_base, Ki_v_base, 55);

%% 3. PROJETO LATERO-DIRECIONAL VIA FUNCAO MARGIN
G_lat = ss(A_lat, B_lat, eye(5), zeros(5,2));

% 3.1 SAS de Rolamento (p -> delta_a) + Yaw Damper com Washout (r -> delta_r)
G_p_da = tf(G_lat(2, 1));
Kp_sas = sintonizar_ganho_por_margem(G_p_da, 0.05, 60, false);

Kr = 0.15;
G_washout = s / (s + 1);
G_lat_sas = feedback(G_lat, [0, -Kp_sas, 0, 0, 0; 0, 0, Kr * G_washout, 0, 0]);

% 3.2 Controle de Rolamento (phi_ref -> delta_a): PI via margin
G_phi = tf(G_lat_sas(4, 1));
[~, ~, ~, Wcg_phi] = margin(G_phi);
if ~isfinite(Wcg_phi) || Wcg_phi <= 0
    Wcg_phi = 2.0;
end
sinal_phi = sign(dcgain(G_phi));
if sinal_phi == 0, sinal_phi = -1; end
Kp_phi_base = sinal_phi * 0.2;
Ki_phi_base = Kp_phi_base * (Wcg_phi / 4.0);
[C_phi, T_phi] = refinar_pi_por_margem(G_phi, Kp_phi_base, Ki_phi_base, 55);

% 3.3 Controle de Guinada / Heading em cascata (psi_ref -> phi_ref): ganho P via margin
G_psi_da = tf(G_lat_sas(5, 1));
G_psi = minreal(T_phi * (G_psi_da / G_phi));
sinal_psi = sign(dcgain(G_psi));
if sinal_psi == 0, sinal_psi = 1; end
C_psi = sinal_psi * sintonizar_ganho_por_margem(sinal_psi * G_psi, 0.25, 60, true);
T_psi = feedback(C_psi * G_psi, 1);

%% 4. RESUMO DE MARGENS E VERIFICACAO DE POLOS EM MALHA FECHADA
[gm_th, pm_th] = margin(C_theta * G_theta);
[gm_al, pm_al] = margin(C_alt * G_H);
[gm_vl, pm_vl] = margin(C_vel * G_vel);
[gm_ph, pm_ph] = margin(C_phi * G_phi);
[gm_ps, pm_ps] = margin(C_psi * G_psi);

fprintf('\n--- MARGENS DE ESTABILIDADE (MARGIN) ---\n');
fprintf('Pitch (theta) : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_th, 20*log10(max(gm_th,eps)), pm_th);
fprintf('Altitude (H)  : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_al, 20*log10(max(gm_al,eps)), pm_al);
fprintf('Velocidade VT : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_vl, 20*log10(max(gm_vl,eps)), pm_vl);
fprintf('Roll (phi)    : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_ph, 20*log10(max(gm_ph,eps)), pm_ph);
fprintf('Heading (psi) : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_ps, 20*log10(max(gm_ps,eps)), pm_ps);

polos_long = [pole(T_theta); pole(T_alt); pole(T_vel)];
polos_lat  = [pole(T_phi); pole(T_psi)];

disp('=== POLOS LONGITUDINAIS EM MALHA FECHADA ===');
disp(polos_long);
fprintf('Maior parte real longitudinal: %+.4f\n', max(real(polos_long)));

disp('=== POLOS LATERO-DIRECIONAIS EM MALHA FECHADA ===');
disp(polos_lat);
fprintf('Maior parte real latero-direcional: %+.4f\n', max(real(polos_lat)));

%% FUNCOES AUXILIARES DE SINTONIA BASEADAS EM MARGIN
function k_out = sintonizar_ganho_por_margem(G_planta, k_ini, pm_alvo, exigir_estabilidade_mf)
    k_try = k_ini;
    sinal_g = sign(dcgain(G_planta));
    if sinal_g == 0, sinal_g = 1; end
    for iter = 1:30
        [~, pm] = margin(k_try * G_planta);
        T_mf = feedback(k_try * G_planta, 1);
        estavel = all(real(pole(T_mf)) < -1e-4);
        if isnan(pm), pm = 0; end
        if exigir_estabilidade_mf
            if estavel && pm >= pm_alvo
                break;
            end
            k_try = k_try * 0.85;
        else
            if pm >= pm_alvo && (k_try * sinal_g > 0)
                break;
            end
            k_try = k_try * 0.9;
        end
    end
    k_out = k_try;
end

function [C_pi, T_mf] = refinar_pi_por_margem(G_planta, kp_ini, ki_ini, pm_alvo)
    s = tf('s');
    kp = kp_ini;
    ki = ki_ini;
    for iter = 1:35
        C_pi = kp + ki / s;
        [~, pm] = margin(C_pi * G_planta);
        T_mf = feedback(C_pi * G_planta, 1);
        estavel = all(real(pole(T_mf)) < -1e-4);
        if ~isnan(pm) && pm >= pm_alvo && estavel
            break;
        end
        kp = kp * 0.85;
        ki = ki * 0.85;
    end
    C_pi = pid(kp, ki, 0, 20);
    T_mf = feedback(C_pi * G_planta, 1);
end
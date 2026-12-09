%% discretizar_item8.m - Discretizacao (Tustin) das malhas do Piper 1/6 para embarque no Arduino (Item 8)
% Gera os coeficientes discretos a partir de item5_projeto_controle.m (sem fixar ganhos manualmente)
% e imprime o bloco de constantes C pronto para o firmware arduino_hil_piper16.ino.

%% 0. PARAMETRO FUNDAMENTAL DE AMOSTRAGEM HIL
Ts_hil    = 0.02;   % Periodo de amostragem do controlador embarcado [s] (50 Hz)
Ts_xplane = Ts_hil; % Alias para compatibilidade com bloco Zero-Order Hold do Simulink

%% 1. PROJETO CONTINUO BASE (PIPER 1/6)
item5_projeto_controle;

%% 2. DISCRETIZACAO TUSTIN (BILINEAR) DOS CONTROLADORES E FILTRO WASHOUT
C_theta_d = c2d(tf(C_theta), Ts_hil, 'tustin');
C_vel_d   = c2d(tf(C_vel),   Ts_hil, 'tustin');
C_alt_d   = c2d(tf(C_alt),   Ts_hil, 'tustin');
C_phi_d   = c2d(tf(C_phi),   Ts_hil, 'tustin');
Gw_d      = c2d(Gw,          Ts_hil, 'tustin');

% Verificacao de estabilidade discreta MIMO (planta ZOH + controladores Tustin)
G_long_d = c2d(G_long, Ts_hil, 'zoh');
G_lat_d  = c2d(G_lat,  Ts_hil, 'zoh');

G_long_sas_d = feedback(G_long_d, [0 0 0 0 0; 0 0 Kq 0 0]);
G_long_th_d  = feedback(G_long_sas_d * blkdiag(1, C_theta_d), [0 0 0 0 0; 0 0 0 1 0]);
G_long_cl_d  = feedback(G_long_th_d  * blkdiag(C_vel_d, C_alt_d), [1 0 0 0 0; 0 0 0 0 1]);

G_lat_sas_d  = feedback(G_lat_d, [0 Kp_sas 0 0 0; 0 0 Kr * Gw_d 0 0]);
G_lat_phi_d  = feedback(G_lat_sas_d * blkdiag(C_phi_d, 1), [0 0 0 1 0; 0 0 0 0 0]);
G_lat_cl_d   = feedback(G_lat_phi_d * blkdiag(C_psi, 1),   [0 0 0 0 1; 0 0 0 0 0]);

max_mag_long_d = max(abs(pole(G_long_cl_d)));
max_mag_lat_d  = max(abs(pole(G_lat_cl_d)));

% Coeficientes do filtro washout Gw(z) = b0*(1 - z^-1) / (1 + a1*z^-1)
[num_w, den_w] = tfdata(Gw_d, 'v');

fprintf('\n================ DISCRETIZACAO ITEM 8 (TUSTIN, Ts = %.3f s / %.0f Hz) ================\n', ...
    Ts_hil, 1/Ts_hil);
fprintf('Estabilidade discreta MIMO: max|z_long| = %.6f (< 1) | max|z_lat| = %.6f (< 1)\n', ...
    max_mag_long_d, max_mag_lat_d);
fprintf('Washout Tustin: y[k] = %.6f*(r[k] - r[k-1]) - (%.6f)*y[k-1]\n', num_w(1), den_w(2));

fprintf('\n--- BLOCO DE CONSTANTES PARA arduino_hil_piper16.ino ---\n');
fprintf('static const float TS         = %.6ff;\n', Ts_hil);
fprintf('static const float THETA_EQ   = %.6ff;\n', theta0);
fprintf('static const float UE_THR     = %.6ff;\n', Ue(1));
fprintf('static const float UE_ELEV    = %.6ff;\n', Ue(2));
fprintf('static const float LIM_SUP    = %.6ff;\n', deg2rad(25));
fprintf('static const float KQ         = %.6ff;\n', Kq);
fprintf('static const float KP_SAS     = %.6ff;\n', Kp_sas);
fprintf('static const float KR         = %.6ff;\n', Kr);
fprintf('static const float C_PSI      = %.6ff;\n', C_psi);
fprintf('static const float VEL_KP     = %.6ff; static const float VEL_KI = %.6ff;\n', C_vel.Kp,   C_vel.Ki);
fprintf('static const float ALT_KP     = %.6ff; static const float ALT_KI = %.6ff;\n', C_alt.Kp,   C_alt.Ki);
fprintf('static const float TH_KP      = %.6ff; static const float TH_KI  = %.6ff;\n', C_theta.Kp, C_theta.Ki);
fprintf('static const float PHI_KP     = %.6ff; static const float PHI_KI = %.6ff;\n', C_phi.Kp,   C_phi.Ki);
fprintf('static const float WASH_B0    = %.6ff; static const float WASH_A1 = %.6ff;\n', num_w(1), den_w(2));

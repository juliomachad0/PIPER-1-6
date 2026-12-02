%% item5_projeto_controle.m - Analise de Autovalores e Projeto de Controle (Item 5)
matrizes_14; % Carrega A_long, B_long, C_long, D_long, A_lat, B_lat, C_lat, D_lat, Xe, Ue

% Agrupar parametros da aeronave (para usar no modelo nao linear do Item 6)
par_gen.S = S; par_gen.b = b; par_gen.c = c; par_gen.m = m;
par_gen.Ixx = Jxx; par_gen.Iyy = Jyy; par_gen.Izz = Jzz; par_gen.Ixz = Jxz;

par_aero.Vref = VT0;
par_aero.CL.null = CL0; par_aero.CL.alpha = CL_alpha; par_aero.CL.q = CL_q;
par_aero.CD.null = CD0;
par_aero.Cm.null = CM0; par_aero.Cm.alpha = CM_alpha; par_aero.Cm.q = CM_q; par_aero.Cm.ce = CM_de;
par_aero.CY.beta = CY_beta; par_aero.CY.p = CY_p; par_aero.CY.r = CY_r; par_aero.CY.ca = CY_da; par_aero.CY.cr = CY_dr;
par_aero.Cl.beta = CL_beta; par_aero.Cl.p = CL_p; par_aero.Cl.r = CL_r; par_aero.Cl.ca = CL_da; par_aero.Cl.cr = CL_dr;
par_aero.Cn.beta = CN_beta; par_aero.Cn.p = CN_p; par_aero.Cn.r = CN_r; par_aero.Cn.ca = CN_da; par_aero.Cn.cr = CN_dr;

par_prop.Fmax = T_max; par_prop.aF = 0; par_prop.bF = 0;
Ye_long = [VT0; alpha0; 0; theta0; H0];

%% 1. ANALISE DE ESTABILIDADE EM MALHA ABERTA
disp('=== AUTOVALORES LONGITUDINAIS (MALHA ABERTA) ===');
damp(A_long)
disp('=== AUTOVALORES LATERO-DIRECIONAIS (MALHA ABERTA) ===');
damp(A_lat)

%% 2. PROJETO DO CONTROLADOR LONGITUDINAL (COM VERIFICACAO DE ESTABILIDADE)
s = tf('s');
G_long = ss(A_long, B_long, eye(5), zeros(5,2));

% 2.1 SAS de Arfagem
% Kq positivo para o bloco Gain do Simulink (que entra no '-' do Sum).
% No feedback() do MATLAB, usamos -Kq pois B_long(3,2) = M_de < 0.
Kq = 0.05;
K_sas_long = [0, 0, -Kq, 0, 0;
    0, 0,  0,  0, 0];
G_long_sas = feedback(G_long, K_sas_long);

% 2.2 Malha de Arfagem (theta_ref -> delta_e):
% Como G_theta tem ganho negativo e o Sum faz (ref - y), ganhos Kp, Ki negativos
% fecham malha negativa estavel.
G_theta = tf(G_long_sas(4, 2));
C_theta = pid(-0.35, -0.25, 0, 20);
T_theta = feedback(C_theta * G_theta, 1);

% 2.3 Malha de Altitude em cascata (H_ref -> theta_ref):
% H = -zn -> como theta_ref positivo aumenta H, usamos ganhos positivos (C_alt > 0).
G_H_de = tf(-G_long_sas(5, 2));
G_H = minreal(T_theta * (G_H_de / G_theta));
C_alt = pid(0.015, 0.002, 0, 20);
T_alt = feedback(C_alt * G_H, 1);

% 2.4 Malha de Velocidade em paralelo (VT_ref -> Pi):
% B_long(1,1) > 0 -> ganhos positivos no Sum (VT_ref - VT).
G_vel = tf(G_long_sas(1, 1));
C_vel = pid(0.02, 0.005, 0, 20);
T_vel = feedback(C_vel * G_vel, 1);

%% 3. PROJETO DO CONTROLADOR LATERO-DIRECIONAL (COM VERIFICACAO DE ESTABILIDADE)
G_lat = ss(A_lat, B_lat, eye(5), zeros(5,2));

% 3.1 SAS de Rolamento + Yaw Damper com Washout
% Kp_sas positivo para o Simulink; no feedback() usamos -Kp_sas pois B_lat(2,1) = L_da < 0.
Kp_sas = 0.05;
Kr = 0.15;
G_washout = s / (s + 1);

K_sas_lat = [0, -Kp_sas, 0,              0, 0;
    0,  0,      Kr * G_washout, 0, 0];
G_lat_sas = feedback(G_lat, K_sas_lat);

% 3.2 Malha de Rolamento (phi_ref -> delta_a):
% B_lat(2,1) < 0 -> ganhos Kp, Ki negativos no Sum (phi_ref - phi).
G_phi = tf(G_lat_sas(4, 1));
C_phi = pid(-0.15, -0.05, 0, 20);
T_phi = feedback(C_phi * G_phi, 1);

% 3.3 Malha de Guinada / Heading em cascata (psi_ref -> phi_ref):
G_psi_da = tf(G_lat_sas(5, 1));
G_psi = minreal(T_phi * (G_psi_da / G_phi));
C_psi = pid(0.25, 0, 0, 20);
T_psi = feedback(C_psi * G_psi, 1);

%% 4. VERIFICACAO EXPLICITA DE TODOS OS POLOS (DEVEM TER PARTE REAL < 0)
polos_long = [pole(T_theta); pole(T_alt); pole(T_vel)];
polos_lat  = [pole(T_phi); pole(T_psi)];

disp('=== POLOS LONGITUDINAIS EM MALHA FECHADA ===');
disp(polos_long);
fprintf('Maior parte real longitudinal: %+.4f\n', max(real(polos_long)));

disp('=== POLOS LATERO-DIRECIONAIS EM MALHA FECHADA ===');
disp(polos_lat);
fprintf('Maior parte real latero-direcional: %+.4f\n', max(real(polos_lat)));
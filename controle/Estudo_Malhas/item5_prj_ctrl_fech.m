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

%% 2. PROJETO DO CONTROLADOR LONGITUDINAL
s = tf('s');
G_long = ss(A_long, B_long, eye(5), zeros(5,2));

% 2.1 SAS de Arfagem (CM_de < 0 -> ganho negativo no sum +- para amortecer q)
Kq = -0.10;
K_sas_long = [0, 0, Kq, 0, 0;
    0, 0, 0,  0, 0];
G_long_sas = feedback(G_long, K_sas_long);

% 2.2 Arfagem (theta_ref -> delta_e): planta negativa, ganhos negativos no sum +-
G_theta = tf(G_long_sas(4, 2));
C_theta = pidtune(G_theta, 'PI', 2.0);
T_theta = feedback(C_theta * G_theta, 1);

% 2.3 Altitude em cascata (H_ref -> theta_ref): agora T_theta > 0, ganhos positivos
G_H_de = tf(-G_long_sas(5, 2));
G_H = minreal(T_theta * (G_H_de / G_theta));
C_alt = pidtune(G_H, 'PI', 0.4);
T_alt = feedback(C_alt * G_H, 1);

% 2.4 Velocidade em paralelo (VT_ref -> Pi): planta positiva, ganhos positivos
G_vel = tf(G_long_sas(1, 1));
C_vel = pidtune(G_vel, 'PI', 0.5);
T_vel = feedback(C_vel * G_vel, 1);

%% 3. PROJETO DO CONTROLADOR LATERO-DIRECIONAL
G_lat = ss(A_lat, B_lat, eye(5), zeros(5,2));

% 3.1 SAS de Rolamento (CL_da < 0 -> ganho negativo) + Yaw Damper (CN_dr > 0 -> Kr positivo)
Kp_sas = -0.119;
Kr = 0.15;
G_washout = s / (s + 1);

K_sas_lat = [0, Kp_sas, 0,              0, 0;
    0, 0,      Kr * G_washout, 0, 0];
G_lat_sas = feedback(G_lat, K_sas_lat);

% 3.2 Rolamento (phi_ref -> delta_a): planta negativa, ganhos negativos no sum +-
G_phi = tf(G_lat_sas(4, 1));
C_phi = pidtune(G_phi, 'PI', 2.5);
T_phi = feedback(C_phi * G_phi, 1);

% 3.3 Guinada / Heading em cascata (psi_ref -> phi_ref): agora T_phi > 0, ganho positivo
G_psi_da = tf(G_lat_sas(5, 1));
G_psi = minreal(T_phi * (G_psi_da / G_phi));
C_psi = pidtune(G_psi, 'P', 0.35);
T_psi = feedback(C_psi * G_psi, 1);

%% 4. VERIFICACAO DOS POLOS EM MALHA FECHADA
disp('=== POLOS DE MALHA FECHADA (TODOS DEVEM TER PARTE REAL NEGATIVA) ===');
eig(T_alt)
eig(T_vel)
eig(T_psi)
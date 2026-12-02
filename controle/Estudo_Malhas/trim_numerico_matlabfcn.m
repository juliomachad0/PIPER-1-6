%% trim_linear_matlab.m - Trim e Linearizacao via funcoes do MATLAB (VT0 = 15 m/s, H0 = 100 m)
% clear; clc; % Comentado para nao apagar variaveis do workspace (ex: modo_item3, superficie_item4)

addpath(fullfile(pwd, 'modelos', 'Não Linear'));
%load('Sato_longitudinal_Piper_1_6.mat'); % Carrega par_gen, par_aero, par_prop

%% trim_analitico.m - Trimagem analitica (VT0 = 15 m/s e H0 = 100 m)
%clear; clc;

% Condicao de voo e constantes
VT0 = 20;
H0 = 400;
g = 9.81;

% Atmosfera Padrao ISA a 100 m
T_ar = 288.15 - 0.0065 * H0;
rho = 1.225 * (T_ar / 288.15)^4.2561;
Q = 0.5 * rho * VT0^2;

% Tabela 2.1 - Parametros geometricos
S = 0.8169;
b = 2.34;
c = 0.3491;
AR = 6.7030;
e = 0.8;

% Tabela 2.2 - Parametros inerciais
m = 7.62;
Jxx = 0.5528;
Jyy = 0.6335;
Jzz = 1.0783;
Jxz = 0.0120;

% Tabela 2.3 - Coeficientes longitudinais (VT = 15 m/s)
CL0 = 0.14135;
CD0 = 0.02269;
CM_alpha = -2.0327;
CL_q = 7.3859;
CM_q = -12.9568;
CL_de = 0.3232;
CM_de = -1.1982;
CM0 = 0;

CL_alpha = (2 * pi) / (1 + 2 / AR);
CD_alpha = (2 * CL0 * CL_alpha) / (pi * e * AR);
T_max = 146;

% Tabela 2.4 - Coeficientes latero-direcionais (VT = 15 m/s)
% CY_beta = -0.1373;
% CL_beta = -0.0782;
% CN_beta = 0.0710;
% CY_p = 0.1434;
% CL_p = -0.5095;
% CN_p = -0.0531;
% CY_r = 0.1311;
% CL_r = 0.1969;
% CN_r = -0.0899;
% CY_da = 0;
% CL_da = -0.3421;
% CN_da = -0.0137;
% CY_dr = -0.0926;
% CL_dr = -0.0130;
% CN_dr = 0.0562;
% Tabela 2.4 - Coeficientes latero-direcionais (VT = 20 m/s)
CY_beta = -0.1362;
CL_beta = -0.0494;
CN_beta = 0.0631;
CY_p = 0.0657;
CL_p = -0.5200;
CN_p = -0.0237;
CY_r = 0.1429;
CL_r = 0.1221;
CN_r = -0.0825;
CY_da = 0;
CL_da = -0.3474;
CN_da = -0.0071;
CY_dr = -0.0933;
CL_dr = -0.0134;
CN_dr = 0.0566;
par_aero_prop_constructor;
% Chute inicial: [Pi0 - manete, de0, alpha0]
x0_trim = [0.5; 0.01; 0.05];

% Equacoes de equilibrio (up = 0, wp = 0, qp = 0) resolvidas via fsolve
eq_trim = @(v) [1 0 0 0 0; 0 0 1 0 0; 0 0 0 0 1] * ...
    [1 0 0 0 0 0 0 0 0 0 0 0;
     0 1 0 0 0 0 0 0 0 0 0 0;
     0 0 1 0 0 0 0 0 0 0 0 0;
     0 0 0 1 0 0 0 0 0 0 0 0;
     0 0 0 0 1 0 0 0 0 0 0 0] * ...
    dyn_rigidbody(0, [VT0*cos(v(3)); 0; VT0*sin(v(3)); 0; 0; 0; 0; v(3); 0; 0; 0; -H0], ...
                     [v(1); v(2); 0; 0], par_gen, par_aero, par_prop);

opt = optimoptions('fsolve', 'Display', 'off');
sol = fsolve(eq_trim, x0_trim, opt);

Pi0 = sol(1);
de0 = sol(2);
alpha0 = sol(3);
theta0 = alpha0;
u0 = VT0 * cos(alpha0);
w0 = VT0 * sin(alpha0);

% Vetores de equilibrio (Xe e Ue)
Xe = [u0; 0; w0; 0; 0; 0; 0; theta0; 0; 0; 0; -H0];
Ue = [Pi0; de0; 0; 0];

% Linearizacao numerica (Jacobiano) e desacoplamento
[A_full, B_full, C_full, D_full] = lin(Xe, Ue, par_gen, par_aero, par_prop);

% Longitudinal: x = [u; w; q; theta; zn], u = [Pi; de]
idx_long = [1 3 5 8 12];
idu_long = [1 2];
idy_long = [1 2 5 8 12];

A_long = A_full(idx_long, idx_long);
B_long = B_full(idx_long, idu_long);
C_long = C_full(idy_long, idx_long);
D_long = D_full(idy_long, idu_long);

% Latero-Direcional: x = [v; p; r; phi; psi], u = [da; dr]
idx_lat = [2 4 6 7 9];
idu_lat = [3 4];
idy_lat = [3 4 6 7 9];

A_lat = A_full(idx_lat, idx_lat);
B_lat = B_full(idx_lat, idu_lat);
C_lat = C_full(idy_lat, idx_lat);
D_lat = D_full(idy_lat, idu_lat);

disp('=== EQUILIBRIO VIA FSOLVE (Xe e Ue) ===');
Xe, Ue

disp('=== MATRIZES LONGITUDINAIS (MATLAB) ===');
A_long, B_long, C_long, D_long

disp('=== MATRIZES LATERO-DIRECIONAIS (MATLAB) ===');
A_lat, B_lat, C_lat, D_lat
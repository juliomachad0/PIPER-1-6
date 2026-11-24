%% trim_linear_matlab.m - Trim e Linearizacao via funcoes do MATLAB (VT0 = 15 m/s, H0 = 100 m)
clear; clc;

addpath(fullfile(pwd, 'modelos', 'Não Linear'));
load('Sato_longitudinal_Piper_1_6.mat'); % Carrega par_gen, par_aero, par_prop

VT0 = 15;
H0 = 100;

% Chute inicial: [Pi0, de0, alpha0]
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
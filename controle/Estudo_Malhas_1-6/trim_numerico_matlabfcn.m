%% trim_numerico_matlabfcn.m - Trim e Linearizacao do Piper 1/6 (VT0 = 15 m/s, H0 = 100 m)
%% 0. PARAMETROS FUNDAMENTAIS (Piper 1/6 - Sato_longitudinal_Piper_1_6.mat + equilibrium.m)
% Carrega par_gen, par_aero e par_prop do modelo 1/6 (modelos/Nao Linear) sem alterar o arquivo .mat
load(fullfile('modelos', 'Não Linear', 'Sato_longitudinal_Piper_1_6.mat'));

% Conversao dos coeficientes de controle latero-direcionais de /deg para /rad (x 180/pi)
fator_deg_para_rad = 180 / pi;
par_aero.CY.ca = par_aero.CY.ca * fator_deg_para_rad;
par_aero.CY.cr = par_aero.CY.cr * fator_deg_para_rad;
par_aero.Cl.ca = par_aero.Cl.ca * fator_deg_para_rad;
par_aero.Cl.cr = par_aero.Cl.cr * fator_deg_para_rad;
par_aero.Cn.ca = par_aero.Cn.ca * fator_deg_para_rad;
par_aero.Cn.cr = par_aero.Cn.cr * fator_deg_para_rad;

% Le condicao de voo (VT0, H0) e referencia (Xe_eq_ref, Ue_eq_ref) de equilibrium.m
equilibrium;
Xe_eq_ref = Xe;
Ue_eq_ref = Ue;
VT0 = VT;          % 15 m/s
H0  = -Xe(12);     % 100 m
g   = 9.80665;

%% 1. TRIMAGEM NUMERICA VIA FSOLVE (mesma metodologia da Parte 1)
% Chute inicial: [Pi0 - manete, de0, alpha0]
x0_trim = [Ue_eq_ref(1); Ue_eq_ref(2); Xe_eq_ref(8)];

eq_trim = @(v) [1 0 0 0 0; 0 0 1 0 0; 0 0 0 0 1] * eye(5, 12) * ...
    dyn_rigidbody(0, [VT0*cos(v(3)); 0; VT0*sin(v(3)); 0; 0; 0; 0; v(3); 0; 0; 0; -H0], ...
                     [v(1); v(2); 0; 0], par_gen, par_aero, par_prop);

opt = optimoptions('fsolve', 'Display', 'off');
sol = fsolve(eq_trim, x0_trim, opt);

Pi0    = sol(1);
de0    = sol(2);
alpha0 = sol(3);
theta0 = alpha0;
u0     = VT0 * cos(alpha0);
w0     = VT0 * sin(alpha0);

% Vetores de equilibrio (Xe e Ue)
Xe = [u0; 0; w0; 0; 0; 0; 0; theta0; 0; 0; 0; -H0];
Ue = [Pi0; de0; 0; 0];

%% 2. LINEARIZACAO NUMERICA (JACOBIANO) E DESACOPLAMENTO
[A_full, B_full, C_full, D_full] = lin(Xe, Ue, par_gen, par_aero, par_prop);

% Longitudinal: x = [u; w; q; theta; zn], u = [Pi; de], y = [VT; alpha; q; theta; H]
idx_long = [1 3 5 8 12];
idu_long = [1 2];
idy_long = [1 2 5 8 12];

A_long = A_full(idx_long, idx_long);
B_long = B_full(idx_long, idu_long);
C_long = C_full(idy_long, idx_long);
D_long = D_full(idy_long, idu_long);

% Latero-Direcional: x = [v; p; r; phi; psi], u = [da; dr], y = [beta; p; r; phi; psi]
idx_lat = [2 4 6 7 9];
idu_lat = [3 4];
idy_lat = [3 4 6 7 9];

A_lat = A_full(idx_lat, idx_lat);
B_lat = B_full(idx_lat, idu_lat);
C_lat = C_full(idy_lat, idx_lat);
D_lat = D_full(idy_lat, idu_lat);

fprintf('=== PIPER 1/6: EQUILIBRIO FSOLVE (VT0=%.1f m/s, H0=%.1f m) ===\n', VT0, H0);
fprintf('u0=%.4f | w0=%.4f | alpha0=theta0=%.5f rad (%.2f deg) | Pi0=%.5f | de0=%.5f rad\n', ...
    u0, w0, alpha0, rad2deg(alpha0), Pi0, de0);

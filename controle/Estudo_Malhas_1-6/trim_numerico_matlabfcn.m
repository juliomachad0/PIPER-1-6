%% trim_numerico_matlabfcn.m - Trim e Linearizacao do Piper 1/6 (VT0 = 15 m/s, H0 = 100 m)
%% 0. PARAMETROS FUNDAMENTAIS (Estudo_Malhas_1-6/Sato_longitudinal_Piper_1_6.mat + fallback CL/CD)
% Carrega os parametros atualizados da pasta Estudo_Malhas_1-6 e complementa apenas CL/CD ausentes
S_atual = load(fullfile('controle', 'Estudo_Malhas_1-6', 'Sato_longitudinal_Piper_1_6.mat'));
S_base  = load(fullfile('modelos', 'Não Linear', 'Sato_longitudinal_Piper_1_6.mat'));

par_gen  = S_atual.par_gen;
par_prop = S_atual.par_prop;
par_aero = S_atual.par_aero;

% Complemento de CL e CD (necessarios para sustentacao/arrasto em aerodynamics.m e sfunction_piper.m)
if ~isfield(par_aero, 'CL'), par_aero.CL = S_base.par_aero.CL; end
if ~isfield(par_aero, 'CD'), par_aero.CD = S_base.par_aero.CD; end

% Mapeamento de aliases para compatibilidade com aerodynamics.m (zero->null, de->ce, da->ca, dr->cr)
% Coeficientes ja estao por radiano (sem multiplicacao por 180/pi).
if isfield(par_aero.Cm, 'zero') && ~isfield(par_aero.Cm, 'null')
    par_aero.Cm.null = par_aero.Cm.zero;
end
if isfield(par_aero.Cm, 'de') && ~isfield(par_aero.Cm, 'ce')
    par_aero.Cm.ce = par_aero.Cm.de;
end
for grp = {'CY', 'Cl', 'Cn'}
    g_name = grp{1};
    if isfield(par_aero.(g_name), 'da') && ~isfield(par_aero.(g_name), 'ca')
        par_aero.(g_name).ca = par_aero.(g_name).da;
    end
    if isfield(par_aero.(g_name), 'dr') && ~isfield(par_aero.(g_name), 'cr')
        par_aero.(g_name).cr = par_aero.(g_name).dr;
    end
end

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
disp('=== MATRIZES LONGITUDINAIS (PIPER 1/6) ===');
A_long, B_long
disp('=== MATRIZES LATERO-DIRECIONAIS (PIPER 1/6) ===');
A_lat, B_lat

%% trim_analitico.m - Trimagem analitica (VT0 = 15 m/s e H0 = 100 m)
%clear; clc;
% não está funcionando...
% Condicao de voo e constantes
VT0 = 15;
H0 = 100;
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
CY_beta = -0.1373;
CL_beta = -0.0782;
CN_beta = 0.0710;
CY_p = 0.1434;
CL_p = -0.5095;
CN_p = -0.0531;
CY_r = 0.1311;
CL_r = 0.1969;
CN_r = -0.0899;
CY_da = 0;
CL_da = -0.3421;
CN_da = -0.0137;
CY_dr = -0.0926;
CL_dr = -0.0130;
CN_dr = 0.0562;

% 1. Sustentacao de equilibrio (L = m*g)
CL_trim = (m * g) / (Q * S);

% 2. Sistema 2x2 para angulo de ataque (alpha0) e profundor (de0)
M_coef = [CL_alpha, CL_de;
          CM_alpha, CM_de];
V_indep = [CL_trim - CL0;
           -CM0];

sol = M_coef \ V_indep;
alpha0 = sol(1);
de0 = sol(2);

% 3. Estados longitudinais de equilibrio (voo nivelado: theta0 = alpha0)
theta0 = alpha0;
u0 = VT0 * cos(alpha0);
w0 = VT0 * sin(alpha0);

% 4. Arrasto e manete (T * cos(alpha0) = D)
CD_trim = CD0 + (CL_trim^2) / (pi * e * AR);
D0 = Q * S * CD_trim;
T0 = D0 / cos(alpha0);
Pi0 = T0 / T_max;

% 5. Vetores de equilibrio completos
%x = [u v w p q r phi theta psi pN pE h]'
Xe = [u0; 0; w0; 0; 0; 0; 0; theta0; 0; 0; 0; -H0];
Ue = [Pi0; de0; 0; 0];

disp('=== EQUILIBRIO ANALITICO (Xe e Ue) ===');
Xe, Ue
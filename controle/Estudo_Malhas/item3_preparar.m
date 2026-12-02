%% item3_preparar.m - Prepara o workspace para o Simulink (Item 3)
matrizes_malhas; % Roda trim_analitico e cria A, B, C, D, Xe e Ue

% Adiciona a pasta onde esta a sfunction_piper.m
%addpath(fullfile(pwd, 'modelos', 'Não Linear'));

% 1. Agrupar parametros para a S-Function nao linear (sfunction_piper)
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

% Valores de equilibrio das saidas lineares (para somar na saida do State-Space)
Ye_long = [VT0; alpha0; 0; theta0; H0];
Ye_lat  = [0; 0; 0; 0; 0];

% 2. Calcular autovalores e autovetores dos modos dinamicos (submatrizes 4x4)
[V_long, D_long] = eig(A_long(1:4, 1:4));
[~, ord_long] = sort(abs(imag(diag(D_long))), 'descend');
v_sp = real(V_long(:, ord_long(1))); % Short Period (maior frequencia)
v_ph = real(V_long(:, ord_long(3))); % Fugoide (menor frequencia)

[V_lat, D_lat] = eig(A_lat(1:4, 1:4));
lam_lat = diag(D_lat);
idx_dr = find(abs(imag(lam_lat)) > 1e-3, 1);
idx_reais = find(abs(imag(lam_lat)) <= 1e-3);
[~, ord_reais] = sort(real(lam_lat(idx_reais)));
v_roll   = real(V_lat(:, idx_reais(ord_reais(1)))); % Roll (polo real mais negativo)
v_spiral = real(V_lat(:, idx_reais(ord_reais(2)))); % Espiral (polo real perto de zero)
v_dutch  = real(V_lat(:, idx_dr));                % Dutch Roll (complexo)

% 3. ESCOLHA QUAL MODO TESTAR (mude o numero de 1 a 5 e rode novamente):
% 1 = Short Period | 2 = Fugoide | 3 = Roll | 4 = Dutch Roll | 5 = Espiral
if evalin('base', 'exist(''modo_item3'', ''var'')')
    modo = evalin('base', 'modo_item3');
else
    modo = 1; % Valor padrão caso não tenha sido definido previamente
end

dx0_long = zeros(5, 1);
dx0_lat  = zeros(5, 1);
dx0_nl   = zeros(12, 1);

switch modo
    case 1 % Short Period (simular ~5 s)
        k = 0.15;
        v = k * (v_sp / norm(v_sp));
        dx0_long(1:4) = v;
        dx0_nl([1 3 5 8]) = v;
    case 2 % Fugoide (simular ~80 s)
        k = 0.20;
        v = k * (v_ph / norm(v_ph));
        dx0_long(1:4) = v;
        dx0_nl([1 3 5 8]) = v;
    case 3 % Roll Puro (simular ~2 s)
        k = 0.10;
        v = k * (v_roll / norm(v_roll));
        dx0_lat(1:4) = v;
        dx0_nl([2 4 6 7]) = v;
    case 4 % Dutch Roll (simular ~10 s)
        k = 0.15;
        v = k * (v_dutch / norm(v_dutch));
        dx0_lat(1:4) = v;
        dx0_nl([2 4 6 7]) = v;
    case 5 % Espiral (simular ~30 s)
        k = 0.05;
        v = k * (v_spiral / norm(v_spiral));
        dx0_lat(1:4) = v;
        dx0_nl([2 4 6 7]) = v;
end

% Condicao inicial completa da planta nao linear
X0_nl = Xe + dx0_nl;

disp(['Pronto! Modo ' num2str(modo) ' configurado. Pode rodar o Simulink.']);
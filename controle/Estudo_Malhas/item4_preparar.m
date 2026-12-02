%% item4_preparar.m - Prepara o workspace para o Simulink (Item 4)
matrizes_malhas; % Roda trim_analitico_14 e cria A, B, C, D, Xe e Ue

% Agrupar parametros para a S-Function nao linear (sfunction_piper)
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

% Condicoes iniciais ZERADAS (aeronave parte exatamente do equilibrio)
dx0_long = zeros(5, 1);
dx0_lat  = zeros(5, 1);
X0_nl    = Xe;

% Amplitude pequena do degrau (para manter validade da linearizacao)
d_thr = 0.05;          % +5% de manete
d_ang = deg2rad(2);    % +2 graus (~0.0349 rad) nas superficies aerodinamicas

% ESCOLHA QUAL SUPERFICIE COMANDAR (mude de 1 a 4 e rode novamente):
% 1 = Manete (delta_T) | 2 = Profundor (delta_e) | 3 = Aileron (delta_a) | 4 = Leme (delta_r)
% 1 = Manete (delta_T) | 2 = Profundor (delta_e) | 3 = Aileron (delta_a) | 4 = Leme (delta_r)
if evalin('base', 'exist(''superficie_item4'', ''var'')')
    superficie = evalin('base', 'superficie_item4');
else
    superficie = 1; % Valor padrão caso não tenha sido definido previamente
end

du_long = [0; 0];
du_lat  = [0; 0];
du_nl   = [0; 0; 0; 0];

switch superficie
    case 1 % Comando na Manete (Throttle)
        du_long = [d_thr; 0];
        du_nl   = [d_thr; 0; 0; 0];
    case 2 % Comando no Profundor (Elevator)
        du_long = [0; d_ang];
        du_nl   = [0; d_ang; 0; 0];
    case 3 % Comando no Aileron
        du_lat  = [d_ang; 0];
        du_nl   = [0; 0; d_ang; 0];
    case 4 % Comando no Leme (Rudder)
        du_lat  = [0; d_ang];
        du_nl   = [0; 0; 0; d_ang];
end

disp(['Pronto! Degrau configurado na superficie ' num2str(superficie) '.']);
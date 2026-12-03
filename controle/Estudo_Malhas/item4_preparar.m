%% item4_preparar.m - Prepara o workspace para o Simulink (Item 4)
%% 0. PARAMETROS FUNDAMENTAIS DE TESTE (pequenas perturbacoes ao redor do equilibrio)
d_thr = 0.05;         % Degrau na manete (+5% de throttle)
d_ang = deg2rad(2);   % Degrau nas superficies aerodinamicas (+2 graus)

%% 1. PLANTA, EQUILIBRIO E CONDICOES INICIAIS ZERADAS
matrizes_malhas;           % Carrega A_long, B_long, C_long, D_long, A_lat, B_lat, C_lat, D_lat, Xe, Ue
par_aero_prop_constructor; % Constroi par_gen, par_aero e par_prop

Ye_long = [VT0; alpha0; 0; theta0; H0];
Ye_lat  = [0; 0; 0; 0; 0];

dx0_long = zeros(5, 1);
dx0_lat  = zeros(5, 1);
X0_nl    = Xe;

%% 2. ESCOLHA DA SUPERFICIE DE COMANDO
% 1 = Manete (delta_T) | 2 = Profundor (delta_e) | 3 = Aileron (delta_a) | 4 = Leme (delta_r)
if evalin('base', 'exist(''superficie_item4'', ''var'')')
    superficie = evalin('base', 'superficie_item4');
else
    superficie = 1; % Valor padrao
end

du_long = [0; 0];
du_lat  = [0; 0];
du_nl   = [0; 0; 0; 0];

switch superficie
    case 1
        du_long = [d_thr; 0];
        du_nl   = [d_thr; 0; 0; 0];
        nome_sup = '1. Manete (delta_T)';
        resp_esp = sprintf('X_pi = %+.2f -> aceleracao inicial em u / VT', B_long(1,1));
    case 2
        du_long = [0; d_ang];
        du_nl   = [0; d_ang; 0; 0];
        nome_sup = '2. Profundor (delta_e)';
        resp_esp = sprintf('M_de = %+.2f -> variacao inicial em q (%s)', B_long(3,2), tern(B_long(3,2) < 0, 'picada', 'cabrada'));
    case 3
        du_lat  = [d_ang; 0];
        du_nl   = [0; 0; d_ang; 0];
        nome_sup = '3. Aileron (delta_a)';
        resp_esp = sprintf('L_da = %+.2f -> rolamento inicial p %s', B_lat(2,1), tern(B_lat(2,1) < 0, '< 0 (esquerda)', '> 0 (direita)'));
    case 4
        du_lat  = [0; d_ang];
        du_nl   = [0; 0; 0; d_ang];
        nome_sup = '4. Leme (delta_r)';
        resp_esp = sprintf('N_dr = %+.2f -> guinada inicial r %s', B_lat(3,2), tern(B_lat(3,2) > 0, '> 0 (direita)', '< 0 (esquerda)'));
    otherwise
        error('superficie_item4 invalida (%d). Use 1 a 4.', superficie);
end

fprintf('\nPronto! Degrau configurado: %s | %s\n', nome_sup, resp_esp);

function out = tern(cond, a, b)
    if cond, out = a; else, out = b; end
end

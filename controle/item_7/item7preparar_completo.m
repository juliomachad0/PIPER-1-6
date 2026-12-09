%% item7preparar_completo.m - Prepara workspace para curva circular COM malha longitudinal (Item 7)
% Fluxo: 1) item7preparar_completo -> 2) rodar item7_malha_completa.slx -> 3) item7_plotar

%% 0. PARAMETROS FUNDAMENTAIS DO TESTE (TRAJETORIA CIRCULAR)
psi_rate_deg = 6;              % Taxa de guinada da rampa [deg/s] (mesma de item7preparar_lat.m)
T_sim_item7  = 80;             % Tempo sugerido de simulacao [s]
modo_item7   = 'completo';

%% 1. CARREGAMENTO DA PLANTA E GANHOS DO PIPER 1/6
item5_projeto_controle;        % Carrega A, B, C, D, Xe, Ue, par_* e ganhos (Estudo_Malhas_1-6)

%% 2. REFERENCIAS E SATURACOES
H_ini    = H0;                 % 100 m (altitude mantida pela malha longitudinal)
H_fim    = H0;                 % 100 m
VT_ini   = VT0;                % 15 m/s (velocidade mantida pela malha longitudinal)
VT_fim   = VT0;                % 15 m/s

psi_ini  = 0;
psi_fim  = 0;
psi_rate = deg2rad(psi_rate_deg); % Inclinacao da rampa psi_ref [rad/s]

lim_sup  = deg2rad(25);        % Limite das superficies (+/- 25 deg)

fprintf('\nPronto! [Item 7 - MALHA COMPLETA] psi_rate = %.1f deg/s (Stop Time sugerido: %d s).\n', ...
    psi_rate_deg, T_sim_item7);
disp('Proximo passo: rode item7_malha_completa.slx e depois execute item7_plotar.');

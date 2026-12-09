%% item7preparar_lat.m - Prepara workspace para curva circular SEM malha longitudinal (Item 7)
% Fluxo: 1) item7preparar_lat -> 2) rodar item7_malha_onlylatero.slx -> 3) item7_plotar

%% 0. PARAMETROS FUNDAMENTAIS DO TESTE (TRAJETORIA CIRCULAR)
psi_rate_deg = 6;              % Taxa de guinada da rampa [deg/s] (curva sustentada)
T_sim_item7  = 80;             % Tempo sugerido de simulacao [s]
modo_item7   = 'onlylatero';

%% 1. CARREGAMENTO DA PLANTA E GANHOS DO PIPER 1/6
item5_projeto_controle;        % Carrega A, B, C, D, Xe, Ue, par_* e ganhos (Estudo_Malhas_1-6)

%% 2. REFERENCIAS E SATURACOES
H_ini    = H0;                 % 100 m (constante)
H_fim    = H0;                 % 100 m (sem degrau de altitude)
VT_ini   = VT0;                % 15 m/s (constante)
VT_fim   = VT0;                % 15 m/s (sem degrau de velocidade)

psi_ini  = 0;
psi_fim  = 0;
psi_rate = deg2rad(psi_rate_deg); % Inclinacao da rampa psi_ref [rad/s]

lim_sup  = deg2rad(25);        % Limite das superficies (+/- 25 deg)

fprintf('\nPronto! [Item 7 - SOMENTE LATERO-DIRECIONAL] psi_rate = %.1f deg/s (Stop Time sugerido: %d s).\n', ...
    psi_rate_deg, T_sim_item7);
disp('Proximo passo: rode item7_malha_onlylatero.slx e depois execute item7_plotar.');

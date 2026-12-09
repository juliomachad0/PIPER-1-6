%% item7preparar_bittar_long.m - Estudo de acoplamento Subida (H) <-> Velocidade (VT) (Bittar)
% Fluxo: 1) item7preparar_bittar_long -> 2) rodar item7_malha_completa.slx -> 3) item7_plotar

%% 0. PARAMETROS FUNDAMENTAIS DO TESTE (ACOPLAMENTO BITTAR H <-> VT)
dH_degrau   = 10;              % Degrau isolado de altitude [m] (100 -> 110 m em t = 5 s)
dVT_degrau  = 0;               % Sem degrau de velocidade (VT_ref = 15 m/s constante)
T_sim_item7 = 80;              % Tempo sugerido de simulacao [s]
modo_item7  = 'bittar_long';

%% 1. CARREGAMENTO DA PLANTA E GANHOS DO PIPER 1/6
item5_projeto_controle;

%% 2. REFERENCIAS E SATURACOES
H_ini    = H0;                 % 100 m
H_fim    = H0 + dH_degrau;     % 110 m
VT_ini   = VT0;                % 15 m/s
VT_fim   = VT0 + dVT_degrau;   % 15 m/s

psi_ini  = 0;
psi_fim  = 0;
psi_rate = 0;                  % Sem curva (subida retilinea pura)

lim_sup  = deg2rad(25);

fprintf('\nPronto! [Item 7 - Acoplamento Bittar H <-> VT] Degrau H: %.0f -> %.0f m, VT_ref = %.0f m/s.\n', ...
    H_ini, H_fim, VT_ini);
disp('Proximo passo: rode item7_malha_completa.slx e depois execute item7_plotar.');

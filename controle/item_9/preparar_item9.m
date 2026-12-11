%% preparar_item9.m - Prepara workspace para o Piloto Automatico Completo com Waypoints (Item 9 - Piper 1/6)
% Fluxo manual:
%   1) preparar_item9;
%   2) Rodar controle/item_9/NL_guidance_trabalho2_Item9.slx no Simulink;
%   3) plotar_item9;

%% 0. PARAMETROS DA MISSAO (WAYPOINTS E TEMPO DE SIMULACAO)
% Formato de WPs: [Norte (m), Leste (m), Altitude (m), Velocidade (m/s)]
% WP1 = ponto inicial (equilibrio); Guidance_Star mira inicialmente no WP2.
R_accept    = 80;     % Raio de aceitacao de cada waypoint [m]
T_sim_item9 = 200;    % Tempo de simulacao da missao [s]

%% 1. CARREGAMENTO DA PLANTA E GANHOS DO PIPER 1/6 (ITEM 5)
item5_projeto_controle; % Carrega A,B,C,D, Xe, Ue, par_*, ganhos (Kq, Kp_sas, Kr, C_*, etc.)

%% 2. DEFINICAO DOS WAYPOINTS E LIMITES
WPs = [
      0,    0,  H0,      VT0;       % WP1: Origem (equilibrio: 100 m, 15 m/s)
    500,    0,  H0 - 15, VT0;       % WP2: Norte 500 m, descida para 85 m, 15 m/s
    500,  500,  H0 + 10, VT0 + 2;   % WP3: Curva Leste, subida para 110 m, 17 m/s
      0,  500,  H0,      VT0;       % WP4: Curva Sul, retorno a 100 m, 15 m/s
      0,    0,  H0,      VT0;       % WP5: Retorno a base (0, 0, 100 m, 15 m/s)
];

lim_sup   = deg2rad(25); % Limite das superficies (+/- 25 deg)
theta_ref = theta0;      % Alias de equilibrio de arfagem (caso algum bloco use theta_ref)

fprintf('\nPronto! [Item 9 - Piloto Automatico Completo Piper 1/6]\n');
fprintf('Waypoints: %d pontos | R_accept = %.0f m | Stop Time sugerido: %d s.\n', ...
    size(WPs, 1), R_accept, T_sim_item9);
disp('Proximo passo: rode NL_guidance_trabalho2_Item9.slx e depois execute plotar_item9.');

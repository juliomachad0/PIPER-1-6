%% preparar_t3_xplane.m - Prepara parametros do PA Piper 1/6 para GuidancePA_HIL_XPlane.slx
% Deve ser chamado APOS config.m (que inicializa X-Plane, XPlaneConnect e Navegacao).
% Preserva GlobalSocket, Ts_xplane e variaveis do bloco de navegacao, aplicando os
% ganhos do Trabalho 2/3 (Piper 1/6 + ARI + C_psi = 0.15 + Loiter).

%% 0. PRESERVA PARAMETROS DO X-PLANE DEFINIDOS POR config.m
if exist('Ts_xplane', 'var') && ~isempty(Ts_xplane)
    Ts_xp_saved = Ts_xplane;
else
    Ts_xp_saved = 0.05; % Padrao 20 Hz do config.m
end

if ~exist('Select_CTRL_T3_XP', 'var')
    Select_CTRL_T3_XP = 1;             % 1 = PA Completo MATLAB | 2 = PA Completo HIL (ESP32-S3)
end
if ~exist('missao_t3', 'var')
    missao_t3 = 1;                     % 1 = 6 WPs Alt/Vel var. | 2 = 6 WPs Const. | 3 = Triangulo 3D
end
if ~exist('loiter_mode_t3', 'var')
    loiter_mode_t3 = 1;                % 0 = LOS Unwrap + RL (+/-6 deg/s) | 1 = Orbita Campo Vetorial
end
if ~exist('R_accept', 'var')
    R_accept = 80;                     % Raio de aceitacao de waypoint [m]
end
if ~exist('R_loiter_t3', 'var')
    R_loiter_t3 = 150;                 % Raio da orbita circular de espera [m]
end
if ~exist('T_sim_xp', 'var')
    T_sim_xp = 200;                    % Tempo de simulacao sugerido no X-Plane [s]
end
t3_xplane_262 = T_sim_xp;              % Variavel de Stop Time configurada em GuidancePA_HIL_XPlane.slx
if ~exist('HIL_MCUport', 'var')
    HIL_MCUport = 'COM9';              % Porta serial do ESP32-S3
end

%% 1. LIMPEZA SERIAL E CARREGAMENTO DOS GANHOS DO PIPER 1/6 (TRABALHO 2/3)
clear hil_serial_t3_item1;
try
    sp_old = serialportfind;
    if ~isempty(sp_old), delete(sp_old); end
catch
end

discretizar_item8; % Carrega par_*, Xe, Ue, H0, VT0, theta0, ganhos PID/SAS do Piper 1/6

% Restaura a taxa de amostragem do X-Plane (config.m) e sincroniza Ts_hil com ela
% (esp32_pa_piper16.ino recalcula automaticamente Tustin/Washout para o Ts enviado via CFG_UPLOAD)
Ts_xplane   = Ts_xp_saved;
Ts_hil      = Ts_xplane;
HIL_MCUbaud = 115200;                  % Taxa serial de esp32_pa_piper16.ino

% Interconexao Aileron-Leme (ARI) + ganho de proa C_psi (curvas mais fechadas no X-Plane)
K_ari = -B_lat(3, 1) / B_lat(3, 2);    % ~ -0.3716
C_psi = 0.25;

%% 2. MISSOES DE REFERENCIA (MINIMO 4 WPs CADA)
switch missao_t3
    case 1
        nome_missao_t3 = 'Missao 1 - Percurso 6 WPs (Alt e Vel variaveis)';
        WPs = [
              0,    0,  H0,      VT0;
            300,    0,  H0 - 15, VT0;
            500,  100,  H0 + 10, VT0 + 2;
            500,  400,  H0,      VT0;
            300,  500,  H0,      VT0;
              0,  500,  H0,      VT0;
        ];
    case 2
        nome_missao_t3 = 'Missao 2 - Percurso 6 WPs (Alt e Vel constantes)';
        WPs = [
              0,    0,  H0,  VT0;
            300,    0,  H0,  VT0;
            500,  100,  H0,  VT0;
            500,  400,  H0,  VT0;
            300,  500,  H0,  VT0;
              0,  500,  H0,  VT0;
        ];
    case 3
        nome_missao_t3 = 'Missao 3 - Triangulo Estendido 3D (4 WPs)';
        WPs = [
              0,    0,  H0,      VT0;
            700,    0,  H0 + 25, VT0 + 1;
            350,  600,  H0 - 15, VT0;
              0,    0,  H0,      VT0;
        ];
    otherwise
        error('missao_t3 deve ser 1, 2 ou 3.');
end

%% 3. PUBLICACAO NO BASE WORKSPACE (COMPATIBILIDADE TOTAL COM GuidancePA_HIL_XPlane.slx)
lim_sup      = deg2rad(25);
psi_rate_lim = deg2rad(6);
theta_ref    = theta0;
Xe_init      = Xe;
h_eq         = H0;

% Sincroniza seletor X-Plane com o seletor lido por hil_serial_t3_item1.m
seletor_controle_mnl_t3    = Select_CTRL_T3_XP;
seletor_controle_mnl_item8 = Select_CTRL_T3_XP;

assignin('base', 'Select_CTRL_T3_XP',          Select_CTRL_T3_XP);
assignin('base', 'seletor_controle_mnl_t3',    seletor_controle_mnl_t3);
assignin('base', 'seletor_controle_mnl_item8', seletor_controle_mnl_item8);
assignin('base', 'missao_t3',                  missao_t3);
assignin('base', 'nome_missao_t3',             nome_missao_t3);
assignin('base', 'loiter_mode_t3',             loiter_mode_t3);
assignin('base', 'R_accept',                   R_accept);
assignin('base', 'R_loiter_t3',                R_loiter_t3);
assignin('base', 'T_sim_xp',                   T_sim_xp);
assignin('base', 't3_xplane_262',              t3_xplane_262);
assignin('base', 'WPs',                        WPs);
assignin('base', 'Xe_init',                    Xe_init);
assignin('base', 'h_eq',                       h_eq);
assignin('base', 'lim_sup',                    lim_sup);
assignin('base', 'psi_rate_lim',               psi_rate_lim);
assignin('base', 'theta_ref',                  theta_ref);
assignin('base', 'K_ari',                      K_ari);
assignin('base', 'C_psi',                      C_psi);
assignin('base', 'Ts_xplane',                  Ts_xplane);
assignin('base', 'Ts_hil',                     Ts_hil);
assignin('base', 'HIL_MCUport',                HIL_MCUport);
assignin('base', 'HIL_MCUbaud',                HIL_MCUbaud);

if Select_CTRL_T3_XP == 1
    str_modo = '1 (PA Completo MATLAB no X-Plane)';
else
    str_modo = sprintf('2 (PA Completo HIL ESP32-S3 no X-Plane em %s @ %d baud)', HIL_MCUport, HIL_MCUbaud);
end

fprintf('\n============================================================================\n');
fprintf('Pronto! [Trabalho 3 - Item 2 / X-Plane]\n');
fprintf('  Modo PA  : %s\n', str_modo);
fprintf('  Missao   : %s (%d WPs | R_accept=%.0f m | Loiter=%d, R_loiter=%.0f m)\n', ...
    nome_missao_t3, size(WPs,1), R_accept, loiter_mode_t3, R_loiter_t3);
fprintf('  Taxa     : %.1f Hz (Ts_xplane = Ts_hil = %.3f s) | K_ari = %.4f | C_psi = %.2f\n', ...
    1/Ts_xplane, Ts_xplane, K_ari, C_psi);
fprintf('============================================================================\n');

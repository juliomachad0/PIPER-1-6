%% preparar_t3_item1.m - Prepara workspace para o Trabalho 3 Item 1 (PA Completo: MATLAB vs HIL ESP32-S3)
% Fluxo manual:
%   1) Defina seletor_controle_mnl_t3 = 1 (PA MATLAB) ou 2 (PA HIL ESP32-S3);
%   2) Opcional: escolha missao_t3 (1, 2 ou 3) e loiter_mode_t3 (0 = LOS Item 9 | 1 = Orbita Circular);
%   3) preparar_t3_item1;
%   4) Rodar HIL/26_2_Trabalho_3/item1_HIl_with_guidance_embedded.slx no Simulink;
%   5) plotar_e_salvar_t3_item1;
%   6) Apos rodar os 2 modos: comparar_t3_item1_manual;

%% 0. PARAMETROS CONFIGURAVEIS (COM PADROES SEGUROS)
if ~exist('seletor_controle_mnl_t3', 'var')
    seletor_controle_mnl_t3 = 1;       % 1 = PA Completo MATLAB | 2 = PA Completo HIL ESP32-S3
end
if ~exist('missao_t3', 'var')
    missao_t3 = 1;                     % 1 = Circuito Quadrado 3D | 2 = Quadrado Alt/Vel Const. | 3 = Triangulo 3D
end
if ~exist('loiter_mode_t3', 'var')
    loiter_mode_t3 = 1;                % 0 = LOS Unwrap + Rate Limiter (+/-6 deg/s) | 1 = Orbita Circular Campo Vetorial
end
if ~exist('R_accept', 'var')
    R_accept = 80;                     % Raio de aceitacao de waypoint [m]
end
if ~exist('R_loiter_t3', 'var')
    R_loiter_t3 = 150;                 % Raio da orbita circular de espera (Item 1.2) [m]
end
if ~exist('T_sim_t3', 'var')
    T_sim_t3 = 260;                    % Tempo de simulacao [s] (suficiente para completar WPs + orbitar ultimo WP)
end
if ~exist('HIL_MCUport', 'var')
    HIL_MCUport = 'COM9';              % Porta serial do ESP32-S3 (ajuste conforme Gerenciador de Dispositivos)
end
if ~exist('HIL_MCUbaud', 'var')
    HIL_MCUbaud = 115200;              % Taxa serial (mesma de esp32_pa_piper16.ino)
end

%% 1. LIMPEZA SERIAL E CARREGAMENTO DA PLANTA / GANHOS (PIPER 1/6 - ITEM 5 & 8)
clear hil_serial_t3_item1;
try
    sp_old = serialportfind;
    if ~isempty(sp_old), delete(sp_old); end
catch
end

discretizar_item8; % Carrega par_*, Xe, Ue, H0, VT0, theta0, ganhos, Ts_hil = 0.02 s e Ts_xplane

% Interconexao Aileron-Leme (ARI) calculada da matriz B_lat para cancelar guinada adversa (Cn_da < 0):
% Com ARI, o zero RHP em phi_ref -> psi dobra de +0.196 para +0.389 rad/s, permitindo C_psi = 0.15
% com margem de ganho GM = 8.4 dB e margem de fase PM = 55.0 deg (curvas de 90 deg limpas sem giro adverso).
K_ari = -B_lat(3, 1) / B_lat(3, 2);    % ~ -0.3716 (du_r_ari = K_ari * du_a)
C_psi = 0.15;                          % Ganho de proa atualizado com ARI (tau_psi ~ 10 s)

%% 2. DEFINICAO DAS 3 MISSOES DE REFERENCIA (MINIMO 4 WPs CADA)
% Formato: [Norte (m), Leste (m), Altitude (m), Velocidade (m/s)]
% WP1 = origem (equilibrio: 0, 0, H0=100 m, VT0=15 m/s). A guiagem inicia mirando WP2.
switch missao_t3
    case 1
        nome_missao_t3 = 'Conjunto 1 - Percurso 6 WPs (Alt e Vel variaveis)';
        WPs = [
              0,    0,  H0,      VT0;       % WP1: Origem (100 m, 15 m/s)
            300,    0,  H0 - 15, VT0;       % WP2: Norte 300 m, descida para 85 m, 15 m/s
            500,  100,  H0 + 10, VT0 + 2;   % WP3: Subida para 110 m, 17 m/s
            500,  400,  H0,      VT0;       % WP4: Retorno a 100 m, 15 m/s
            300,  500,  H0,      VT0;       % WP5: Sul-Leste, 100 m, 15 m/s
              0,  500,  H0,      VT0;       % WP6: Ponto final (orbita/loiter em 0, 500)
        ];
    case 2
        nome_missao_t3 = 'Conjunto 2 - Percurso 6 WPs (Alt e Vel constantes)';
        WPs = [
              0,    0,  H0,  VT0;           % WP1: Origem (100 m, 15 m/s)
            300,    0,  H0,  VT0;           % WP2: Norte 300 m
            500,  100,  H0,  VT0;           % WP3: Nordeste
            500,  400,  H0,  VT0;           % WP4: Leste
            300,  500,  H0,  VT0;           % WP5: Sul-Leste
              0,  500,  H0,  VT0;           % WP6: Ponto final (orbita/loiter em 0, 500)
        ];
    case 3
        nome_missao_t3 = 'Missao 3 - Triangulo Estendido 3D (Subida e Descida)';
        WPs = [
              0,    0,  H0,      VT0;       % WP1: Origem (100 m, 15 m/s)
            700,    0,  H0 + 25, VT0 + 1;   % WP2: Norte 700 m, subida para 125 m, 16 m/s
            350,  600,  H0 - 15, VT0;       % WP3: Nordeste, descida para 85 m, 15 m/s
              0,    0,  H0,      VT0;       % WP4: Retorno a base (100 m, 15 m/s)
        ];
    otherwise
        error('missao_t3 deve ser 1, 2 ou 3.');
end

%% 3. ALIASES E PUBLICACAO NO BASE WORKSPACE (COMPATIBILIDADE SIMULINK)
lim_sup      = deg2rad(25);            % Saturacao fisica superficies e phi_ref (+/- 25 deg)
psi_rate_lim = deg2rad(6);             % Rate Limiter da referencia de proa (+/- 6 deg/s)
theta_ref    = theta0;                 % Alias equilibrio arfagem (bloco Constant theta0/theta_ref)
Xe_init      = Xe;

% Alias tambem com o nome antigo do Item 8 caso o usuario mantenha o bloco Seletor_item8 inalterado
seletor_controle_mnl_item8 = seletor_controle_mnl_t3;

assignin('base', 'seletor_controle_mnl_t3',    seletor_controle_mnl_t3);
assignin('base', 'seletor_controle_mnl_item8', seletor_controle_mnl_item8);
assignin('base', 'missao_t3',                  missao_t3);
assignin('base', 'nome_missao_t3',             nome_missao_t3);
assignin('base', 'loiter_mode_t3',             loiter_mode_t3);
assignin('base', 'R_accept',                   R_accept);
assignin('base', 'R_loiter_t3',                R_loiter_t3);
assignin('base', 'T_sim_t3',                   T_sim_t3);
assignin('base', 'WPs',                        WPs);
assignin('base', 'Xe_init',                    Xe_init);
assignin('base', 'lim_sup',                    lim_sup);
assignin('base', 'psi_rate_lim',               psi_rate_lim);
assignin('base', 'theta_ref',                  theta_ref);
assignin('base', 'K_ari',                      K_ari);
assignin('base', 'C_psi',                      C_psi);
assignin('base', 'HIL_MCUport',                HIL_MCUport);
assignin('base', 'HIL_MCUbaud',                HIL_MCUbaud);

if seletor_controle_mnl_t3 == 1
    str_modo = '1 (PA Completo em MATLAB no MNL)';
elseif seletor_controle_mnl_t3 == 2
    str_modo = sprintf('2 (PA Completo HIL ESP32-S3 em %s @ %d baud)', HIL_MCUport, HIL_MCUbaud);
else
    error('seletor_controle_mnl_t3 deve ser 1 (MATLAB) ou 2 (HIL).');
end

if loiter_mode_t3 == 0
    str_loiter = '0 (LOS Unwrap + Rate Limiter +/-6 deg/s - Item 9)';
else
    str_loiter = sprintf('1 (Orbita Circular Campo Vetorial, R_loiter = %.0f m)', R_loiter_t3);
end

fprintf('\n============================================================================\n');
fprintf('Pronto! [Trabalho 3 - Item 1]\n');
fprintf('  Modo PA : %s\n', str_modo);
fprintf('  Missao  : %s (%d WPs, R_accept = %.0f m)\n', nome_missao_t3, size(WPs,1), R_accept);
fprintf('  Loiter  : %s\n', str_loiter);
fprintf('  Ts_hil  : %.3f s (%.0f Hz) | Stop Time sugerido: %d s\n', Ts_hil, 1/Ts_hil, T_sim_t3);
fprintf('============================================================================\n');
disp('Proximo passo: rode HIL/26_2_Trabalho_3/item1_HIl_with_guidance_embedded.slx e depois plotar_e_salvar_t3_item1.');

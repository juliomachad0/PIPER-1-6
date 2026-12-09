%% preparar_item8.m - Prepara workspace para simulacao do Item 8 (MATLAB vs HIL no Arduino)
% Fluxo manual:
%   1) seletor_controle_mnl_item8 = 1 (MATLAB) ou 2 (HIL Arduino);
%   2) preparar_item8;
%   3) Rodar controle/item_8/item8_malha_HIL.slx no Simulink;
%   4) plotar_e_salvar_item8;
%   5) Apos rodar os 2 modos: item8_comparar_manual;

%% 0. PARAMETROS FUNDAMENTAIS DO TESTE (ITEM 8)
if ~exist('seletor_controle_mnl_item8', 'var')
    seletor_controle_mnl_item8 = 1; % 1 = Controle MATLAB | 2 = Controle HIL (Arduino)
end
if ~exist('HIL_MCUport', 'var')
    HIL_MCUport = 'COM4';           % Porta serial do Arduino Mega (ajuste se necessario)
end
if ~exist('HIL_MCUbaud', 'var')
    HIL_MCUbaud = 115200;           % Taxa serial (mesma de arduino_hil_piper16.ino)
end

dH_item8     = 10;                  % Degrau de altitude [m] (100 -> 110 m em t = 5 s)
dVT_item8    = 2;                   % Degrau de velocidade [m/s] (15 -> 17 m/s em t = 5 s)
psi_rate_deg = 3;                   % Rampa suave de guinada [deg/s] (0 -> 180 deg em 60 s)
T_sim_item8  = 60;                  % Tempo de simulacao [s]

%% 1. PLANTA, GANHOS E DISCRETIZACAO (50 Hz / Ts_hil = 0.02 s)
clear hil_serial_item8;             % Garante porta serial limpa antes de nova simulacao
discretizar_item8;                  % Carrega A,B,C,D, Xe, Ue, par_*, ganhos, Ts_hil e Ts_xplane

%% 2. REFERENCIAS E SATURACOES
H_ini    = H0;                      % 100 m
H_fim    = H0 + dH_item8;           % 110 m
VT_ini   = VT0;                     % 15 m/s
VT_fim   = VT0 + dVT_item8;         % 17 m/s
psi_ini  = 0;
psi_fim  = deg2rad(20);             % (caso use Step em psi_ref)
psi_rate = deg2rad(psi_rate_deg);   % (caso use Ramp em psi_ref, igual ao Item 7)
lim_sup  = deg2rad(25);

% Garante visibilidade no base workspace para o Simulink e para hil_serial_item8
assignin('base', 'seletor_controle_mnl_item8', seletor_controle_mnl_item8);
assignin('base', 'HIL_MCUport', HIL_MCUport);
assignin('base', 'HIL_MCUbaud', HIL_MCUbaud);

if seletor_controle_mnl_item8 == 1
    nome_modo = '1 (CONTROLE MATLAB no MNL)';
elseif seletor_controle_mnl_item8 == 2
    nome_modo = sprintf('2 (CONTROLE HIL ARDUINO em %s @ %d baud)', HIL_MCUport, HIL_MCUbaud);
else
    error('seletor_controle_mnl_item8 deve ser 1 (MATLAB) ou 2 (HIL).');
end

fprintf('\nPronto! [Item 8] Modo selecionado: %s | Ts_hil = %.3f s | Stop Time sugerido: %d s.\n', ...
    nome_modo, Ts_hil, T_sim_item8);
disp('Proximo passo: rode item8_malha_HIL.slx e depois execute plotar_e_salvar_item8.');

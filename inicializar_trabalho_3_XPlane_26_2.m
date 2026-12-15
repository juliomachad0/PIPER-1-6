%% inicializar_trabalho_3_XPlane_26_2.m
% Script principal do Trabalho 3 — Item 2 (PA MATLAB vs PA HIL ESP32-S3 no X-Plane)
% Baseado em inicializar_UI.m (inicializa Navegacao + X-Plane via config.m e aplica
% os ganhos do Piloto Automatico Piper 1/6 + ARI + Loiter do Trabalho 2/3).

%% Reset all variables, functions, figures and parameters
close all; clear all;
restoredefaultpath; rehash toolboxcache; close all hidden;
clear classes; clear functions; clearvars -global; clc;

%% Adding essential paths
rootDir = fileparts(mfilename('fullpath'));
addpath(fullfile(rootDir, 'guiagem'));
addpath(fullfile(rootDir, 'controle', 'Estudo_Malhas_1-6'));
addpath(fullfile(rootDir, 'controle', 'item_8'));
addpath(fullfile(rootDir, 'HIL', '26_2_Trabalho_3'));
addpath(fullfile(rootDir, 'HIL', '26_2_Trabalho_3_XPlane'));

%% Setting up Navigation & Telemetry (identico a inicializar_UI.m)
range_time_without_correction = [0 0];
assignin('base', 'range_time_without_correction', range_time_without_correction);

activate_telemetry          = true;
consider_FK_in_telemetry    = false;
ins_telemetry_time_interval = 5.0;
assignin('base', 'activate_telemetry',          activate_telemetry);
assignin('base', 'consider_FK_in_telemetry',    consider_FK_in_telemetry);
assignin('base', 'ins_telemetry_time_interval', ins_telemetry_time_interval);

%% 1. Inicializa X-Plane, XPlaneConnect, Bloco de Navegacao e caminhos base
config;

%% 2. Configuracao do PA Trabalho 3 (Piper 1/6 + ARI + Loiter) — sobrescreve ganhos antigos do config.m
HIL_MCUport       = 'COM9';   % Porta serial do ESP32-S3 (pode alterar tambem na GUI)
Select_CTRL_T3_XP = 1;        % 1 = PA MATLAB no X-Plane | 2 = PA HIL ESP32-S3 no X-Plane (pode alterar na GUI)
missao_t3         = 1;        % 1 = 6 WPs Alt/Vel var. | 2 = 6 WPs Const. | 3 = Triangulo 3D
loiter_mode_t3    = 1;        % 0 = LOS Unwrap + RL (+/-6 deg/s) | 1 = Orbita Circular Campo Vetorial
preparar_t3_xplane;

%% 3. Abre interface visual de Waypoints para o X-Plane (GuidancePA_HIL_XPlane.slx)
gui_waypoints_t3_xplane;

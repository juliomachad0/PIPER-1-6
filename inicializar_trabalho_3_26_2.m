%% inicializar_trabalho_3_26_2.m - Script central de execucao do Trabalho 3 (EA-291)
% Descomente UM bloco por vez e pressione Run (F5).

clear all; close all; clc;

%% Paths necessarios (Piper 1/6, Controle Item 5/8/9, HIL Trabalho 3)
addpath(fullfile(pwd, 'modelos', 'Não Linear'));
addpath(fullfile(pwd, 'controle', 'Estudo_Malhas_1-6'));
addpath(fullfile(pwd, 'controle', 'item_8'));
addpath(fullfile(pwd, 'controle', 'item_9'));
addpath(fullfile(pwd, 'HIL', '26_2_Trabalho_3'));
addpath(fullfile(pwd, 'HIL', 'HIL_MatlabBridge'));

%% ========================================================================
%% TRABALHO 3 — ITEM 1.1: PA COMPLETO (GUIAGEM + CONTROLE) NO ESP32-S3 (HIL)
%% ========================================================================
% Configuracao geral:
%   HIL_MCUport             : porta COM do ESP32-S3 (verifique no Gerenciador de Dispositivos)
%   seletor_controle_mnl_t3 : 1 = PA Completo MATLAB | 2 = PA Completo HIL (ESP32-S3)
%   missao_t3               : 1 = Quadrado 3D | 2 = Quadrado Nivelado | 3 = Triangulo 3D
%   loiter_mode_t3          : 0 = LOS Unwrap + Rate Limiter (+/-6 deg/s) | 1 = Orbita Circular (R=120 m)

% --- Opcao A (RECOMENDADA): Interface Visual de Waypoints (MATLAB ou HIL ESP32-S3) ---
HIL_MCUport             = 'COM9';
seletor_controle_mnl_t3 = 1;       % Pode trocar direto na janela da GUI (1=MATLAB | 2=HIL)
missao_t3               = 1;
loiter_mode_t3          = 1;
preparar_t3_item1;
gui_waypoints_t3_item1;

% --- Opcao B: Execucao Manual sem GUI (rodar .slx -> plotar_e_salvar_t3_item1 -> comparar_t3_item1_manual) ---
% HIL_MCUport             = 'COM9';
% seletor_controle_mnl_t3 = 1;
% missao_t3               = 1;
% loiter_mode_t3          = 1;
% preparar_t3_item1;

% --- Opcao B: Fluxo Automatico Completo (MATLAB + HIL ESP32-S3 + Comparacao + Figuras 300 dpi) ---
% HIL_MCUport    = 'COM9';
% missao_t3      = 1;
% loiter_mode_t3 = 1;
% t3_item1_preparar_rodar_comparar_salvar;

%% ========================================================================
%% TRABALHO 3 — ITEM 1.2: ESTUDO E COMPARACAO DE LOITER NO ULTIMO WAYPOINT
%% ========================================================================
% Compara Modo 0 (LOS Unwrap + Rate Limiter +/-6 deg/s) vs Modo 1 (Orbita Circular R=120 m) em T=280 s:
% missao_t3 = 1;
% comparar_t3_item1_2_loiter;

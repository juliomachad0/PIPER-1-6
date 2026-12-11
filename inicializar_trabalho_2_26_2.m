clear all; close all; clc;
addpath(fullfile(pwd, 'modelos', 'Não Linear'));
%% 1. entre o item 3 e 6, ESCOLHER apenas um dos path abaixo
%% 2. para o trabalho o principal é o Estudo_Malhas_1-6
% addpath(fullfile(pwd, 'controle', 'Estudo_Malhas')); % validação com 1/4
addpath(fullfile(pwd, 'controle', 'Estudo_Malhas_1-6')); % trabalho de fato
% item 7
addpath(fullfile(pwd, 'controle', 'item_7'));
% item 8
addpath(fullfile(pwd, 'controle', 'item_8'));
% item 9
addpath(fullfile(pwd, 'controle', 'item_9'));
%% ESCOLHA DO QUE SIMULAR ABAIXO - descomente um item por vez e simule. 
%----------------------------------------------
%% ITEM 3
%% 1 = Short Period | 2 = Fugoide | 3 = Roll | 4 = Dutch Roll | 5 = Espiral
% modo_item3 = 4;
% assignin('base','modo_item3',modo_item3)
% item3_preparar;
%% ITEM 4
%% 1 = Manete (delta_T) | 2 = Profundor (delta_e) | 3 = Aileron (delta_a) | 4 = Leme (delta_r)
% superficie_item4 = 1;
% assignin('base', 'superficie_item4', superficie_item4);
% item4_preparar;
%% ITEM 5
% item5_projeto_controle;
%% ITEM 6 (Testando malha fechada)
% item6_preparar;
%% ITEM 7 (Curva circular: sem long vs com long)
%% rodar um desses itens por vez -> depois rodar o .slx e depois o item7_plotar.m
% item7preparar_lat;          % para rodar item7_malha_so_laterod.slx manualmente
%item7preparar_completo;     % para rodar item7_malha_completa.slx manualmente
%% rodar tudo e gerar resutlados para o relatorio
% item7_rodar_e_comparar;     % roda os 2 modelos e plota Trajetoria (xE x xN) + H(t) + erros
%% ITEM 7 (Outro acoplamento Bittar: Subida H <-> Velocidade VT)
% item7preparar_bittar_long;  % prepara para rodar item7_malha_completa.slx
% item7_plotar_bittar_long;   % plota (ou roda e plota) o acoplamento H <-> VT
%% ITEM 8 (1 = Controle MATLAB no MNL | 2 = Controle HIL Arduino no MNL)
% HIL_MCUport = 'COM9';                % ajuste se o Arduino estiver em outra porta
% seletor_controle_mnl_item8 = 2;
% preparar_item8;                      % depois rode item8_malha_HIL.slx e e depois plotar_e_salvar_item8
% item8_comparar_manual;               % apos salvar os dois .mat (rodar o modo 1 e modo 2 e plotar/salvar os dados)
%% comentar os anteriores para rodar esse:
% item8_preparar_rodar_comparar_salvar; % fluxo automatico completo (modos 1 e 2 + figuras)
%% ITEM 9 (Piloto Automatico Completo com Waypoints - Piper 1/6)
preparar_item9;                      % prepara para rodar NL_guidance_trabalho2_Item9.slx e depois plotar_item9
gui_waypoints_item9;                 % abre interface visual para clicar waypoints e simular NL_guidance_trabalho2_Item9.slx
% item9_preparar_rodar_plotar_salvar;  % fluxo automatico completo + figuras 300 dpi
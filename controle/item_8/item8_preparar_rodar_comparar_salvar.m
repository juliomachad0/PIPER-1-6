%% item8_preparar_rodar_comparar_salvar.m - Fluxo automatico completo do Item 8 (MATLAB + HIL + Figuras)
% Executa automaticamente:
%   1) Modo 1 (Controle MATLAB no MNL) -> salva dados_item8_controle_matlab.mat
%   2) Modo 2 (Controle HIL Arduino no MNL) -> salva dados_item8_controle_HIL.mat
%   3) item8_comparar_manual -> gera graficos comparativos e tabela de erros
%   4) Exporta figuras em 300 dpi para controle/item_8/figuras_item8/

close all;
pasta_item8 = fileparts(mfilename('fullpath'));
dir_figs    = fullfile(pasta_item8, 'figuras_item8');
if ~exist(dir_figs, 'dir'), mkdir(dir_figs); end

%% 1. MODO 1: CONTROLE MATLAB NO MODELO NAO LINEAR
fprintf('\n================ [1/3] EXECUTANDO MODO 1: CONTROLE MATLAB ================\n');
seletor_controle_mnl_item8 = 1;
preparar_item8;
out = sim('item8_malha_HIL.slx', 'StopTime', num2str(T_sim_item8));
plotar_e_salvar_item8;
close all;

%% 2. MODO 2: CONTROLE HIL (ARDUINO) NO MODELO NAO LINEAR
fprintf('\n================ [2/3] EXECUTANDO MODO 2: CONTROLE HIL (ARDUINO) ================\n');
seletor_controle_mnl_item8 = 2;
preparar_item8;
out = sim('item8_malha_HIL.slx', 'StopTime', num2str(T_sim_item8));
plotar_e_salvar_item8;
clear hil_serial_item8; % Libera porta COM ao finalizar
close all;

%% 3. COMPARACAO E EXPORTACAO DAS FIGURAS EM 300 DPI
fprintf('\n================ [3/3] COMPARANDO E SALVANDO FIGURAS ================\n');
item8_comparar_manual;

figs = findall(0, 'Type', 'figure');
for i = 1:numel(figs)
    nm = get(figs(i), 'Name');
    if contains(nm, 'Comparacao')
        exportgraphics(figs(i), fullfile(dir_figs, 'item8_comparacao_respostas.png'), 'Resolution', 300);
    elseif contains(nm, 'Erros')
        exportgraphics(figs(i), fullfile(dir_figs, 'item8_comparacao_erros.png'), 'Resolution', 300);
    end
end
fprintf('Figuras do Item 8 exportadas em 300 dpi para: %s\n', dir_figs);

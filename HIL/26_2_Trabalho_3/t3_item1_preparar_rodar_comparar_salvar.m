%% t3_item1_preparar_rodar_comparar_salvar.m
% Fluxo automatico completo do Trabalho 3 Item 1:
%   1) Roda PA Completo MATLAB (seletor = 1) no modelo item1_HIl_with_guidance_embedded.slx
%   2) Roda PA Completo HIL ESP32-S3 (seletor = 2) no mesmo modelo (upload automatico de WPs e CFG)
%   3) Compara ambos e exporta figuras em 300 dpi para HIL/26_2_Trabalho_3/figuras_t3_item1/

close all;
pasta_t3 = fileparts(mfilename('fullpath'));
dir_figs = fullfile(pasta_t3, 'figuras_t3_item1');
if ~exist(dir_figs, 'dir'), mkdir(dir_figs); end

mdl_path = fullfile(pasta_t3, 'item1_HIl_with_guidance_embedded.slx');
if ~exist('missao_t3', 'var'),      missao_t3 = 1;      end
if ~exist('loiter_mode_t3', 'var'), loiter_mode_t3 = 1; end
if ~exist('T_sim_t3', 'var'),       T_sim_t3 = 260;     end

% --- 1) PA MATLAB ---
seletor_controle_mnl_t3 = 1;
preparar_t3_item1;
out = sim(mdl_path, 'StopTime', num2str(T_sim_t3));
plotar_e_salvar_t3_item1;
close all;

% --- 2) PA HIL ESP32-S3 ---
seletor_controle_mnl_t3 = 2;
preparar_t3_item1;
out = sim(mdl_path, 'StopTime', num2str(T_sim_t3));
plotar_e_salvar_t3_item1;
close all;

% --- 3) Comparacao e exportacao de figuras ---
comparar_t3_item1_manual;

figs = findall(0, 'Type', 'figure');
for i = 1:numel(figs)
    nm = get(figs(i), 'Name');
    if contains(nm, 'Trajetoria')
        exportgraphics(figs(i), fullfile(dir_figs, sprintf('t3_item1_trajetoria_m%d_loiter%d.png', missao_t3, loiter_mode_t3)), 'Resolution', 300);
    elseif contains(nm, 'Variaveis')
        exportgraphics(figs(i), fullfile(dir_figs, sprintf('t3_item1_variaveis_m%d_loiter%d.png', missao_t3, loiter_mode_t3)), 'Resolution', 300);
    end
end
fprintf('Figuras comparativas exportadas em 300 dpi para: %s\n', dir_figs);

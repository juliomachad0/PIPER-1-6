%% item9_preparar_rodar_plotar_salvar.m - Fluxo automatico completo do Item 9 (Piloto Automatico Piper 1/6)
% Executa preparar_item9 -> sim('NL_guidance_trabalho2_Item9.slx') -> plotar_item9
% e exporta as 3 figuras em 300 dpi para controle/item_9/figuras_item9/.

close all;
pasta_item9 = fileparts(mfilename('fullpath'));
dir_figs    = fullfile(pasta_item9, 'figuras_item9');
if ~exist(dir_figs, 'dir'), mkdir(dir_figs); end

preparar_item9;
out = sim('NL_guidance_trabalho2_Item9.slx', 'StopTime', num2str(T_sim_item9));
plotar_item9;

figs = findall(0, 'Type', 'figure');
for i = 1:numel(figs)
    nm = get(figs(i), 'Name');
    if contains(nm, 'Trajetoria')
        exportgraphics(figs(i), fullfile(dir_figs, 'item9_trajetoria_2d_3d.png'), 'Resolution', 300);
    elseif contains(nm, 'Variaveis')
        exportgraphics(figs(i), fullfile(dir_figs, 'item9_variaveis_voo.png'), 'Resolution', 300);
    elseif contains(nm, 'Atuadores')
        exportgraphics(figs(i), fullfile(dir_figs, 'item9_atuadores.png'), 'Resolution', 300);
    end
end
fprintf('Figuras do Item 9 exportadas em 300 dpi para: %s\n', dir_figs);

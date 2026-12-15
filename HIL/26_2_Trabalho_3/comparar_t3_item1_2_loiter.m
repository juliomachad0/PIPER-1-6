%% comparar_t3_item1_2_loiter.m - Estudo comparativo do Item 1.2 (Loiter no Ultimo Waypoint)
% Executa automaticamente o modelo item1_HIl_with_guidance_embedded.slx em modo PA MATLAB
% para os dois modos de comportamento no ultimo WP (T_sim = 280 s):
%   - loiter_mode_t3 = 0 : LOS continuo com unwrap + Rate Limiter (+/-6 deg/s) [Solucao Item 9]
%   - loiter_mode_t3 = 1 : Orbita Circular Controlada por Campo Vetorial (R_loiter = 120 m)
% Compara geometria da orbita, manutencao de altitude H(t), velocidade VT(t) e rolamento phi(t),
% e exporta a figura em 300 dpi para HIL/26_2_Trabalho_3/figuras_t3_item1/.

close all;
pasta_t3 = fileparts(mfilename('fullpath'));
dir_figs = fullfile(pasta_t3, 'figuras_t3_item1');
if ~exist(dir_figs, 'dir'), mkdir(dir_figs); end

mdl_path = fullfile(pasta_t3, 'item1_HIl_with_guidance_embedded.slx');
if ~exist('missao_t3', 'var'), missao_t3 = 1; end
T_sim_t3 = 280;

% --- Rodada A: loiter_mode_t3 = 0 (LOS + Unwrap + Rate Limiter +/-6 deg/s) ---
seletor_controle_mnl_t3 = 1;
loiter_mode_t3 = 0;
preparar_t3_item1;
out = sim(mdl_path, 'StopTime', num2str(T_sim_t3));
plotar_e_salvar_t3_item1;
close all;

% --- Rodada B: loiter_mode_t3 = 1 (Orbita Circular Campo Vetorial R_loiter = 120 m) ---
seletor_controle_mnl_t3 = 1;
loiter_mode_t3 = 1;
preparar_t3_item1;
out = sim(mdl_path, 'StopTime', num2str(T_sim_t3));
plotar_e_salvar_t3_item1;
close all;

% --- Carrega e compara os dois modos ---
D0 = load(fullfile(pasta_t3, sprintf('dados_t3_xplane_m%d_loiter0_PA_matlab.mat', missao_t3)));
D1 = load(fullfile(pasta_t3, sprintf('dados_t3_xplane_m%d_loiter1_PA_matlab.mat', missao_t3)));

fig = figure('Name', 'T3 Item 1.2 - Comparacao de Estrategias de Loiter no Ultimo WP', ...
    'Position', [70 70 1320 680]);

subplot(2,2,[1 3]); hold on; grid on; axis equal;
plot(D0.WPs(:,2), D0.WPs(:,1), 'k--', 'LineWidth', 1.0, 'DisplayName', 'Rota nominal');
plot(D0.xE_n, D0.xN_n, 'b-',  'LineWidth', 1.6, 'DisplayName', 'Modo 0: LOS Unwrap + Rate Limiter (6 deg/s)');
plot(D1.xE_n, D1.xN_n, 'r-',  'LineWidth', 1.8, 'DisplayName', sprintf('Modo 1: Orbita Campo Vetorial (R=%.0f m)', D1.R_loiter_t3));
th_c = linspace(0, 2*pi, 100);
plot(D1.WPs(end,2) + D1.R_loiter_t3*cos(th_c), D1.WPs(end,1) + D1.R_loiter_t3*sin(th_c), ...
    'g--', 'LineWidth', 1.2, 'DisplayName', 'Circulo alvo R_{loiter}');
for k = 1:size(D0.WPs, 1)
    plot(D0.WPs(k,2), D0.WPs(k,1), 'ks', 'MarkerFaceColor', 'y', 'MarkerSize', 6, 'HandleVisibility', 'off');
    text(D0.WPs(k,2) + 15, D0.WPs(k,1) + 15, sprintf('WP%d', k), 'FontSize', 8, 'FontWeight', 'bold');
end
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)');
title(sprintf('Trajetoria 2D e Orbita no Ultimo WP (T = %d s)', T_sim_t3));
legend('Location', 'best');

subplot(2,2,2); hold on; grid on;
plot(D0.t, D0.H_n, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Modo 0 (LOS + RL)');
plot(D1.t, D1.H_n, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Modo 1 (Orbita Circular)');
xlabel('Tempo (s)'); ylabel('Altitude H (m)');
title('Manutencao de Altitude H(t) — Sem Perda de Altitude/Estol');
legend('Location', 'best');

subplot(2,2,4); hold on; grid on;
plot(D0.t, D0.phi_n, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Modo 0 (LOS + RL)');
plot(D1.t, D1.phi_n, 'r-', 'LineWidth', 1.4, 'DisplayName', 'Modo 1 (Orbita Circular)');
xlabel('Tempo (s)'); ylabel('Rolamento \phi (deg)');
title('Angulo de Rolamento \phi(t) Durante Missao e Loiter');
legend('Location', 'best');

exportgraphics(fig, fullfile(dir_figs, sprintf('t3_item1_2_comparacao_loiter_m%d.png', missao_t3)), 'Resolution', 300);

% Estatisticas na fase final de loiter (ultimos 80 s)
idx0 = D0.t >= (T_sim_t3 - 80);
idx1 = D1.t >= (T_sim_t3 - 80);
fprintf('\n================ RESUMO ITEM 1.2 (ULTIMOS 80 s EM ORBITA) ================\n');
fprintf('%-26s | %10s | %10s | %12s | %12s\n', 'Estrategia', 'H_min (m)', 'H_max (m)', 'VT_min (m/s)', 'max|phi|(deg)');
fprintf('--------------------------------------------------------------------------\n');
fprintf('%-26s | %10.2f | %10.2f | %12.2f | %12.2f\n', 'Modo 0: LOS + RL (+/-6/s)', ...
    min(D0.H_n(idx0)), max(D0.H_n(idx0)), min(D0.VT_n(idx0)), max(abs(D0.phi_n(idx0))));
fprintf('%-26s | %10.2f | %10.2f | %12.2f | %12.2f\n', 'Modo 1: Orbita Vetorial', ...
    min(D1.H_n(idx1)), max(D1.H_n(idx1)), min(D1.VT_n(idx1)), max(abs(D1.phi_n(idx1))));
fprintf('Figura salva em: %s\n', fullfile(dir_figs, sprintf('t3_item1_2_comparacao_loiter_m%d.png', missao_t3)));

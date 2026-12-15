%% comparar_t3_xplane_loiter.m - Compara Modo 0 (LOS+RL) vs Modo 1 (Orbita Vetorial) no X-Plane
% Carrega diretamente os arquivos .mat ja salvos por plotar_e_salvar_t3_xplane.m:
%   - dados_t3_xplane_m3_loiter0_PA_HIL.mat
%   - dados_t3_xplane_m3_loiter1_PA_HIL.mat
% (Opcional: defina missao_loiter_xp e sufixo_loiter_xp antes de rodar para outro caso.)

pasta_xp = fileparts(mfilename('fullpath'));
dir_figs = fullfile(pasta_xp, 'figuras_t3_xplane');
if ~exist(dir_figs, 'dir'), mkdir(dir_figs); end

if ~exist('missao_loiter_xp', 'var'), missao_loiter_xp = 3;        end
if ~exist('sufixo_loiter_xp', 'var'), sufixo_loiter_xp = 'PA_HIL'; end

arq0 = fullfile(pasta_xp, sprintf('dados_t3_xplane_m%d_loiter0_%s.mat', missao_loiter_xp, sufixo_loiter_xp));
arq1 = fullfile(pasta_xp, sprintf('dados_t3_xplane_m%d_loiter1_%s.mat', missao_loiter_xp, sufixo_loiter_xp));

if ~exist(arq0, 'file') || ~exist(arq1, 'file')
    error('comparar_t3_xplane_loiter:arquivosAusentes', ...
        'Arquivos nao encontrados:\n  - %s\n  - %s', arq0, arq1);
end

D0 = load(arq0);
D1 = load(arq1);

% --- Figura 1: Trajetoria 2D + Altitude H(t) + Rolamento phi(t) ---
fig1 = figure('Name', sprintf('T3 X-Plane - Comparacao Loiter M%d (%s)', missao_loiter_xp, sufixo_loiter_xp), ...
    'Position', [70 70 1320 680]);

subplot(2,2,[1 3]); hold on; grid on; axis equal;
plot(D0.WPs(:,2), D0.WPs(:,1), 'k--', 'LineWidth', 1.0, 'DisplayName', 'Rota nominal');
plot(D0.xE_xp, D0.xN_xp, 'b-',  'LineWidth', 1.7, 'DisplayName', 'Modo 0: LOS Unwrap + Rate Limiter (6 deg/s)');
plot(D1.xE_xp, D1.xN_xp, 'r-',  'LineWidth', 1.8, 'DisplayName', sprintf('Modo 1: Orbita Campo Vetorial (R=%.0f m)', D1.R_loiter_t3));
th_c = linspace(0, 2*pi, 100);
plot(D1.WPs(end,2) + D1.R_loiter_t3*cos(th_c), D1.WPs(end,1) + D1.R_loiter_t3*sin(th_c), ...
    'g--', 'LineWidth', 1.2, 'DisplayName', 'Circulo alvo R_{loiter}');
for k = 1:size(D0.WPs, 1)
    plot(D0.WPs(k,2), D0.WPs(k,1), 'ks', 'MarkerFaceColor', 'y', 'MarkerSize', 6, 'HandleVisibility', 'off');
    plot(D0.WPs(k,2) + D0.R_accept*cos(th_c), D0.WPs(k,1) + D0.R_accept*sin(th_c), 'r:', 'LineWidth', 0.8, 'HandleVisibility', 'off');
    text(D0.WPs(k,2) + 18, D0.WPs(k,1) + 18, sprintf('WP%d', k), 'FontSize', 8.5, 'FontWeight', 'bold');
end
plot(D0.xE_xp(1), D0.xN_xp(1), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 8, 'DisplayName', 'Inicio');
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)');
title(sprintf('X-Plane (%s) — Trajetoria 2D e Orbita no Ultimo WP (M%d)', strrep(sufixo_loiter_xp,'_',' '), missao_loiter_xp));
legend('Location', 'best');

subplot(2,2,2); hold on; grid on;
plot(D0.t, D0.H_xp, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Modo 0 (LOS + RL)');
plot(D1.t, D1.H_xp, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Modo 1 (Orbita Vetorial)');
xlabel('Tempo (s)'); ylabel('Altitude H (m)');
title('Manutencao de Altitude H(t) no X-Plane');
legend('Location', 'best');

subplot(2,2,4); hold on; grid on;
plot(D0.t, D0.phi_xp, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Modo 0 (LOS + RL)');
plot(D1.t, D1.phi_xp, 'r-', 'LineWidth', 1.4, 'DisplayName', 'Modo 1 (Orbita Vetorial)');
xlabel('Tempo (s)'); ylabel('Rolamento \phi (deg)');
title('Angulo de Rolamento \phi(t) no X-Plane');
legend('Location', 'best');

% --- Figura 2: Trajetoria 3D + Velocidade VT(t) + Distancia ao Ultimo WP ---
dist0 = hypot(D0.WPs(end,1) - D0.xN_xp, D0.WPs(end,2) - D0.xE_xp);
dist1 = hypot(D1.WPs(end,1) - D1.xN_xp, D1.WPs(end,2) - D1.xE_xp);

fig2 = figure('Name', sprintf('T3 X-Plane - Loiter 3D e Velocidade M%d (%s)', missao_loiter_xp, sufixo_loiter_xp), ...
    'Position', [100 100 1320 640]);

subplot(2,2,[1 3]); hold on; grid on;
plot3(D0.WPs(:,2), D0.WPs(:,1), D0.WPs(:,3), 'k--o', 'MarkerFaceColor', 'y', 'LineWidth', 1.0, 'DisplayName', 'Waypoints');
plot3(D0.xE_xp, D0.xN_xp, D0.H_xp, 'b-', 'LineWidth', 1.6, 'DisplayName', 'Modo 0 (LOS + RL)');
plot3(D1.xE_xp, D1.xN_xp, D1.H_xp, 'r-', 'LineWidth', 1.8, 'DisplayName', 'Modo 1 (Orbita Vetorial)');
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)'); zlabel('Altitude H (m)');
title(sprintf('Trajetoria 3D X-Plane — Modo 0 vs. Modo 1 (M%d, %s)', missao_loiter_xp, strrep(sufixo_loiter_xp,'_',' ')));
legend('Location', 'best'); view(40, 28);

subplot(2,2,2); hold on; grid on;
plot(D0.t, D0.VT_xp, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Modo 0 (LOS + RL)');
plot(D1.t, D1.VT_xp, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Modo 1 (Orbita Vetorial)');
xlabel('Tempo (s)'); ylabel('Velocidade V_T (m/s)');
title('Velocidade Aerodinamica V_T(t) no X-Plane');
legend('Location', 'best');

subplot(2,2,4); hold on; grid on;
plot(D0.t, dist0, 'b-', 'LineWidth', 1.4, 'DisplayName', 'Modo 0 (LOS + RL)');
plot(D1.t, dist1, 'r-', 'LineWidth', 1.4, 'DisplayName', 'Modo 1 (Orbita Vetorial)');
yline(D0.R_accept,    'k:',  'R_{accept}');
yline(D1.R_loiter_t3, 'g--', 'R_{loiter}');
xlabel('Tempo (s)'); ylabel('Distancia (m)');
title('Distancia Radial ao Ultimo WP');
legend('Location', 'best');

% Exporta figuras em 300 dpi
f1_out = fullfile(dir_figs, sprintf('t3_xplane_m%d_comp_loiter_%s_2d.png', missao_loiter_xp, sufixo_loiter_xp));
f2_out = fullfile(dir_figs, sprintf('t3_xplane_m%d_comp_loiter_%s_3d.png', missao_loiter_xp, sufixo_loiter_xp));
exportgraphics(fig1, f1_out, 'Resolution', 300);
exportgraphics(fig2, f2_out, 'Resolution', 300);

% Estatisticas na fase final de loiter (ultimos 80 s)
idx0 = D0.t >= (D0.t(end) - 80);
idx1 = D1.t >= (D1.t(end) - 80);
fprintf('\n================ RESUMO X-PLANE LOITER M%d (%s — ULTIMOS 80 s) ================\n', ...
    missao_loiter_xp, sufixo_loiter_xp);
fprintf('%-26s | %9s | %9s | %10s | %10s | %12s\n', ...
    'Estrategia', 'H_min (m)', 'H_max (m)', 'VT_min', 'VT_max', 'max|phi|(deg)');
fprintf('-----------------------------------------------------------------------------------\n');
fprintf('%-26s | %9.2f | %9.2f | %10.2f | %10.2f | %12.2f\n', 'Modo 0: LOS + RL (+/-6/s)', ...
    min(D0.H_xp(idx0)), max(D0.H_xp(idx0)), min(D0.VT_xp(idx0)), max(D0.VT_xp(idx0)), max(abs(D0.phi_xp(idx0))));
fprintf('%-26s | %9.2f | %9.2f | %10.2f | %10.2f | %12.2f\n', 'Modo 1: Orbita Vetorial', ...
    min(D1.H_xp(idx1)), max(D1.H_xp(idx1)), min(D1.VT_xp(idx1)), max(D1.VT_xp(idx1)), max(abs(D1.phi_xp(idx1))));
fprintf('Figuras salvas em:\n  - %s\n  - %s\n', f1_out, f2_out);

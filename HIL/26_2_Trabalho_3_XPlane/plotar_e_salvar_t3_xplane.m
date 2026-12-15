%% plotar_e_salvar_t3_xplane.m - Plota e salva resultados da simulacao no X-Plane (Trabalho 3 Item 2)
% Extrai dados de out.XplaneSimulationData (colunas: 1=VT, 2=theta, 3=q, 4=h, 5=phi, 6=p, 7=psi, 8=r, 9=xN, 10=xE)
% e salva em dados_t3_xplane_m<M>_loiter<L>_<PA_matlab|PA_HIL>.mat

if ~exist('out', 'var')
    error('Variavel "out" nao encontrada. Execute a simulacao GuidancePA_HIL_XPlane.slx antes.');
end
if ~exist('Select_CTRL_T3_XP', 'var')
    Select_CTRL_T3_XP = 1;
end
if ~exist('missao_t3', 'var'),      missao_t3 = 1;      end
if ~exist('loiter_mode_t3', 'var'), loiter_mode_t3 = 1; end
if ~exist('R_accept', 'var'),       R_accept = 80;      end
if ~exist('R_loiter_t3', 'var'),    R_loiter_t3 = 150;  end

if Select_CTRL_T3_XP == 1
    sufixo = 'PA_matlab';
    rotulo = 'PA MATLAB (X-Plane)';
    cor    = 'b';
else
    sufixo = 'PA_HIL';
    rotulo = 'PA HIL ESP32-S3 (X-Plane)';
    cor    = 'm';
end

[t, XP] = extrair_xp_data(out.XplaneSimulationData);
VT_xp  = XP(:, 1);
th_xp  = rad2deg(XP(:, 2));
H_xp   = XP(:, 4);
phi_xp = rad2deg(XP(:, 5));
psi_xp = rad2deg(XP(:, 7));
xN_xp  = XP(:, 9);
xE_xp  = XP(:, 10);

dist_last = hypot(WPs(end,1) - xN_xp, WPs(end,2) - xE_xp);

% --- Figura 1: Trajetoria 2D e 3D (X-Plane) ---
figure('Name', sprintf('T3 XPlane - Trajetoria 2D e 3D (%s)', rotulo), 'Position', [80 80 1280 540]);

subplot(1,2,1); hold on; grid on; axis equal;
plot(WPs(:,2), WPs(:,1), 'k--', 'LineWidth', 1.0, 'DisplayName', 'Rota nominal');
plot(xE_xp, xN_xp, cor, 'LineWidth', 1.8, 'DisplayName', rotulo);
plot(xE_xp(1), xN_xp(1), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 8, 'DisplayName', 'Inicio');
plot(xE_xp(end), xN_xp(end), 'kx', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Fim');
th_c = linspace(0, 2*pi, 100);
for k = 1:size(WPs, 1)
    plot(WPs(k,2), WPs(k,1), 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 7, 'HandleVisibility', 'off');
    plot(WPs(k,2) + R_accept*cos(th_c), WPs(k,1) + R_accept*sin(th_c), 'r:', 'LineWidth', 0.9, 'HandleVisibility', 'off');
    text(WPs(k,2) + 18, WPs(k,1) + 18, sprintf('WP%d (%.0fm)', k, WPs(k,3)), 'FontSize', 8, 'FontWeight', 'bold', 'Color', [0.7 0 0]);
end
if loiter_mode_t3 == 1
    plot(WPs(end,2) + R_loiter_t3*cos(th_c), WPs(end,1) + R_loiter_t3*sin(th_c), ...
        'g--', 'LineWidth', 1.3, 'DisplayName', sprintf('Orbita R=%.0f m', R_loiter_t3));
end
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)');
title(sprintf('Trajetoria 2D X-Plane - %s (M%d, Loiter=%d)', rotulo, missao_t3, loiter_mode_t3));
legend('Location', 'best');

subplot(1,2,2); hold on; grid on;
plot3(WPs(:,2), WPs(:,1), WPs(:,3), 'r--o', 'MarkerFaceColor', 'r', 'LineWidth', 1.0, 'DisplayName', 'Waypoints');
plot3(xE_xp, xN_xp, H_xp, cor, 'LineWidth', 1.8, 'DisplayName', rotulo);
plot3(xE_xp(1), xN_xp(1), H_xp(1), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 8, 'DisplayName', 'Inicio');
plot3(xE_xp(end), xN_xp(end), H_xp(end), 'kx', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Fim');
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)'); zlabel('Altitude H (m)');
title(sprintf('Trajetoria 3D X-Plane - %s', rotulo));
legend('Location', 'best'); view(40, 28);

% --- Figura 2: Variaveis de Voo (X-Plane) ---
figure('Name', sprintf('T3 XPlane - Variaveis de Voo (%s)', rotulo), 'Position', [110 110 1150 680]);
subplot(3,2,1); plot(t, H_xp, cor, 'LineWidth', 1.5); grid on;
title('Altitude H (m)'); xlabel('Tempo (s)'); ylabel('H (m)');
subplot(3,2,2); plot(t, VT_xp, cor, 'LineWidth', 1.5); grid on;
title('Velocidade V_T (m/s)'); xlabel('Tempo (s)'); ylabel('V_T (m/s)');
subplot(3,2,3); plot(t, th_xp, cor, 'LineWidth', 1.5); grid on;
title('Arfagem \theta (deg)'); xlabel('Tempo (s)'); ylabel('\theta (deg)');
subplot(3,2,4); plot(t, phi_xp, cor, 'LineWidth', 1.5); grid on;
title('Rolamento \phi (deg)'); xlabel('Tempo (s)'); ylabel('\phi (deg)');
subplot(3,2,5); plot(t, psi_xp, cor, 'LineWidth', 1.5); grid on;
title('Guinada \psi (deg)'); xlabel('Tempo (s)'); ylabel('\psi (deg)');
subplot(3,2,6); plot(t, dist_last, cor, 'LineWidth', 1.5); hold on;
yline(R_accept, 'r--', 'R_{accept}');
if loiter_mode_t3 == 1, yline(R_loiter_t3, 'g--', 'R_{loiter}'); end
grid on; title('Distancia ao Ultimo WP (m)'); xlabel('Tempo (s)'); ylabel('d (m)');

fprintf('\n--- RESUMO X-PLANE (%s | M%d | Loiter=%d) ---\n', upper(sufixo), missao_t3, loiter_mode_t3);
fprintf('  Altitude H : min = %6.2f m | max = %6.2f m | final = %6.2f m\n', min(H_xp), max(H_xp), H_xp(end));
fprintf('  Vel. VT    : min = %6.2f m/s | max = %6.2f m/s | final = %6.2f m/s\n', min(VT_xp), max(VT_xp), VT_xp(end));
fprintf('  Rolamento  : min = %6.2f deg | max = %6.2f deg | max|phi| = %6.2f deg\n', min(phi_xp), max(phi_xp), max(abs(phi_xp)));

pasta_xp = fileparts(mfilename('fullpath'));
arq_mat  = fullfile(pasta_xp, sprintf('dados_t3_xplane_m%d_loiter%d_%s.mat', missao_t3, loiter_mode_t3, sufixo));
save(arq_mat, 't', 'H_xp', 'VT_xp', 'th_xp', 'phi_xp', 'psi_xp', 'xN_xp', 'xE_xp', ...
    'WPs', 'R_accept', 'R_loiter_t3', 'missao_t3', 'loiter_mode_t3', 'Select_CTRL_T3_XP');
fprintf('Dados X-Plane salvos em: %s\n', arq_mat);

function [t, M] = extrair_xp_data(sig)
    if isa(sig, 'timeseries')
        t = double(sig.Time(:));
        M = double(squeeze(sig.Data));
    elseif isstruct(sig) && isfield(sig, 'signals')
        t = double(sig.time(:));
        M = double(squeeze(sig.signals.values));
    else
        M = double(squeeze(sig));
        t = (0:size(M,1)-1)';
    end
    if size(M, 1) ~= numel(t) && size(M, 2) == numel(t)
        M = M.';
    end
end

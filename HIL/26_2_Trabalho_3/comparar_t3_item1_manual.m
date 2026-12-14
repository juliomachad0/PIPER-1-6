%% comparar_t3_item1_manual.m - Compara PA Completo MATLAB vs PA Completo HIL (ESP32-S3)
% Carrega os arquivos .mat salvos por plotar_e_salvar_t3_item1 para a mesma missao_t3 e loiter_mode_t3.
% Se um ou ambos nao existirem, exibe erro e encerra sem executar simulacoes.

if ~exist('missao_t3', 'var'),      missao_t3 = 1;      end
if ~exist('loiter_mode_t3', 'var'), loiter_mode_t3 = 1; end

pasta_t3 = fileparts(mfilename('fullpath'));
arq_mat  = fullfile(pasta_t3, sprintf('dados_t3_item1_m%d_loiter%d_PA_matlab.mat', missao_t3, loiter_mode_t3));
arq_hil  = fullfile(pasta_t3, sprintf('dados_t3_item1_m%d_loiter%d_PA_HIL.mat',    missao_t3, loiter_mode_t3));

if ~exist(arq_mat, 'file') || ~exist(arq_hil, 'file')
    msg = sprintf(['Arquivos necessarios nao encontrados para Missao %d (loiter=%d):\n' ...
        '  - %s : %s\n  - %s : %s\n' ...
        'Execute preparar_t3_item1 + simulacao + plotar_e_salvar_t3_item1 para ambos os modos (1 e 2).'], ...
        missao_t3, loiter_mode_t3, ...
        arq_mat, tern_t3(exist(arq_mat,'file'), 'OK', 'FALTANDO'), ...
        arq_hil, tern_t3(exist(arq_hil,'file'), 'OK', 'FALTANDO'));
    error('comparar_t3_item1_manual:arquivosAusentes', '%s', msg);
end

M = load(arq_mat);
H = load(arq_hil);

t_c   = M.t(:);
H_h   = interp1(H.t(:), H.H_n(:),   t_c, 'linear', 'extrap');
VT_h  = interp1(H.t(:), H.VT_n(:),  t_c, 'linear', 'extrap');
th_h  = interp1(H.t(:), H.th_n(:),  t_c, 'linear', 'extrap');
phi_h = interp1(H.t(:), H.phi_n(:), t_c, 'linear', 'extrap');
psi_h = interp1(H.t(:), H.psi_n(:), t_c, 'linear', 'extrap');
xN_h  = interp1(H.t(:), H.xN_n(:),  t_c, 'linear', 'extrap');
xE_h  = interp1(H.t(:), H.xE_n(:),  t_c, 'linear', 'extrap');

err_2d = hypot(xN_h - M.xN_n(:), xE_h - M.xE_n(:));

% --- Figura 1: Comparacao Trajetorias 2D e 3D ---
figure('Name', sprintf('T3 Item 1 - Comparacao Trajetoria 2D/3D (M%d, Loiter=%d)', missao_t3, loiter_mode_t3), ...
    'Position', [80 80 1280 540]);

subplot(1,2,1); hold on; grid on; axis equal;
plot(M.WPs(:,2), M.WPs(:,1), 'k--', 'LineWidth', 1.0, 'DisplayName', 'Rota nominal');
plot(M.xE_n, M.xN_n, 'b-',  'LineWidth', 2.0, 'DisplayName', 'PA MATLAB (continuo)');
plot(xE_h,   xN_h,   'm--', 'LineWidth', 1.6, 'DisplayName', 'PA HIL ESP32-S3 (50 Hz)');
th_c = linspace(0, 2*pi, 100);
for k = 1:size(M.WPs, 1)
    plot(M.WPs(k,2), M.WPs(k,1), 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 6, 'HandleVisibility', 'off');
    plot(M.WPs(k,2) + M.R_accept*cos(th_c), M.WPs(k,1) + M.R_accept*sin(th_c), 'r:', 'LineWidth', 0.8, 'HandleVisibility', 'off');
    text(M.WPs(k,2) + 15, M.WPs(k,1) + 15, sprintf('WP%d', k), 'FontSize', 8, 'FontWeight', 'bold', 'Color', [0.7 0 0]);
end
if loiter_mode_t3 == 1
    plot(M.WPs(end,2) + M.R_loiter_t3*cos(th_c), M.WPs(end,1) + M.R_loiter_t3*sin(th_c), ...
        'g--', 'LineWidth', 1.2, 'DisplayName', sprintf('Orbita R=%.0f m', M.R_loiter_t3));
end
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)');
title(sprintf('Trajetoria 2D: PA MATLAB vs PA HIL (M%d, Loiter=%d)', missao_t3, loiter_mode_t3));
legend('Location', 'best');

subplot(1,2,2); hold on; grid on;
plot3(M.WPs(:,2), M.WPs(:,1), M.WPs(:,3), 'r--o', 'MarkerFaceColor', 'r', 'LineWidth', 1.0, 'DisplayName', 'Waypoints');
plot3(M.xE_n, M.xN_n, M.H_n, 'b-',  'LineWidth', 1.9, 'DisplayName', 'PA MATLAB');
plot3(xE_h,   xN_h,   H_h,   'm--', 'LineWidth', 1.5, 'DisplayName', 'PA HIL ESP32-S3');
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)'); zlabel('Altitude H (m)');
title('Trajetoria 3D Comparativa');
legend('Location', 'best'); view(40, 28);

% --- Figura 2: Comparacao das Variaveis de Voo ---
figure('Name', sprintf('T3 Item 1 - Comparacao Variaveis (M%d, Loiter=%d)', missao_t3, loiter_mode_t3), ...
    'Position', [110 110 1150 680]);
subplot(3,2,1); plot(t_c, M.H_n, 'b-', t_c, H_h, 'm--', 'LineWidth', 1.5); grid on;
title('Altitude H (m)'); xlabel('Tempo (s)'); ylabel('H (m)'); legend('PA MATLAB', 'PA HIL', 'Location', 'best');
subplot(3,2,2); plot(t_c, M.VT_n, 'b-', t_c, VT_h, 'm--', 'LineWidth', 1.5); grid on;
title('Velocidade V_T (m/s)'); xlabel('Tempo (s)'); ylabel('V_T (m/s)'); legend('PA MATLAB', 'PA HIL', 'Location', 'best');
subplot(3,2,3); plot(t_c, M.th_n, 'b-', t_c, th_h, 'm--', 'LineWidth', 1.5); grid on;
title('Arfagem \theta (deg)'); xlabel('Tempo (s)'); ylabel('\theta (deg)'); legend('PA MATLAB', 'PA HIL', 'Location', 'best');
subplot(3,2,4); plot(t_c, M.phi_n, 'b-', t_c, phi_h, 'm--', 'LineWidth', 1.5); grid on;
title('Rolamento \phi (deg)'); xlabel('Tempo (s)'); ylabel('\phi (deg)'); legend('PA MATLAB', 'PA HIL', 'Location', 'best');
subplot(3,2,5); plot(t_c, M.psi_n, 'b-', t_c, psi_h, 'm--', 'LineWidth', 1.5); grid on;
title('Guinada \psi (deg)'); xlabel('Tempo (s)'); ylabel('\psi (deg)'); legend('PA MATLAB', 'PA HIL', 'Location', 'best');
subplot(3,2,6); plot(t_c, err_2d, 'k-', 'LineWidth', 1.5); grid on;
title('Diferenca de Posicao 2D |HIL - MATLAB| (m)'); xlabel('Tempo (s)'); ylabel('Erro 2D (m)');

fprintf('\n================ COMPARACAO PA MATLAB vs PA HIL (M%d | Loiter=%d) ================\n', missao_t3, loiter_mode_t3);
fprintf('%-16s | %12s | %12s\n', 'Variavel', 'Max|HIL-MAT|', 'RMS|HIL-MAT|');
fprintf('------------------------------------------------\n');
fprintf('%-16s | %12.4f | %12.4f\n', 'H (m)',          max(abs(H_h   - M.H_n(:))),   rms(H_h   - M.H_n(:)));
fprintf('%-16s | %12.4f | %12.4f\n', 'VT (m/s)',       max(abs(VT_h  - M.VT_n(:))),  rms(VT_h  - M.VT_n(:)));
fprintf('%-16s | %12.4f | %12.4f\n', 'theta (deg)',    max(abs(th_h  - M.th_n(:))),  rms(th_h  - M.th_n(:)));
fprintf('%-16s | %12.4f | %12.4f\n', 'phi (deg)',      max(abs(phi_h - M.phi_n(:))), rms(phi_h - M.phi_n(:)));
fprintf('%-16s | %12.4f | %12.4f\n', 'psi (deg)',      max(abs(psi_h - M.psi_n(:))), rms(psi_h - M.psi_n(:)));
fprintf('%-16s | %12.4f | %12.4f\n', 'Posicao 2D (m)', max(err_2d),                  rms(err_2d));

function s = tern_t3(cond, a, b)
    if cond, s = a; else, s = b; end
end

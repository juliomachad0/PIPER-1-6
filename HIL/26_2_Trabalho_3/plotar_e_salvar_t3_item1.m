%% plotar_e_salvar_t3_item1.m - Plota e salva resultados do Trabalho 3 Item 1
% Fluxo: 1) preparar_t3_item1 -> 2) rodar item1_HIl_with_guidance_embedded.slx -> 3) plotar_e_salvar_t3_item1

if ~exist('out', 'var')
    error('Variavel "out" nao encontrada. Execute preparar_t3_item1 e rode item1_HIl_with_guidance_embedded.slx antes.');
end
if ~exist('seletor_controle_mnl_t3', 'var')
    error('Variavel "seletor_controle_mnl_t3" nao encontrada. Execute preparar_t3_item1 antes.');
end

if seletor_controle_mnl_t3 == 1
    sufixo = 'PA_matlab';
    rotulo = 'PA Completo MATLAB';
    cor    = 'b';
elseif seletor_controle_mnl_t3 == 2
    sufixo = 'PA_HIL';
    rotulo = 'PA Completo HIL (ESP32-S3)';
    cor    = 'm';
else
    error('seletor_controle_mnl_t3 invalido (%g). Use 1 ou 2.', seletor_controle_mnl_t3);
end

if isa(out.H_nl, 'timeseries')
    t = double(out.H_nl.Time(:));
else
    t = double(out.tout(:));
end

H_n   = extrair_sig_t3(out.H_nl);
VT_n  = extrair_sig_t3(out.VT_nl);
th_n  = rad2deg(extrair_sig_t3(out.theta_nl));
phi_n = rad2deg(extrair_sig_t3(out.phi_nl));
psi_n = rad2deg(extrair_sig_t3(out.psi_nl));

if isprop(out, 'xN_item_7') || isfield(out, 'xN_item_7')
    xN_n = extrair_sig_t3(out.xN_item_7);
    xE_n = extrair_sig_t3(out.xE_item_7);
else
    xN_n = extrair_sig_t3(out.xN);
    xE_n = extrair_sig_t3(out.xE);
end

dist_last = hypot(WPs(end,1) - xN_n, WPs(end,2) - xE_n);

% --- Figura 1: Trajetoria 2D e 3D ---
figure('Name', sprintf('T3 Item 1 - Trajetoria 2D e 3D (%s)', rotulo), 'Position', [80 80 1280 540]);

subplot(1,2,1); hold on; grid on; axis equal;
plot(WPs(:,2), WPs(:,1), 'k--', 'LineWidth', 1.0, 'DisplayName', 'Rota nominal');
plot(xE_n, xN_n, cor, 'LineWidth', 1.8, 'DisplayName', rotulo);
plot(xE_n(1), xN_n(1), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 8, 'DisplayName', 'Inicio (WP1)');
plot(xE_n(end), xN_n(end), 'kx', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Fim');

th_c = linspace(0, 2*pi, 100);
for k = 1:size(WPs, 1)
    plot(WPs(k,2), WPs(k,1), 'rs', 'MarkerFaceColor', 'r', 'MarkerSize', 7, 'HandleVisibility', 'off');
    plot(WPs(k,2) + R_accept*cos(th_c), WPs(k,1) + R_accept*sin(th_c), 'r:', 'LineWidth', 0.9, 'HandleVisibility', 'off');
    text(WPs(k,2) + 18, WPs(k,1) + 18, sprintf('WP%d (%.0fm)', k, WPs(k,3)), 'FontSize', 8, 'FontWeight', 'bold', 'Color', [0.7 0 0]);
end
if exist('loiter_mode_t3', 'var') && loiter_mode_t3 == 1
    plot(WPs(end,2) + R_loiter_t3*cos(th_c), WPs(end,1) + R_loiter_t3*sin(th_c), ...
        'g--', 'LineWidth', 1.3, 'DisplayName', sprintf('Orbita alvo (R=%.0f m)', R_loiter_t3));
end
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)');
title(sprintf('Trajetoria 2D - %s (M%d, Loiter=%d)', rotulo, missao_t3, loiter_mode_t3));
legend('Location', 'best');

subplot(1,2,2); hold on; grid on;
plot3(WPs(:,2), WPs(:,1), WPs(:,3), 'r--o', 'MarkerFaceColor', 'r', 'LineWidth', 1.0, 'DisplayName', 'Waypoints');
plot3(xE_n, xN_n, H_n, cor, 'LineWidth', 1.8, 'DisplayName', rotulo);
plot3(xE_n(1), xN_n(1), H_n(1), 'go', 'MarkerFaceColor', 'g', 'MarkerSize', 8, 'DisplayName', 'Inicio');
plot3(xE_n(end), xN_n(end), H_n(end), 'kx', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Fim');
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)'); zlabel('Altitude H (m)');
title(sprintf('Trajetoria 3D - %s', rotulo));
legend('Location', 'best'); view(40, 28);

% --- Figura 2: Variaveis de Voo ---
figure('Name', sprintf('T3 Item 1 - Variaveis de Voo (%s)', rotulo), 'Position', [110 110 1150 680]);
subplot(3,2,1); plot(t, H_n, cor, 'LineWidth', 1.5); grid on;
title('Altitude H (m)'); xlabel('Tempo (s)'); ylabel('H (m)');
subplot(3,2,2); plot(t, VT_n, cor, 'LineWidth', 1.5); grid on;
title('Velocidade Aerodinamica V_T (m/s)'); xlabel('Tempo (s)'); ylabel('V_T (m/s)');
subplot(3,2,3); plot(t, th_n, cor, 'LineWidth', 1.5); grid on;
title('Arfagem \theta (deg)'); xlabel('Tempo (s)'); ylabel('\theta (deg)');
subplot(3,2,4); plot(t, phi_n, cor, 'LineWidth', 1.5); grid on;
title('Rolamento \phi (deg)'); xlabel('Tempo (s)'); ylabel('\phi (deg)');
subplot(3,2,5); plot(t, psi_n, cor, 'LineWidth', 1.5); grid on;
title('Guinada \psi (deg)'); xlabel('Tempo (s)'); ylabel('\psi (deg)');
subplot(3,2,6); plot(t, dist_last, cor, 'LineWidth', 1.5); hold on;
yline(R_accept, 'r--', 'R_{accept}');
if loiter_mode_t3 == 1, yline(R_loiter_t3, 'g--', 'R_{loiter}'); end
grid on; title('Distancia ao Ultimo WP (m)'); xlabel('Tempo (s)'); ylabel('d (m)');

% --- Resumo numerico e salvamento ---
fprintf('\n--- RESUMO TRABALHO 3 ITEM 1 (%s | M%d | Loiter=%d) ---\n', upper(sufixo), missao_t3, loiter_mode_t3);
fprintf('  Altitude H : min = %6.2f m | max = %6.2f m | final = %6.2f m\n', min(H_n), max(H_n), H_n(end));
fprintf('  Vel. VT    : min = %6.2f m/s | max = %6.2f m/s | final = %6.2f m/s\n', min(VT_n), max(VT_n), VT_n(end));
fprintf('  Rolamento  : min = %6.2f deg | max = %6.2f deg | max|phi| = %6.2f deg\n', min(phi_n), max(phi_n), max(abs(phi_n)));
fprintf('  Arfagem    : min = %6.2f deg | max = %6.2f deg\n', min(th_n), max(th_n));

pasta_t3 = fileparts(mfilename('fullpath'));
arq_mat  = fullfile(pasta_t3, sprintf('dados_t3_item1_m%d_loiter%d_%s.mat', missao_t3, loiter_mode_t3, sufixo));
save(arq_mat, 't', 'H_n', 'VT_n', 'th_n', 'phi_n', 'psi_n', 'xN_n', 'xE_n', ...
    'WPs', 'R_accept', 'R_loiter_t3', 'missao_t3', 'loiter_mode_t3', 'seletor_controle_mnl_t3');
fprintf('Dados salvos em: %s\n', arq_mat);

function v = extrair_sig_t3(sig)
    if isa(sig, 'timeseries')
        v = squeeze(sig.Data);
    elseif isstruct(sig) && isfield(sig, 'signals')
        v = squeeze(sig.signals.values);
    else
        v = squeeze(sig);
    end
    v = double(v(:));
end

%% plotar_item9.m - Plota trajetoria 2D/3D, variaveis de voo e atuadores do Piloto Automatico (Item 9)
% Fluxo: 1) preparar_item9 -> 2) rodar NL_guidance_trabalho2_Item9.slx -> 3) plotar_item9

if ~exist('out', 'var')
    error('Variavel "out" nao encontrada no workspace. Execute preparar_item9 e rode NL_guidance_trabalho2_Item9.slx antes.');
end

% Extrai tempo e sinais de out.Y (21 saidas da sfunction_piper) e out.U (4 entradas)
[t, Y] = extrair_matriz9(out.Y, out);
[tU, U] = extrair_matriz9(out.U, out);

VT    = Y(:, 1);
phi   = rad2deg(Y(:, 7));
theta = rad2deg(Y(:, 8));
psi   = rad2deg(Y(:, 9));
xN    = Y(:, 10);
xE    = Y(:, 11);
H     = Y(:, 12);

thr   = U(:, 1);
elev  = rad2deg(U(:, 2));
ail   = rad2deg(U(:, 3));
rud   = rad2deg(U(:, 4));

%% FIGURA 1: TRAJETORIA 2D (VISTA DE CIMA) E TRAJETORIA 3D COM WAYPOINTS
figure('Name', 'Item 9 - Trajetoria 2D e 3D da Missao (Piper 1/6)', 'Position', [60 100 1250 520]);

subplot(1, 2, 1);
plot(xE, xN, 'b-', 'LineWidth', 1.8); hold on;
plot(WPs(:, 2), WPs(:, 1), 'r--o', 'LineWidth', 1.2, 'MarkerFaceColor', 'r', 'MarkerSize', 6);
th_c = linspace(0, 2*pi, 80);
for k = 2:size(WPs, 1)
    plot(WPs(k,2) + R_accept*cos(th_c), WPs(k,1) + R_accept*sin(th_c), 'k:', 'LineWidth', 1.0);
    text(WPs(k,2) + 15, WPs(k,1) + 15, sprintf('WP%d (%.0fm)', k, WPs(k,3)), 'FontSize', 9, 'FontWeight', 'bold');
end
plot(xE(1), xN(1), 'ko', 'MarkerFaceColor', 'g', 'MarkerSize', 8);
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)');
title('Trajetoria Horizontal 2D com Waypoints e Raio de Aceitacao');
legend('Trajetoria Piper 1/6', 'Rota Waypoints', sprintf('Raio R_{accept}=%.0f m', R_accept), 'Location', 'best');
axis equal; grid on;

subplot(1, 2, 2);
plot3(xE, xN, H, 'b-', 'LineWidth', 1.8); hold on;
plot3(WPs(:, 2), WPs(:, 1), WPs(:, 3), 'r--o', 'LineWidth', 1.2, 'MarkerFaceColor', 'r', 'MarkerSize', 6);
plot3(xE(1), xN(1), H(1), 'ko', 'MarkerFaceColor', 'g', 'MarkerSize', 8);
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)'); zlabel('Altitude H (m)');
title('Trajetoria 3D da Missao (Piper 1/6)');
legend('Trajetoria 3D', 'Waypoints', 'Inicio', 'Location', 'best');
grid on; view(35, 25);
%axis equal;

%% FIGURA 2: VARIAVEIS DE VOO (H, VT, THETA, PHI, PSI)
figure('Name', 'Item 9 - Variaveis de Voo do Piloto Automatico', 'Position', [100 80 1150 680]);

subplot(3,2,1); plot(t, H, 'b-', 'LineWidth', 1.5);
title('Altitude H (m)'); xlabel('Tempo (s)'); ylabel('H (m)'); grid on;

subplot(3,2,2); plot(t, VT, 'b-', 'LineWidth', 1.5);
title('Velocidade Aerodinamica V_T (m/s)'); xlabel('Tempo (s)'); ylabel('V_T (m/s)'); grid on;

subplot(3,2,3); plot(t, theta, 'b-', 'LineWidth', 1.5);
title('Arfagem \theta (deg)'); xlabel('Tempo (s)'); ylabel('\theta (deg)'); grid on;

subplot(3,2,4); plot(t, phi, 'b-', 'LineWidth', 1.5);
title('Rolamento \phi (deg)'); xlabel('Tempo (s)'); ylabel('\phi (deg)'); grid on;

subplot(3,2,5); plot(t, psi, 'b-', 'LineWidth', 1.5);
title('Guinada \psi (deg)'); xlabel('Tempo (s)'); ylabel('\psi (deg)'); grid on;

%% FIGURA 3: ESFORCO DE CONTROLE (ATUADORES)
figure('Name', 'Item 9 - Comandos dos Atuadores', 'Position', [140 100 1100 600]);

subplot(2,2,1); plot(tU, thr, 'k-', 'LineWidth', 1.4); ylim([-0.05 1.05]);
title('Manete \delta_T [0, 1]'); xlabel('Tempo (s)'); ylabel('\delta_T'); grid on;

subplot(2,2,2); plot(tU, elev, 'k-', 'LineWidth', 1.4);
title('Profundor \delta_e (deg)'); xlabel('Tempo (s)'); ylabel('\delta_e (deg)'); grid on;

subplot(2,2,3); plot(tU, ail, 'k-', 'LineWidth', 1.4);
title('Aileron \delta_a (deg)'); xlabel('Tempo (s)'); ylabel('\delta_a (deg)'); grid on;

subplot(2,2,4); plot(tU, rud, 'k-', 'LineWidth', 1.4);
title('Leme \delta_r (deg)'); xlabel('Tempo (s)'); ylabel('\delta_r (deg)'); grid on;

%% TABELA RESUMO DA MISSAO NO TERMINAL
fprintf('\n================ RESUMO ITEM 9: MISSAO DE WAYPOINTS (PIPER 1/6) ================\n');
fprintf('%-6s | %10s | %10s | %8s | %8s | %10s | %8s | %s\n', ...
    'WP', 'N_alvo(m)', 'E_alvo(m)', 'H_alvo', 'VT_alvo', 'Dist_min', 't_ating', 'Status');
fprintf('----------------------------------------------------------------------------------\n');
t_prev_hit = 0;
for k = 2:size(WPs, 1)
    d = sqrt((xN - WPs(k,1)).^2 + (xE - WPs(k,2)).^2);
    mask = (t >= t_prev_hit + 5);
    d_masked = d;
    d_masked(~mask) = Inf;
    [dmin, idx_min] = min(d_masked);
    idx_hit = find(d_masked <= R_accept, 1);
    if ~isempty(idx_hit)
        t_hit = t(idx_hit);
        t_prev_hit = t_hit;
        st = 'ATINGIDO';
    else
        t_hit = NaN;
        st = 'NAO ATINGIDO';
    end
    fprintf('WP%-4d | %10.1f | %10.1f | %8.1f | %8.1f | %10.2f | %8.1f | %s (H=%.1fm, VT=%.1fm/s)\n', ...
        k, WPs(k,1), WPs(k,2), WPs(k,3), WPs(k,4), dmin, t_hit, st, H(idx_min), VT(idx_min));
end

fprintf('\n--- LIMITES OBSERVADOS NA MISSAO ---\n');
fprintf('H: [%.2f, %.2f] m | VT: [%.2f, %.2f] m/s | phi: [%.2f, %.2f] deg | theta: [%.2f, %.2f] deg\n', ...
    min(H), max(H), min(VT), max(VT), min(phi), max(phi), min(theta), max(theta));
fprintf('Atuadores -> thr: [%.3f, %.3f] | elev: [%.2f, %.2f] deg | ail: [%.2f, %.2f] deg | rud: [%.2f, %.2f] deg\n', ...
    min(thr), max(thr), min(elev), max(elev), min(ail), max(ail), min(rud), max(rud));

pasta_item9 = fileparts(mfilename('fullpath'));
save(fullfile(pasta_item9, 'dados_item9_pa.mat'), ...
    't', 'tU', 'Y', 'U', 'VT', 'phi', 'theta', 'psi', 'xN', 'xE', 'H', 'thr', 'elev', 'ail', 'rud', 'WPs', 'R_accept');
disp('Dados salvos em controle/item_9/dados_item9_pa.mat!');

function [t, M] = extrair_matriz9(sig, out_s)
    if isa(sig, 'timeseries')
        t = double(sig.Time(:));
        M = double(squeeze(sig.Data));
    elseif isstruct(sig) && isfield(sig, 'signals')
        t = double(sig.time(:));
        M = double(squeeze(sig.signals.values));
    else
        t = double(out_s.tout(:));
        M = double(squeeze(sig));
    end
    if size(M, 1) ~= numel(t) && size(M, 2) == numel(t)
        M = M.';
    end
end

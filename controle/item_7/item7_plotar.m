%% item7_plotar.m - Plota os resultados do Simulink para qualquer um dos 3 modos do Item 7
% Fluxo: 1) item7preparar_* -> 2) rodar o Simulink correspondente -> 3) item7_plotar

if ~exist('out', 'var')
    error('Variavel "out" nao encontrada. Execute um dos item7preparar_* e rode o Simulink antes.');
end
if ~exist('modo_item7', 'var')
    modo_item7 = 'completo';
end

if isa(out.H_nl, 'timeseries')
    t = double(out.H_nl.Time(:));
else
    t = double(out.tout(:));
end

H_n   = extrair_sig(out.H_nl);    H_l   = extrair_sig(out.H_lin);
VT_n  = extrair_sig(out.VT_nl);   VT_l  = extrair_sig(out.VT_lin);
th_n  = rad2deg(extrair_sig(out.theta_nl)); th_l = rad2deg(extrair_sig(out.theta_lin));
phi_n = rad2deg(extrair_sig(out.phi_nl));
psi_n = rad2deg(extrair_sig(out.psi_nl));
xN_n  = extrair_sig(out.xN_item_7);
xE_n  = extrair_sig(out.xE_item_7);

if strcmp(modo_item7, 'bittar_long')
    figure('Name', 'Item 7 - Acoplamento Bittar (Altitude <-> Velocidade)', 'Position', [100 100 1100 660]);
    subplot(2,2,1); plot(t, H_n, 'b-', t, H_l, 'r--', 'LineWidth', 1.6);
    xlabel('Tempo (s)'); ylabel('H (m)'); title('Altitude H (Degrau +10 m)');
    legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

    subplot(2,2,2); plot(t, VT_n, 'b-', t, VT_l, 'r--', 'LineWidth', 1.6);
    xlabel('Tempo (s)'); ylabel('V_T (m/s)'); title('Acoplamento em V_T (V_{T,ref} = 15 m/s)');
    legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

    subplot(2,2,3); plot(t, th_n, 'b-', t, th_l, 'r--', 'LineWidth', 1.6);
    xlabel('Tempo (s)'); ylabel('\theta (deg)'); title('Arfagem \theta durante a subida');
    legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

    subplot(2,2,4); plot(t, VT_n - VT0, 'b-', t, VT_l - VT0, 'r--', 'LineWidth', 1.5);
    xlabel('Tempo (s)'); ylabel('\Delta V_T (m/s)'); title('Perturbacao de Velocidade (V_T - V_{T0})');
    legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

    fprintf('\n--- RESUMO ITEM 7 (ACOPLAMENTO BITTAR H <-> VT) ---\n');
    fprintf('H  : %.2f -> %.2f m (Lin: %.2f m) | Max|NL-Lin| = %.3f m\n', H_n(1), H_n(end), H_l(end), max(abs(H_n - H_l)));
    fprintf('VT : %.2f m/s | Min NL = %.2f m/s (queda %.2f m/s) | Final NL = %.2f m/s\n', VT_n(1), min(VT_n), VT0 - min(VT_n), VT_n(end));
else
    if strcmp(modo_item7, 'onlylatero')
        titulo_modo = 'NL Somente Latero-Direcional (Sem Longitudinal)';
        cor = 'r';
    else
        titulo_modo = 'NL Malha Completa (Com Longitudinal)';
        cor = 'b';
    end

    figure('Name', ['Item 7 - ' titulo_modo], 'Position', [80 120 1200 500]);
    subplot(1,2,1);
    plot(xE_n, xN_n, cor, 'LineWidth', 1.8); hold on;
    plot(xE_n(1), xN_n(1), 'ko', 'MarkerFaceColor', 'g', 'MarkerSize', 7);
    xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)');
    title(['Trajetoria Horizontal (x_E \times x_N) - ' titulo_modo]);
    legend(titulo_modo, 'Inicio (t=0)', 'Location', 'best'); axis equal; grid on;

    subplot(1,2,2);
    plot(t, H_n, cor, 'LineWidth', 1.8); hold on;
    plot(t, H_l, 'k:', 'LineWidth', 1.6);
    xlabel('Tempo (s)'); ylabel('Altitude H (m)');
    title(['Altitude H(t) - ' titulo_modo]);
    legend(titulo_modo, 'Linear Longitudinal (H_{lin})', 'Location', 'best'); grid on;

    fprintf('\n--- RESUMO ITEM 7 (%s) ---\n', upper(modo_item7));
    fprintf('H   : inicial=%.2f m | min=%.2f m | final=%.2f m | Max|H-H_lin|=%.3f m\n', H_n(1), min(H_n), H_n(end), max(abs(H_n - H_l)));
    fprintf('VT  : min=%.2f m/s | max=%.2f m/s | final=%.2f m/s\n', min(VT_n), max(VT_n), VT_n(end));
    fprintf('phi : max|phi|=%.2f deg | psi final=%.1f deg\n', max(abs(phi_n)), psi_n(end));
end

function v = extrair_sig(sig)
    if isa(sig, 'timeseries')
        v = squeeze(sig.Data);
    elseif isstruct(sig) && isfield(sig, 'signals')
        v = squeeze(sig.signals.values);
    else
        v = squeeze(sig);
    end
    v = double(v(:));
end

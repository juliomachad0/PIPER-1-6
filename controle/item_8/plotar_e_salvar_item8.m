%% plotar_e_salvar_item8.m - Plota e salva os dados da simulacao do Item 8 (_controle_matlab ou _controle_HIL)
% Fluxo: 1) preparar_item8 -> 2) rodar item8_malha_HIL.slx -> 3) plotar_e_salvar_item8

if ~exist('out', 'var')
    error('Variavel "out" nao encontrada no workspace. Execute preparar_item8 e rode item8_malha_HIL.slx antes.');
end
if ~exist('seletor_controle_mnl_item8', 'var')
    error('Variavel "seletor_controle_mnl_item8" nao encontrada. Execute preparar_item8 antes.');
end

if seletor_controle_mnl_item8 == 1
    sufixo = 'controle_matlab';
    rotulo = 'Controle MATLAB (MNL)';
    cor    = 'b';
elseif seletor_controle_mnl_item8 == 2
    sufixo = 'controle_HIL';
    rotulo = 'Controle HIL Arduino (MNL)';
    cor    = 'm';
else
    error('Valor invalido para seletor_controle_mnl_item8 (%g). Use 1 ou 2.', seletor_controle_mnl_item8);
end

if isa(out.H_nl, 'timeseries')
    t = double(out.H_nl.Time(:));
else
    t = double(out.tout(:));
end

H_l   = extrair_sig8(out.H_lin);              H_n   = extrair_sig8(out.H_nl);
VT_l  = extrair_sig8(out.VT_lin);             VT_n  = extrair_sig8(out.VT_nl);
th_l  = rad2deg(extrair_sig8(out.theta_lin)); th_n  = rad2deg(extrair_sig8(out.theta_nl));
phi_l = rad2deg(extrair_sig8(out.phi_lin));   phi_n = rad2deg(extrair_sig8(out.phi_nl));
psi_l = rad2deg(extrair_sig8(out.psi_lin));   psi_n = rad2deg(extrair_sig8(out.psi_nl));
xN_n  = extrair_sig8(out.xN_item_7);
xE_n  = extrair_sig8(out.xE_item_7);

figure('Name', ['Item 8 - ' rotulo ' vs Linear'], 'Position', [100 100 1100 680]);
subplot(3,2,1); plot(t, H_n, cor, t, H_l, 'r--', 'LineWidth', 1.5);
title('Altitude H (m)'); xlabel('Tempo (s)'); ylabel('H (m)'); legend(rotulo, 'Linear', 'Location', 'best'); grid on;
subplot(3,2,2); plot(t, VT_n, cor, t, VT_l, 'r--', 'LineWidth', 1.5);
title('Velocidade V_T (m/s)'); xlabel('Tempo (s)'); ylabel('V_T (m/s)'); legend(rotulo, 'Linear', 'Location', 'best'); grid on;
subplot(3,2,3); plot(t, th_n, cor, t, th_l, 'r--', 'LineWidth', 1.5);
title('Arfagem \theta (deg)'); xlabel('Tempo (s)'); ylabel('\theta (deg)'); legend(rotulo, 'Linear', 'Location', 'best'); grid on;
subplot(3,2,4); plot(t, phi_n, cor, t, phi_l, 'r--', 'LineWidth', 1.5);
title('Rolamento \phi (deg)'); xlabel('Tempo (s)'); ylabel('\phi (deg)'); legend(rotulo, 'Linear', 'Location', 'best'); grid on;
subplot(3,2,5); plot(t, psi_n, cor, t, psi_l, 'r--', 'LineWidth', 1.5);
title('Guinada \psi (deg)'); xlabel('Tempo (s)'); ylabel('\psi (deg)'); legend(rotulo, 'Linear', 'Location', 'best'); grid on;

figure('Name', ['Item 8 - Trajetoria 2D e Altitude (' rotulo ')'], 'Position', [120 120 1200 500]);
subplot(1,2,1);
plot(xE_n, xN_n, cor, 'LineWidth', 1.8); hold on;
plot(xE_n(1), xN_n(1), 'ko', 'MarkerFaceColor', 'g', 'MarkerSize', 7);
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)');
title(['Trajetoria Horizontal (x_E \times x_N) - ' rotulo]);
legend(rotulo, 'Inicio (t=0)', 'Location', 'best'); axis equal; grid on;

subplot(1,2,2);
plot(t, H_n, cor, 'LineWidth', 1.8); hold on;
plot(t, H_l, 'r--', 'LineWidth', 1.6);
xlabel('Tempo (s)'); ylabel('Altitude H (m)');
title(['Altitude H(t) - ' rotulo]);
legend(rotulo, 'Linear (H_{lin})', 'Location', 'best'); grid on;

fprintf('\n--- RESUMO ITEM 8 (%s) ---\n', upper(sufixo));
fprintf('%-14s | %10s | %10s | %12s | %12s\n', 'Variavel', 'Final MNL', 'Final Lin', 'Max|MNL-Lin|', 'RMS|MNL-Lin|');
fprintf('------------------------------------------------------------------------\n');
fprintf('%-14s | %10.2f | %10.2f | %12.3f | %12.3f\n', 'H (m)',       H_n(end),   H_l(end),   max(abs(H_n-H_l)),     rms(H_n-H_l));
fprintf('%-14s | %10.2f | %10.2f | %12.3f | %12.3f\n', 'VT (m/s)',    VT_n(end),  VT_l(end),  max(abs(VT_n-VT_l)),   rms(VT_n-VT_l));
fprintf('%-14s | %10.2f | %10.2f | %12.3f | %12.3f\n', 'theta (deg)', th_n(end),  th_l(end),  max(abs(th_n-th_l)),   rms(th_n-th_l));
fprintf('%-14s | %10.2f | %10.2f | %12.3f | %12.3f\n', 'phi (deg)',   phi_n(end), phi_l(end), max(abs(phi_n-phi_l)), rms(phi_n-phi_l));
fprintf('%-14s | %10.2f | %10.2f | %12.3f | %12.3f\n', 'psi (deg)',   psi_n(end), psi_l(end), max(abs(psi_n-psi_l)), rms(psi_n-psi_l));

pasta_item8 = fileparts(mfilename('fullpath'));
arq_mat = fullfile(pasta_item8, ['dados_item8_' sufixo '.mat']);
save(arq_mat, 't', 'H_n', 'H_l', 'VT_n', 'VT_l', 'th_n', 'th_l', 'phi_n', 'phi_l', 'psi_n', 'psi_l', 'xN_n', 'xE_n', 'seletor_controle_mnl_item8');
fprintf('Dados salvos em: %s\n', arq_mat);

function v = extrair_sig8(sig)
    if isa(sig, 'timeseries')
        v = squeeze(sig.Data);
    elseif isstruct(sig) && isfield(sig, 'signals')
        v = squeeze(sig.signals.values);
    else
        v = squeeze(sig);
    end
    v = double(v(:));
end

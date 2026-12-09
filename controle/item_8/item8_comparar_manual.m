%% item8_comparar_manual.m - Compara Linear vs Controle MATLAB (MNL) vs Controle HIL (MNL)
% Le os arquivos dados_item8_controle_matlab.mat e dados_item8_controle_HIL.mat na pasta controle/item_8.
% Se algum dos arquivos nao existir, apenas exibe erro e encerra sem executar simulacoes.

pasta_item8 = fileparts(mfilename('fullpath'));
arq_mat = fullfile(pasta_item8, 'dados_item8_controle_matlab.mat');
arq_hil = fullfile(pasta_item8, 'dados_item8_controle_HIL.mat');

falta_mat = ~isfile(arq_mat);
falta_hil = ~isfile(arq_hil);

if falta_mat || falta_hil
    msg = 'Erro: arquivos necessarios nao encontrados em controle/item_8/:';
    if falta_mat, msg = [msg sprintf('\n  - Faltando: %s (rode com seletor_controle_mnl_item8 = 1)', arq_mat)]; end
    if falta_hil, msg = [msg sprintf('\n  - Faltando: %s (rode com seletor_controle_mnl_item8 = 2)', arq_hil)]; end
    error('item8_comparar_manual:arquivosAusentes', '%s', msg);
end

D_mat = load(arq_mat);
D_hil = load(arq_hil);

% Interpola HIL na grade de tempo do MATLAB apenas para calculo de erros ponto-a-ponto
t   = D_mat.t;
H_h   = interp1(D_hil.t, D_hil.H_n,   t, 'linear', 'extrap');
VT_h  = interp1(D_hil.t, D_hil.VT_n,  t, 'linear', 'extrap');
th_h  = interp1(D_hil.t, D_hil.th_n,  t, 'linear', 'extrap');
phi_h = interp1(D_hil.t, D_hil.phi_n, t, 'linear', 'extrap');
psi_h = interp1(D_hil.t, D_hil.psi_n, t, 'linear', 'extrap');

%% FIGURA 1: RESPOSTAS SOBREPOSTAS (LINEAR vs MATLAB+MNL vs HIL+MNL)
fig_comp = figure('Name', 'Item 8 - Comparacao Linear vs MATLAB (MNL) vs HIL (MNL)', 'Position', [80 80 1150 700]);

subplot(3,2,1);
plot(t, D_mat.H_l, 'k--', t, D_mat.H_n, 'b-', D_hil.t, D_hil.H_n, 'r-.', 'LineWidth', 1.5);
title('Altitude H (m)'); xlabel('Tempo (s)'); ylabel('H (m)');
legend('Linear', 'MATLAB (MNL)', 'HIL Arduino (MNL)', 'Location', 'best'); grid on;

subplot(3,2,2);
plot(t, D_mat.VT_l, 'k--', t, D_mat.VT_n, 'b-', D_hil.t, D_hil.VT_n, 'r-.', 'LineWidth', 1.5);
title('Velocidade V_T (m/s)'); xlabel('Tempo (s)'); ylabel('V_T (m/s)');
legend('Linear', 'MATLAB (MNL)', 'HIL Arduino (MNL)', 'Location', 'best'); grid on;

subplot(3,2,3);
plot(t, D_mat.th_l, 'k--', t, D_mat.th_n, 'b-', D_hil.t, D_hil.th_n, 'r-.', 'LineWidth', 1.5);
title('Arfagem \theta (deg)'); xlabel('Tempo (s)'); ylabel('\theta (deg)');
legend('Linear', 'MATLAB (MNL)', 'HIL Arduino (MNL)', 'Location', 'best'); grid on;

subplot(3,2,4);
plot(t, D_mat.phi_l, 'k--', t, D_mat.phi_n, 'b-', D_hil.t, D_hil.phi_n, 'r-.', 'LineWidth', 1.5);
title('Rolamento \phi (deg)'); xlabel('Tempo (s)'); ylabel('\phi (deg)');
legend('Linear', 'MATLAB (MNL)', 'HIL Arduino (MNL)', 'Location', 'best'); grid on;

subplot(3,2,5);
plot(t, D_mat.psi_l, 'k--', t, D_mat.psi_n, 'b-', D_hil.t, D_hil.psi_n, 'r-.', 'LineWidth', 1.5);
title('Guinada \psi (deg)'); xlabel('Tempo (s)'); ylabel('\psi (deg)');
legend('Linear', 'MATLAB (MNL)', 'HIL Arduino (MNL)', 'Location', 'best'); grid on;

%% FIGURA 2: ERROS (DEGRADACAO PROGRESSIVA LINEAR -> MATLAB+MNL -> HIL+MNL)
fig_err = figure('Name', 'Item 8 - Erros Comparativos (MATLAB vs HIL)', 'Position', [130 100 1150 700]);

subplot(3,2,1);
plot(t, D_mat.H_n - D_mat.H_l, 'b-', t, H_h - D_mat.H_l, 'r--', t, H_h - D_mat.H_n, 'k:', 'LineWidth', 1.4);
title('Erro Altitude (m)'); xlabel('Tempo (s)'); ylabel('\Delta H (m)');
legend('MATLAB - Lin', 'HIL - Lin', 'HIL - MATLAB', 'Location', 'best'); grid on;

subplot(3,2,2);
plot(t, D_mat.VT_n - D_mat.VT_l, 'b-', t, VT_h - D_mat.VT_l, 'r--', t, VT_h - D_mat.VT_n, 'k:', 'LineWidth', 1.4);
title('Erro Velocidade (m/s)'); xlabel('Tempo (s)'); ylabel('\Delta V_T (m/s)');
legend('MATLAB - Lin', 'HIL - Lin', 'HIL - MATLAB', 'Location', 'best'); grid on;

subplot(3,2,3);
plot(t, D_mat.th_n - D_mat.th_l, 'b-', t, th_h - D_mat.th_l, 'r--', t, th_h - D_mat.th_n, 'k:', 'LineWidth', 1.4);
title('Erro Arfagem (deg)'); xlabel('Tempo (s)'); ylabel('\Delta \theta (deg)');
legend('MATLAB - Lin', 'HIL - Lin', 'HIL - MATLAB', 'Location', 'best'); grid on;

subplot(3,2,4);
plot(t, D_mat.phi_n - D_mat.phi_l, 'b-', t, phi_h - D_mat.phi_l, 'r--', t, phi_h - D_mat.phi_n, 'k:', 'LineWidth', 1.4);
title('Erro Rolamento (deg)'); xlabel('Tempo (s)'); ylabel('\Delta \phi (deg)');
legend('MATLAB - Lin', 'HIL - Lin', 'HIL - MATLAB', 'Location', 'best'); grid on;

subplot(3,2,5);
plot(t, D_mat.psi_n - D_mat.psi_l, 'b-', t, psi_h - D_mat.psi_l, 'r--', t, psi_h - D_mat.psi_n, 'k:', 'LineWidth', 1.4);
title('Erro Guinada (deg)'); xlabel('Tempo (s)'); ylabel('\Delta \psi (deg)');
legend('MATLAB - Lin', 'HIL - Lin', 'HIL - MATLAB', 'Location', 'best'); grid on;

%% TABELA RESUMO QUANTITATIVA (DEGRADACAO LINEAR -> MATLAB+MNL -> HIL+MNL)
fprintf('\n================ RESUMO COMPARATIVO ITEM 8 (LINEAR vs MATLAB+MNL vs HIL+MNL) ================\n');
fprintf('%-13s | %12s | %12s | %12s | %12s | %12s\n', ...
    'Variavel', 'Max|MAT-Lin|', 'Max|HIL-Lin|', 'Max|HIL-MAT|', 'RMS|MAT-Lin|', 'RMS|HIL-Lin|');
fprintf('---------------------------------------------------------------------------------------------\n');
imprimir_linha_item8('H (m)',       D_mat.H_l,   D_mat.H_n,   H_h);
imprimir_linha_item8('VT (m/s)',    D_mat.VT_l,  D_mat.VT_n,  VT_h);
imprimir_linha_item8('theta (deg)', D_mat.th_l,  D_mat.th_n,  th_h);
imprimir_linha_item8('phi (deg)',   D_mat.phi_l, D_mat.phi_n, phi_h);
imprimir_linha_item8('psi (deg)',   D_mat.psi_l, D_mat.psi_n, psi_h);

function imprimir_linha_item8(nome, y_lin, y_mat, y_hil)
    fprintf('%-13s | %12.3f | %12.3f | %12.3f | %12.3f | %12.3f\n', ...
        nome, max(abs(y_mat-y_lin)), max(abs(y_hil-y_lin)), max(abs(y_hil-y_mat)), ...
        rms(y_mat-y_lin), rms(y_hil-y_lin));
end

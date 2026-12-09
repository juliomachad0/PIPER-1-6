%% item7_rodar_e_comparar.m - Executa todas as simulacoes do Item 7 e gera graficos/tabelas completos
% 1) Curva circular: item7_malha_onlylatero.slx (sem longitudinal) vs item7_malha_completa.slx (com longitudinal)
% 2) Outro acoplamento Bittar: subida isolada (H -> VT) usando item7_malha_completa.slx
% Todas as posicoes (xN, xE) sao lidas diretamente de out.xN_item_7 e out.xE_item_7 do Simulink.

%% 1. CURVA CIRCULAR - MODO A: SOMENTE LATERO-DIRECIONAL (SEM LONGITUDINAL)
item7preparar_lat;
out_lat = sim('item7_malha_onlylatero.slx', 'StopTime', num2str(T_sim_item7));

%% 2. CURVA CIRCULAR - MODO B: MALHA COMPLETA (COM LONGITUDINAL)
item7preparar_completo;
out_comp = sim('item7_malha_completa.slx', 'StopTime', num2str(T_sim_item7));

%% 3. EXTRACAO DIRETA DOS DADOS DO WORKSPACE (out.*)
t_lat   = extrair_tempo(out_lat);
t_comp  = extrair_tempo(out_comp);

H_sem   = extrair_dados(out_lat.H_nl);
VT_sem  = extrair_dados(out_lat.VT_nl);
phi_sem = rad2deg(extrair_dados(out_lat.phi_nl));
psi_sem = rad2deg(extrair_dados(out_lat.psi_nl));
xN_sem  = extrair_dados(out_lat.xN_item_7);
xE_sem  = extrair_dados(out_lat.xE_item_7);

H_com   = extrair_dados(out_comp.H_nl);
H_lin   = extrair_dados(out_comp.H_lin);
VT_com  = extrair_dados(out_comp.VT_nl);
phi_com = rad2deg(extrair_dados(out_comp.phi_nl));
psi_com = rad2deg(extrair_dados(out_comp.psi_nl));
xN_com  = extrair_dados(out_comp.xN_item_7);
xE_com  = extrair_dados(out_comp.xE_item_7);

%% 4. FIGURA 1: TRAJETORIA NO PLANO (DE CIMA) + ALTITUDE vs TEMPO (COM LINEAR)
figure('Name', 'Item 7 - Trajetoria Horizontal e Perda de Altitude', 'Position', [80 120 1200 500]);

subplot(1, 2, 1);
plot(xE_sem, xN_sem, 'r--', 'LineWidth', 1.6); hold on;
plot(xE_com, xN_com, 'b-',  'LineWidth', 1.8);
plot(xE_com(1), xN_com(1), 'ko', 'MarkerFaceColor', 'g', 'MarkerSize', 7);
xlabel('Leste x_E (m)'); ylabel('Norte x_N (m)');
title('Trajetoria no Plano Horizontal (Vista de Cima)');
legend('NL Sem Longitudinal', 'NL Com Longitudinal', 'Inicio (t=0)', 'Location', 'best');
axis equal; grid on;

subplot(1, 2, 2);
plot(t_lat,  H_sem, 'r--', 'LineWidth', 1.6); hold on;
plot(t_comp, H_com, 'b-',  'LineWidth', 1.8);
plot(t_comp, H_lin, 'k:',  'LineWidth', 1.6);
xlabel('Tempo (s)'); ylabel('Altitude H (m)');
title('Altitude H(t): Acoplamento na Curva');
legend('NL Sem Longitudinal', 'NL Com Longitudinal', 'Linear Longitudinal (H_{lin})', 'Location', 'best');
grid on;

%% 5. FIGURA 2: VELOCIDADE, ROLAMENTO, GUINADA E ERRO DE ALTITUDE
figure('Name', 'Item 7 - Variaveis e Erros de Acoplamento na Curva', 'Position', [120 100 1150 680]);

subplot(2, 2, 1);
plot(t_lat, VT_sem, 'r--', t_comp, VT_com, 'b-', 'LineWidth', 1.5);
xlabel('Tempo (s)'); ylabel('V_T (m/s)'); title('Velocidade Aerodinamica V_T');
legend('NL Sem Longitudinal', 'NL Com Longitudinal', 'Location', 'best'); grid on;

subplot(2, 2, 2);
plot(t_lat, phi_sem, 'r--', t_comp, phi_com, 'b-', 'LineWidth', 1.5);
xlabel('Tempo (s)'); ylabel('\phi (deg)'); title('Angulo de Rolamento \phi');
legend('NL Sem Longitudinal', 'NL Com Longitudinal', 'Location', 'best'); grid on;

subplot(2, 2, 3);
plot(t_lat, psi_sem, 'r--', t_comp, psi_com, 'b-', 'LineWidth', 1.5);
xlabel('Tempo (s)'); ylabel('\psi (deg)'); title('Angulo de Guinada \psi');
legend('NL Sem Longitudinal', 'NL Com Longitudinal', 'Location', 'best'); grid on;

subplot(2, 2, 4);
plot(t_lat, H_sem - H0, 'r--', t_comp, H_com - H_lin, 'b-', 'LineWidth', 1.5);
xlabel('Tempo (s)'); ylabel('\Delta H (m)'); title('Erro de Altitude (H_{NL} - H_{ref/lin})');
legend('Sem Long: H_{NL} - H_0', 'Com Long: H_{NL} - H_{lin}', 'Location', 'best'); grid on;

%% 6. TABELA RESUMO DA CURVA CIRCULAR
fprintf('\n================ RESUMO ITEM 7: ACOPLAMENTO NA CURVA (psi_rate = %.1f deg/s) ================\n', psi_rate_deg);
fprintf('%-26s | %14s | %14s | %14s\n', 'Metrica', 'NL Sem Long', 'NL Com Long', 'Linear (H_lin)');
fprintf('--------------------------------------------------------------------------------------------\n');
fprintf('%-26s | %14.2f | %14.2f | %14.2f\n', 'H inicial (m)',          H_sem(1),   H_com(1),   H_lin(1));
fprintf('%-26s | %14.2f | %14.2f | %14.2f\n', 'H minimo (m)',           min(H_sem), min(H_com), min(H_lin));
fprintf('%-26s | %14.2f | %14.2f | %14.2f\n', 'H final (m)',            H_sem(end), H_com(end), H_lin(end));
fprintf('%-26s | %14.3f | %14.3f | %14.3f\n', 'Max |H - H0| (m)',       max(abs(H_sem-H0)), max(abs(H_com-H0)), max(abs(H_lin-H0)));
fprintf('%-26s | %14.3f | %14.3f | %14s\n',   'Max |VT - VT0| (m/s)',   max(abs(VT_sem-VT0)), max(abs(VT_com-VT0)), '-');
fprintf('%-26s | %14.2f | %14.2f | %14s\n',   'Max |phi| (deg)',        max(abs(phi_sem)), max(abs(phi_com)), '-');
fprintf('%-26s | %14.1f | %14.1f | %14s\n',   'psi final (deg)',        psi_sem(end), psi_com(end), '-');

%% 7. ESTUDO COMPLEMENTAR BITTAR: ACOPLAMENTO SUBIDA (H) <-> VELOCIDADE (VT)
item7preparar_bittar_long;
out_bit = sim('item7_malha_completa.slx', 'StopTime', num2str(T_sim_item7));

t_bit    = extrair_tempo(out_bit);
H_bit_n  = extrair_dados(out_bit.H_nl);   H_bit_l  = extrair_dados(out_bit.H_lin);
VT_bit_n = extrair_dados(out_bit.VT_nl);  VT_bit_l = extrair_dados(out_bit.VT_lin);
th_bit_n = rad2deg(extrair_dados(out_bit.theta_nl));
th_bit_l = rad2deg(extrair_dados(out_bit.theta_lin));

figure('Name', 'Item 7 - Acoplamento Bittar (Altitude <-> Velocidade)', 'Position', [140 80 1100 660]);
subplot(2,2,1); plot(t_bit, H_bit_n, 'b-', t_bit, H_bit_l, 'r--', 'LineWidth', 1.6);
xlabel('Tempo (s)'); ylabel('H (m)'); title('Altitude H (Degrau +10 m)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,2); plot(t_bit, VT_bit_n, 'b-', t_bit, VT_bit_l, 'r--', 'LineWidth', 1.6);
xlabel('Tempo (s)'); ylabel('V_T (m/s)'); title('Acoplamento em V_T (V_{T,ref} = 15 m/s)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,3); plot(t_bit, th_bit_n, 'b-', t_bit, th_bit_l, 'r--', 'LineWidth', 1.6);
xlabel('Tempo (s)'); ylabel('\theta (deg)'); title('Arfagem \theta durante a subida');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,4); plot(t_bit, VT_bit_n - VT0, 'b-', t_bit, VT_bit_l - VT0, 'r--', 'LineWidth', 1.5);
xlabel('Tempo (s)'); ylabel('\Delta V_T (m/s)'); title('Perturbacao de Velocidade (V_T - V_{T0})');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

fprintf('\n================ RESUMO ITEM 7: ACOPLAMENTO BITTAR (H -> VT) ================\n');
fprintf('Altitude H : Inicial = %.2f m | Final NL = %.2f m | Final Lin = %.2f m | Max|NL-Lin| = %.3f m\n', ...
    H_bit_n(1), H_bit_n(end), H_bit_l(end), max(abs(H_bit_n - H_bit_l)));
fprintf('Veloc.  VT : Inicial = %.2f m/s | Min NL = %.2f m/s (queda %.2f m/s) | Final NL = %.2f m/s\n', ...
    VT_bit_n(1), min(VT_bit_n), VT0 - min(VT_bit_n), VT_bit_n(end));

save(fullfile(fileparts(mfilename('fullpath')), 'dados_item7_completo.mat'), ...
    't_lat', 't_comp', 'H_sem', 'H_com', 'H_lin', 'VT_sem', 'VT_com', 'phi_sem', 'phi_com', ...
    'psi_sem', 'psi_com', 'xN_sem', 'xE_sem', 'xN_com', 'xE_com', ...
    't_bit', 'H_bit_n', 'H_bit_l', 'VT_bit_n', 'VT_bit_l', 'th_bit_n', 'th_bit_l');
disp('Todos os resultados do Item 7 salvos em controle/item_7/dados_item7_completo.mat!');

function t = extrair_tempo(out_s)
    if isa(out_s.H_nl, 'timeseries')
        t = out_s.H_nl.Time;
    else
        t = out_s.tout;
    end
    t = double(t(:));
end

function v = extrair_dados(sig)
    if isa(sig, 'timeseries')
        v = squeeze(sig.Data);
    elseif isstruct(sig) && isfield(sig, 'signals')
        v = squeeze(sig.signals.values);
    else
        v = squeeze(sig);
    end
    v = double(v(:));
end

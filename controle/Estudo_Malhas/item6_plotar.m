%% item6_plotar.m - Graficos comparativos, erro e salvamento para o Item 7
t = out.tout;

% Extrair sinais do objeto 'out' (padrao Simulink moderno)
H_l   = out.H_lin;     H_n   = out.H_nl;
VT_l  = out.VT_lin;    VT_n  = out.VT_nl;
th_l  = rad2deg(out.theta_lin); th_n = rad2deg(out.theta_nl);
phi_l = rad2deg(out.phi_lin);   phi_n = rad2deg(out.phi_nl);
psi_l = rad2deg(out.psi_lin);   psi_n = rad2deg(out.psi_nl);

% Figura 1: Respostas Sobrepostas (Linear vs Nao Linear)
figure('Name', 'Item 6 - Comparacao Malha Fechada', 'Position', [100 100 1100 700]);

subplot(3,2,1); plot(t, H_n, 'b', t, H_l, 'r--', 'LineWidth', 1.5);
title('Altitude H (m)'); xlabel('Tempo (s)'); ylabel('H (m)'); legend('Não Linear', 'Linear'); grid on;

subplot(3,2,2); plot(t, VT_n, 'b', t, VT_l, 'r--', 'LineWidth', 1.5);
title('Velocidade V_T (m/s)'); xlabel('Tempo (s)'); ylabel('V_T (m/s)'); grid on;

subplot(3,2,3); plot(t, th_n, 'b', t, th_l, 'r--', 'LineWidth', 1.5);
title('Arfagem \theta (deg)'); xlabel('Tempo (s)'); ylabel('\theta (deg)'); grid on;

subplot(3,2,4); plot(t, phi_n, 'b', t, phi_l, 'r--', 'LineWidth', 1.5);
title('Rolamento \phi (deg)'); xlabel('Tempo (s)'); ylabel('\phi (deg)'); grid on;

subplot(3,2,5); plot(t, psi_n, 'b', t, psi_l, 'r--', 'LineWidth', 1.5);
title('Guinada \psi (deg)'); xlabel('Tempo (s)'); ylabel('\psi (deg)'); grid on;

% Figura 2: Grafico de Erro (Nao Linear - Linear)
figure('Name', 'Item 6 - Erro entre Modelos', 'Position', [150 150 1100 700]);

subplot(3,2,1); plot(t, H_n - H_l, 'k', 'LineWidth', 1.3);
title('Erro de Altitude (m)'); xlabel('Tempo (s)'); ylabel('\Delta H (m)'); grid on;

subplot(3,2,2); plot(t, VT_n - VT_l, 'k', 'LineWidth', 1.3);
title('Erro de Velocidade (m/s)'); xlabel('Tempo (s)'); ylabel('\Delta V_T (m/s)'); grid on;

subplot(3,2,3); plot(t, th_n - th_l, 'k', 'LineWidth', 1.3);
title('Erro de Arfagem (deg)'); xlabel('Tempo (s)'); ylabel('\Delta \theta (deg)'); grid on;

subplot(3,2,4); plot(t, phi_n - phi_l, 'k', 'LineWidth', 1.3);
title('Erro de Rolamento (deg)'); xlabel('Tempo (s)'); ylabel('\Delta \phi (deg)'); grid on;

subplot(3,2,5); plot(t, psi_n - psi_l, 'k', 'LineWidth', 1.3);
title('Erro de Guinada (deg)'); xlabel('Tempo (s)'); ylabel('\Delta \psi (deg)'); grid on;

% Salvar dados para redesenhar no Item 7 (sem acoplamento / feedforward)
save('dados_item6.mat', 't', 'H_n', 'H_l', 'VT_n', 'VT_l', 'th_n', 'th_l', 'phi_n', 'phi_l', 'psi_n', 'psi_l');
disp('Graficos gerados e dados salvos em dados_item6.mat!');
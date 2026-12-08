%% item4_plotar.m - Simula e plota degraus nos comandos (Linear vs Nao Linear - Piper 1/6)
%% 0. PARAMETROS DE SIMULACAO
T_sim_long     = 60;      % Tempo de simulacao longitudinal [s]
t_degrau_long  = 1.0;     % Instante do degrau longitudinal [s]
T_sim_lat      = 5;       % Tempo de simulacao latero-direcional [s] (antes da divergencia espiral)
t_degrau_lat   = 0.5;     % Instante do degrau latero-direcional [s]
max_step       = 0.005;   % Passo maximo do solver ode45 [s]
n_pontos       = 600;     % Numero de pontos por grafico
salvar_figuras = false;   % true para exportar PNGs (300 dpi)

opts = odeset('MaxStep', max_step, 'RelTol', 1e-6, 'AbsTol', 1e-8);

%% 1. SIMULA DEGRAUS SEPARADOS (1=Manete, 2=Profundor, 3=Aileron, 4=Leme)
[ts1, yLs1, yNs1] = simular_degrau_item4(1, T_sim_long, t_degrau_long, n_pontos, opts);
[ts2, yLs2, yNs2] = simular_degrau_item4(2, T_sim_long, t_degrau_long, n_pontos, opts);
[ts3, yLs3, yNs3] = simular_degrau_item4(3, T_sim_lat,  t_degrau_lat,  n_pontos, opts);
[ts4, yLs4, yNs4] = simular_degrau_item4(4, T_sim_lat,  t_degrau_lat,  n_pontos, opts);

%% 2. FIGURA 1: DEGRAUS LONGITUDINAIS (Manete e Profundor)
f1 = figure('Name', 'Item 4 (Piper 1/6) - Degraus Longitudinais', 'Position', [100 100 1050 680], 'Color', 'w');

subplot(2,2,1); plot(ts1, yNs1(:,1), 'b', ts1, yLs1(:,1), 'r--', 'LineWidth', 1.5);
title('Degrau Manete (+5%): Velocidade V_T'); xlabel('Tempo (s)'); ylabel('V_T (m/s)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,2); plot(ts1, yNs1(:,12), 'b', ts1, yLs1(:,5), 'r--', 'LineWidth', 1.5);
title('Degrau Manete (+5%): Altitude H'); xlabel('Tempo (s)'); ylabel('H (m)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,3); plot(ts2, rad2deg(yNs2(:,8)), 'b', ts2, rad2deg(yLs2(:,4)), 'r--', 'LineWidth', 1.5);
title('Degrau Profundor (+2 deg): Arfagem \theta'); xlabel('Tempo (s)'); ylabel('\theta (deg)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,4); plot(ts2, yNs2(:,1), 'b', ts2, yLs2(:,1), 'r--', 'LineWidth', 1.5);
title('Degrau Profundor (+2 deg): Velocidade V_T'); xlabel('Tempo (s)'); ylabel('V_T (m/s)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

%% 3. FIGURA 2: DEGRAUS LATERO-DIRECIONAIS (Aileron e Leme)
f2 = figure('Name', 'Item 4 (Piper 1/6) - Degraus Latero-Direcionais', 'Position', [150 120 1050 680], 'Color', 'w');

subplot(2,2,1); plot(ts3, rad2deg(yNs3(:,4)), 'b', ts3, rad2deg(yLs3(:,2)), 'r--', 'LineWidth', 1.5);
title('Degrau Aileron (+2 deg): Taxa de Rolamento p'); xlabel('Tempo (s)'); ylabel('p (deg/s)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,2); plot(ts3, rad2deg(yNs3(:,7)), 'b', ts3, rad2deg(yLs3(:,4)), 'r--', 'LineWidth', 1.5);
title('Degrau Aileron (+2 deg): Rolamento \phi'); xlabel('Tempo (s)'); ylabel('\phi (deg)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,3); plot(ts4, rad2deg(yNs4(:,6)), 'b', ts4, rad2deg(yLs4(:,3)), 'r--', 'LineWidth', 1.5);
title('Degrau Leme (+2 deg): Taxa de Guinada r'); xlabel('Tempo (s)'); ylabel('r (deg/s)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,4); plot(ts4, rad2deg(yNs4(:,9)), 'b', ts4, rad2deg(yLs4(:,5)), 'r--', 'LineWidth', 1.5);
title('Degrau Leme (+2 deg): Guinada \psi'); xlabel('Tempo (s)'); ylabel('\psi (deg)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

if salvar_figuras
    exportgraphics(f1, 'item4_1_6_degraus_long.png', 'Resolution', 300);
    exportgraphics(f2, 'item4_1_6_degraus_lat.png', 'Resolution', 300);
end

disp('Figuras do Item 4 (Piper 1/6) geradas com sucesso!');

%% FUNCOES LOCAIS
function [tvec, y_lin, y_nl] = simular_degrau_item4(sup_idx, T_sim, t_degrau, n_pontos, opts)
    assignin('base', 'superficie_item4', sup_idx);
    evalin('base', 'item4_preparar;');

    A_long  = evalin('base', 'A_long');  B_long = evalin('base', 'B_long'); C_long = evalin('base', 'C_long');
    A_lat   = evalin('base', 'A_lat');   B_lat  = evalin('base', 'B_lat');  C_lat  = evalin('base', 'C_lat');
    du_long = evalin('base', 'du_long'); du_lat = evalin('base', 'du_lat'); du_nl  = evalin('base', 'du_nl');
    Ye_long = evalin('base', 'Ye_long'); Ye_lat = evalin('base', 'Ye_lat');
    X0_nl   = evalin('base', 'X0_nl');   Ue     = evalin('base', 'Ue');
    par_gen = evalin('base', 'par_gen'); par_aero = evalin('base', 'par_aero'); par_prop = evalin('base', 'par_prop');

    tvec = linspace(0, T_sim, n_pontos)';
    u_deg = double(tvec >= t_degrau);

    if sup_idx <= 2
        sys   = ss(A_long, B_long, C_long, zeros(5, 2));
        y_lin = lsim(sys, u_deg * du_long.', tvec) + Ye_long.';
    else
        sys   = ss(A_lat, B_lat, C_lat, zeros(5, 2));
        y_lin = lsim(sys, u_deg * du_lat.', tvec) + Ye_lat.';
    end

    [~, X_nl] = ode45(@(t, X) dyn_rigidbody(t, X, Ue + double(t >= t_degrau) * du_nl, par_gen, par_aero, par_prop), ...
                      tvec, X0_nl, opts);
    y_nl = calcular_saidas_nl(X_nl);
end

function Y = calcular_saidas_nl(X)
    N = size(X, 1);
    Y = zeros(N, 12);
    for k = 1:N
        u = X(k,1); v = X(k,2); w = X(k,3);
        V = sqrt(u^2 + v^2 + w^2);
        Y(k,:) = [V, atan(w/u), asin(max(min(v/max(V,1e-6),1),-1)), X(k,4:11), -X(k,12)];
    end
end

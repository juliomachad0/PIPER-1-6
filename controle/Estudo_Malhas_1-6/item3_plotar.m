%% item3_plotar.m - Simula e plota os 5 modos naturais (Linear vs Nao Linear - Piper 1/6)
%% 0. PARAMETROS DE SIMULACAO
max_step       = 0.005;   % Passo maximo do solver ode45 [s]
n_pontos       = 500;     % Numero de pontos por grafico
salvar_figuras = false;   % true para exportar PNGs (300 dpi)

opts = odeset('MaxStep', max_step, 'RelTol', 1e-6, 'AbsTol', 1e-8);

%% 1. SIMULA OS 5 MODOS NATURAIS (1=SP, 2=Fugoide, 3=Roll, 4=Dutch Roll, 5=Espiral)
[t1, yL1, yN1] = simular_modo_item3(1, n_pontos, opts);
[t2, yL2, yN2] = simular_modo_item3(2, n_pontos, opts);
[t3, yL3, yN3] = simular_modo_item3(3, n_pontos, opts);
[t4, yL4, yN4] = simular_modo_item3(4, n_pontos, opts);
[t5, yL5, yN5] = simular_modo_item3(5, n_pontos, opts);

%% 2. FIGURA 1: MODOS LONGITUDINAIS (Periodo Curto e Fugoide)
f1 = figure('Name', 'Item 3 (Piper 1/6) - Modos Longitudinais', 'Position', [100 100 1050 680], 'Color', 'w');

subplot(2,2,1); plot(t1, rad2deg(yN1(:,8)), 'b', t1, rad2deg(yL1(:,4)), 'r--', 'LineWidth', 1.5);
title('Modo 1: Periodo Curto - Arfagem \theta'); xlabel('Tempo (s)'); ylabel('\theta (deg)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,2); plot(t1, rad2deg(yN1(:,5)), 'b', t1, rad2deg(yL1(:,3)), 'r--', 'LineWidth', 1.5);
title('Modo 1: Periodo Curto - Taxa de Arfagem q'); xlabel('Tempo (s)'); ylabel('q (deg/s)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,3); plot(t2, yN2(:,1), 'b', t2, yL2(:,1), 'r--', 'LineWidth', 1.5);
title('Modo 2: Fugoide - Velocidade V_T'); xlabel('Tempo (s)'); ylabel('V_T (m/s)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(2,2,4); plot(t2, rad2deg(yN2(:,8)), 'b', t2, rad2deg(yL2(:,4)), 'r--', 'LineWidth', 1.5);
title('Modo 2: Fugoide - Arfagem \theta'); xlabel('Tempo (s)'); ylabel('\theta (deg)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

%% 3. FIGURA 2: MODOS LATERO-DIRECIONAIS (Roll Puro, Dutch Roll e Espiral)
f2 = figure('Name', 'Item 3 (Piper 1/6) - Modos Latero-Direcionais', 'Position', [150 80 1050 880], 'Color', 'w');

subplot(3,2,1); plot(t3, rad2deg(yN3(:,4)), 'b', t3, rad2deg(yL3(:,2)), 'r--', 'LineWidth', 1.5);
title('Modo 3: Rolamento Puro - Taxa p'); xlabel('Tempo (s)'); ylabel('p (deg/s)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(3,2,2); plot(t3, rad2deg(yN3(:,7)), 'b', t3, rad2deg(yL3(:,4)), 'r--', 'LineWidth', 1.5);
title('Modo 3: Rolamento Puro - Angulo \phi'); xlabel('Tempo (s)'); ylabel('\phi (deg)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(3,2,3); plot(t4, rad2deg(yN4(:,3)), 'b', t4, rad2deg(yL4(:,1)), 'r--', 'LineWidth', 1.5);
title('Modo 4: Dutch Roll - Derrapagem \beta'); xlabel('Tempo (s)'); ylabel('\beta (deg)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(3,2,4); plot(t4, rad2deg(yN4(:,6)), 'b', t4, rad2deg(yL4(:,3)), 'r--', 'LineWidth', 1.5);
title('Modo 4: Dutch Roll - Taxa de Guinada r'); xlabel('Tempo (s)'); ylabel('r (deg/s)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(3,2,5); plot(t5, rad2deg(yN5(:,7)), 'b', t5, rad2deg(yL5(:,4)), 'r--', 'LineWidth', 1.5);
title('Modo 5: Espiral - Rolamento \phi'); xlabel('Tempo (s)'); ylabel('\phi (deg)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

subplot(3,2,6); plot(t5, rad2deg(yN5(:,9)), 'b', t5, rad2deg(yL5(:,5)), 'r--', 'LineWidth', 1.5);
title('Modo 5: Espiral - Guinada \psi'); xlabel('Tempo (s)'); ylabel('\psi (deg)');
legend('Nao Linear', 'Linear', 'Location', 'best'); grid on;

if salvar_figuras
    exportgraphics(f1, 'item3_1_6_modos_long.png', 'Resolution', 300);
    exportgraphics(f2, 'item3_1_6_modos_lat.png', 'Resolution', 300);
end

disp('Figuras do Item 3 (Piper 1/6) geradas com sucesso!');

%% FUNCOES LOCAIS
function [tvec, y_lin, y_nl] = simular_modo_item3(modo_idx, n_pontos, opts)
    assignin('base', 'modo_item3', modo_idx);
    evalin('base', 'item3_preparar;');

    A_long   = evalin('base', 'A_long');   B_long = evalin('base', 'B_long'); C_long = evalin('base', 'C_long');
    A_lat    = evalin('base', 'A_lat');    B_lat  = evalin('base', 'B_lat');  C_lat  = evalin('base', 'C_lat');
    dx0_long = evalin('base', 'dx0_long'); dx0_lat = evalin('base', 'dx0_lat');
    Ye_long  = evalin('base', 'Ye_long');  Ye_lat  = evalin('base', 'Ye_lat');
    X0_nl    = evalin('base', 'X0_nl');    Ue      = evalin('base', 'Ue');
    T_sim    = evalin('base', 'T_sim_item3');
    par_gen  = evalin('base', 'par_gen');  par_aero = evalin('base', 'par_aero'); par_prop = evalin('base', 'par_prop');

    tvec = linspace(0, T_sim, n_pontos)';
    if modo_idx <= 2
        sys   = ss(A_long, B_long, C_long, zeros(5, 2));
        y_lin = initial(sys, dx0_long, tvec) + Ye_long.';
    else
        sys   = ss(A_lat, B_lat, C_lat, zeros(5, 2));
        y_lin = initial(sys, dx0_lat, tvec) + Ye_lat.';
    end

    [~, X_nl] = ode45(@(t, X) dyn_rigidbody(t, X, Ue, par_gen, par_aero, par_prop), tvec, X0_nl, opts);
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

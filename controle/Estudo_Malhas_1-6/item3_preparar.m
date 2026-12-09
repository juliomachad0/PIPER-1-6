%% item3_preparar.m - Prepara o workspace e calcula tempos de simulacao (Item 3 - Piper 1/6)
%% 0. PARAMETROS FUNDAMENTAIS DE TESTE
k_modos           = [0.15, 0.20, 0.10, 0.15, 0.05]; % Amplitudes: [Short Period, Fugoide, Roll, Dutch Roll, Espiral]
n_tau_estavel     = 5;    % Numero de constantes de tempo para modos estaveis
n_ciclos_osc      = 2.5;  % Numero minimo de ciclos para modos oscilatoros
fator_t2_instavel = 1.7;  % Fator sobre o tempo de dobra (t2) para modo instavel

%% 1. PLANTA E EQUILIBRIO
matrizes_malhas; % Carrega A_long, B_long, C_long, D_long, A_lat, B_lat, C_lat, D_lat, Xe, Ue, par_*

Ye_long = [VT0; alpha0; 0; theta0; H0];
Ye_lat  = [0; 0; 0; 0; 0];

%% 2. AUTOVALORES, AUTOVETORES E TEMPOS DE SIMULACAO DOS MODOS NATURAIS
% Ordena longitudinais nao-nulos por |lam| decrescente (evita polo neutro ~0 quando Cm_alpha = 0)
[V_long, Lam_long] = eig(A_long(1:4, 1:4));
lam_long = diag(Lam_long);
idx_nz = find(abs(lam_long) > 1e-4);
[~, ord_nz] = sort(abs(lam_long(idx_nz)), 'descend');
ord_long = idx_nz(ord_nz);
lam_sp = lam_long(ord_long(1));   v_sp = real(V_long(:, ord_long(1)));   % Short Period / subs. arfagem (mais rapido)
lam_ph = lam_long(ord_long(end)); v_ph = real(V_long(:, ord_long(end))); % Fugoide / subs. velocidade (mais lento nao-nulo)

[V_lat, Lam_lat] = eig(A_lat(1:4, 1:4));
lam_lat = diag(Lam_lat);
idx_dr    = find(abs(imag(lam_lat)) > 1e-3, 1);
idx_reais = find(abs(imag(lam_lat)) <= 1e-3);
[~, ord_reais] = sort(real(lam_lat(idx_reais)));
lam_roll   = lam_lat(idx_reais(ord_reais(1))); v_roll   = real(V_lat(:, idx_reais(ord_reais(1)))); % Roll Puro
lam_spiral = lam_lat(idx_reais(ord_reais(2))); v_spiral = real(V_lat(:, idx_reais(ord_reais(2)))); % Espiral
lam_dr     = lam_lat(idx_dr);                  v_dutch  = real(V_lat(:, idx_dr));                % Dutch Roll

nomes = {'1. Short Period', '2. Fugoide', '3. Roll Puro', '4. Dutch Roll', '5. Espiral'};
polos = [lam_sp, lam_ph, lam_roll, lam_dr, lam_spiral];
tempos_sim = zeros(1, 5);

fprintf('\n%-16s | %-18s | %-6s | %-9s | %-10s | %-10s | %-12s\n', ...
    'Modo', 'Autovalor', 'Zeta', 'wn(rad/s)', 'Tau/t2 (s)', 'Periodo(s)', 'Stop Time(s)');
fprintf('-----------------------------------------------------------------------------------------------\n');

for i = 1:5
    sigma = real(polos(i));
    wd    = abs(imag(polos(i)));
    wn    = abs(polos(i));
    zeta  = -sigma / max(wn, eps);

    if wd > 1e-3
        T_osc = 2 * pi / wd;
    else
        T_osc = 0;
    end

    if sigma < -1e-4
        param_tempo = 1 / abs(sigma);
        t_sim = min(max(n_tau_estavel * param_tempo, n_ciclos_osc * T_osc), 60);
    elseif sigma > 1e-4
        param_tempo = log(2) / sigma;
        t_sim = min(fator_t2_instavel * param_tempo, 60);
    else
        param_tempo = Inf;
        t_sim = 20;
    end
    tempos_sim(i) = t_sim;

    fprintf('%-16s | %+7.3f %+7.3fj | %6.3f | %9.3f | %10.2f | %10.2f | %12.1f\n', ...
        nomes{i}, sigma, wd, zeta, wn, param_tempo, T_osc, ceil(t_sim));
end

%% 3. ESCOLHA DO MODO E CONDICOES INICIAIS (1=SP, 2=Fugoide, 3=Roll, 4=Dutch Roll, 5=Espiral)
if evalin('base', 'exist(''modo_item3'', ''var'')')
    modo = evalin('base', 'modo_item3');
else
    modo = 1; % Valor padrao
end

dx0_long = zeros(5, 1);
dx0_lat  = zeros(5, 1);
dx0_nl   = zeros(12, 1);

vetores_modos = {v_sp, v_ph, v_roll, v_dutch, v_spiral};
v = k_modos(modo) * (vetores_modos{modo} / norm(vetores_modos{modo}));

if modo <= 2
    dx0_long(1:4)     = v;
    dx0_nl([1 3 5 8]) = v;
else
    dx0_lat(1:4)      = v;
    dx0_nl([2 4 6 7]) = v;
end

X0_nl = Xe + dx0_nl;
T_sim_item3 = ceil(tempos_sim(modo));

fprintf('\nPronto! [Piper 1/6] %s configurado. Stop Time sugerido: %.0f s.\n', nomes{modo}, T_sim_item3);

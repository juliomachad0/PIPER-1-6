%% calcular_tempos.m - Calcula o Stop Time ideal para cada modo natural
item3_preparar; % Carrega A_long e A_lat no workspace

% Autovalores das dinamicas (4x4, sem estados cinematicos neutros)
eig_long = eig(A_long(1:4, 1:4));
eig_lat  = eig(A_lat(1:4, 1:4));

% Ordenar longitudinais: Short Period (maior imag) e Fugoide (menor imag)
[~, ord_long] = sort(abs(imag(eig_long)), 'descend');
lam_sp = eig_long(ord_long(1));
lam_ph = eig_long(ord_long(3));

% Separar laterais: Dutch Roll (complexo), Roll (mais negativo) e Espiral
lam_dr = eig_lat(find(abs(imag(eig_lat)) > 1e-3, 1));
reais  = sort(real(eig_lat(abs(imag(eig_lat)) <= 1e-3)));
lam_roll   = reais(1);
lam_spiral = reais(2);

nomes = {'1. Short Period', '2. Fugoide', '3. Roll Puro', '4. Dutch Roll', '5. Espiral'};
polos = [lam_sp, lam_ph, lam_roll, lam_dr, lam_spiral];

fprintf('\n%-18s | %-18s | %-10s | %-10s | %-12s\n', ...
    'Modo', 'Autovalor', 'Tau/t2 (s)', 'Periodo(s)', 'Stop Time(s)');
fprintf('-------------------------------------------------------------------------------\n');

for i = 1:5
    sigma = real(polos(i));
    wd    = abs(imag(polos(i)));

    % Periodo de oscilacao (se houver parte imaginaria)
    if wd > 1e-3
        T_osc = 2 * pi / wd;
    else
        T_osc = 0;
    end

    % Calculo do tempo de simulacao
    if sigma < 0
        tau = 1 / abs(sigma);
        t_sim = max(5 * tau, 2.5 * T_osc); % 5 constantes de tempo ou 2.5 ciclos
        param_tempo = tau;
    else
        t2 = log(2) / sigma;               % Tempo para dobrar amplitude (modo instavel)
        t_sim = 1.7 * t2;
        param_tempo = t2;
    end

    fprintf('%-18s | %+7.3f %+7.3fj | %10.2f | %10.2f | %12.1f\n', ...
        nomes{i}, sigma, wd, param_tempo, T_osc, ceil(t_sim));
end
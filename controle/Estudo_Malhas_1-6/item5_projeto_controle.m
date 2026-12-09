%% item5_projeto_controle.m - Projeto das malhas de controle (Item 5 - Piper 1/6)
% Metodologia: dissertacao do Marcelo H. Santos (Cap. 4), generalizada para qualquer sinal de B
%  - SAS (Kq, Kp_sas, Kr): LGR (com regra automatica MIL-F-8785C Nivel 1 para Kq)
%  - Controladores PI (theta, VT, H, phi): PID Tuner (pidtune) com banda/margem de fase alvo
%  - Guinada: phi_ref = u0/(g*tau_psi) * (psi_ref - psi)  (Eq. 4.21)

%% 0. ESPECIFICACOES DE PROJETO (MIL-F-8785C Classe I, Cat. C, Nivel 1 - Marcelo Cap. 4)
zeta_sp_alvo   = 0.70;         % Amortecimento alvo do periodo curto (Fig. 4.2)
zeta_sp_nivel1 = [0.35, 1.30]; % Faixa Nivel 1 MIL-F-8785C Tabela 3.7 (Cat. C)
polo_roll_alvo = -15;          % Polo alvo do rolamento puro [1/s] (Fig. 4.10)
zeta_dr_alvo   = 0.707;        % Amortecimento alvo do dutch roll (Fig. 4.11)
tau_w          = 1.0;          % Constante de tempo do filtro washout [s] (Eq. 4.10)

wc_theta = 1.88;  PM_theta = 59;   % Arfagem    theta_ref -> delta_e (Sec. 4.1.1)
wc_vel   = 0.673; PM_vel   = 60;   % Velocidade VT_ref -> delta_T     (Sec. 4.1.2)
wc_alt   = 0.396; PM_alt   = 55;   % Altitude   H_ref -> theta_ref     (Sec. 4.1.3)
wc_phi   = 0.45;  PM_phi   = 65;   % Rolamento  phi_ref -> delta_a (reduzida pelo par de zeros em 0.775 rad/s e polo espiral +0.145 rad/s)
ts_psi   = 150;                    % Tempo de acomodacao da guinada [s] (limitado pelo zero RHP em +0.196 rad/s devido a Cn_da = -0.0432)

%% 1. PLANTA E ANALISE DE ESTABILIDADE EM MALHA ABERTA
matrizes_malhas; % Carrega A_long, B_long, C_long, D_long, A_lat, B_lat, C_lat, D_lat, Xe, Ue, par_*

Ye_long = [VT0; alpha0; 0; theta0; H0];
s = tf('s');
g = 9.80665;

disp('=== AUTOVALORES LONGITUDINAIS (MALHA ABERTA - PIPER 1/6) ===');
damp(A_long)
disp('=== AUTOVALORES LATERO-DIRECIONAIS (MALHA ABERTA - PIPER 1/6) ===');
damp(A_lat)

%% 2. PROJETO LONGITUDINAL
G_long = ss(A_long, B_long, C_long, D_long);

% 2.1 SAS de Arfagem (q -> de): regra automatica MIL-F-8785C Nivel 1
p_long_ab = eig(A_long(1:4, 1:4));
pc_long_ab = p_long_ab(abs(imag(p_long_ab)) > 1e-2);
if isempty(pc_long_ab)
    Kq = 0;
    fprintf('\n[SAS Arfagem] Malha aberta sem par complexo conjugado de periodo curto (Cm_alpha = 0, polos reais) -> Kq = 0.\n');
else
    [~, ord_sp] = sort(abs(p_long_ab), 'descend');
    p_sp = p_long_ab(ord_sp(1:2));
    wn_sp_ab = sqrt(real(p_sp(1) * p_sp(2)));
    zeta_sp_ab = -real(p_sp(1) + p_sp(2)) / (2 * wn_sp_ab);
    if zeta_sp_ab >= zeta_sp_nivel1(1) && zeta_sp_ab <= zeta_sp_nivel1(2)
        Kq = 0;
        fprintf('\n[SAS Arfagem] Periodo curto aberto ja esta no Nivel 1 (zeta_eq = %.3f em [%.2f, %.2f]) -> Kq = 0.\n', ...
            zeta_sp_ab, zeta_sp_nivel1(1), zeta_sp_nivel1(2));
    else
        Kq = ganho_lgr(G_long(3, 2), 'zeta', zeta_sp_alvo, 0);
    end
end
G_long_sas = feedback(G_long, [0 0 0 0 0; 0 0 Kq 0 0]);

% 2.2 Arfagem (theta_ref -> de): PID Tuner
G_theta = G_long_sas(4, 2);
C_theta = pidtune(G_theta, 'PI', wc_theta, pidtuneOptions('PhaseMargin', PM_theta));
G_long_th = feedback(G_long_sas * blkdiag(1, C_theta), [0 0 0 0 0; 0 0 0 1 0]);

% 2.3 Velocidade (VT_ref -> Pi) e Altitude (H_ref -> theta_ref) em paralelo
G_vel = G_long_th(1, 1);
C_vel = pidtune(G_vel, 'PI', wc_vel, pidtuneOptions('PhaseMargin', PM_vel));

G_H = G_long_th(5, 2);
C_alt = pidtune(G_H, 'PI', wc_alt, pidtuneOptions('PhaseMargin', PM_alt));

G_long_cl = feedback(G_long_th * blkdiag(C_vel, C_alt), [1 0 0 0 0; 0 0 0 0 1]);

%% 3. PROJETO LATERO-DIRECIONAL
G_lat = ss(A_lat, B_lat, C_lat, D_lat);

% 3.1 SAS de Rolamento (p -> da) + Yaw Damper com Washout (r -> dr)
% Busca bilateral (sinal_busca = 0) para atender tanto polos de rolamento mais rapidos quanto mais lentos que polo_roll_alvo
Kp_sas = ganho_lgr(G_lat(2, 1), 'polo_real', polo_roll_alvo, 0);
G_lat_p = feedback(G_lat, [0 Kp_sas 0 0 0; 0 0 0 0 0]);

Gw = tau_w * s / (tau_w * s + 1);
Kr = ganho_lgr(minreal(Gw * G_lat_p(3, 2)), 'zeta', zeta_dr_alvo, sign(B_lat(3, 2)));
G_lat_sas = feedback(G_lat, [0 Kp_sas 0 0 0; 0 0 Kr * Gw 0 0]);

% 3.2 Rolamento (phi_ref -> da): PID Tuner
G_phi = G_lat_sas(4, 1);
C_phi = pidtune(G_phi, 'PI', wc_phi, pidtuneOptions('PhaseMargin', PM_phi));
G_lat_phi = feedback(G_lat_sas * blkdiag(C_phi, 1), [0 0 0 1 0; 0 0 0 0 0]);

% 3.3 Guinada / Heading em cascata (psi_ref -> phi_ref): Eq. 4.21 (ts ~ 4*tau_psi)
u0 = Xe(1);
tau_psi = ts_psi / 4;
C_psi = u0 / (g * tau_psi);
G_lat_cl = feedback(G_lat_phi * blkdiag(C_psi, 1), [0 0 0 0 1; 0 0 0 0 0]);

%% 4. RESUMO DE GANHOS, MARGENS E POLOS EM MALHA FECHADA
fprintf('\n--- GANHOS CALCULADOS (PIPER 1/6) ---\n');
fprintf('Kq = %+.4f | Kp_sas = %+.4f | Kr = %+.4f\n', Kq, Kp_sas, Kr);
fprintf('C_theta: Kp = %+.5f, Ki = %+.5f\n', C_theta.Kp, C_theta.Ki);
fprintf('C_vel  : Kp = %+.5f, Ki = %+.5f\n', C_vel.Kp, C_vel.Ki);
fprintf('C_alt  : Kp = %+.5f, Ki = %+.5f\n', C_alt.Kp, C_alt.Ki);
fprintf('C_phi  : Kp = %+.5f, Ki = %+.5f\n', C_phi.Kp, C_phi.Ki);
fprintf('C_psi  : K  = %+.5f (tau_psi = %.3f s)\n', C_psi, tau_psi);

[gm_th, pm_th] = margin(C_theta * G_theta);
[gm_vl, pm_vl] = margin(C_vel * G_vel);
[gm_al, pm_al] = margin(C_alt * G_H);
[gm_ph, pm_ph] = margin(C_phi * G_phi);
[gm_ps, pm_ps] = margin(C_psi * G_lat_phi(5, 1));

fprintf('\n--- MARGENS DE ESTABILIDADE (MARGIN - PIPER 1/6) ---\n');
fprintf('Pitch (theta) : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_th, 20*log10(max(gm_th,eps)), pm_th);
fprintf('Velocidade VT : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_vl, 20*log10(max(gm_vl,eps)), pm_vl);
fprintf('Altitude (H)  : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_al, 20*log10(max(gm_al,eps)), pm_al);
fprintf('Roll (phi)    : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_ph, 20*log10(max(gm_ph,eps)), pm_ph);
fprintf('Heading (psi) : GM = %.2f (%.1f dB) | PM = %.1f deg\n', gm_ps, 20*log10(max(gm_ps,eps)), pm_ps);

fprintf('\nMaior parte real longitudinal (MIMO): %+.4f\n', max(real(pole(G_long_cl))));
fprintf('Maior parte real latero-direcional (MIMO): %+.4f\n', max(real(pole(G_lat_cl))));

%% FUNCAO LOCAL: SINTONIA DE GANHO VIA LGR (CONVENCAO feedback(L, K))
function K = ganho_lgr(L, criterio, alvo, sinal_busca)
    if sinal_busca == 0
        sinais = [1, -1];
    else
        sinais = sinal_busca;
    end
    raizes = [];
    for sgn = sinais
        Kg = sgn * logspace(-4, 1, 4000);
        e = arrayfun(@(k) err_lgr(L, k, criterio, alvo), Kg);
        for i = 1:(numel(Kg) - 1)
            if isfinite(e(i)) && isfinite(e(i+1)) && (e(i) * e(i+1) <= 0)
                try
                    kr = fzero(@(k) err_lgr(L, k, criterio, alvo), [Kg(i), Kg(i+1)]);
                    if isfinite(kr)
                        raizes(end+1) = kr; %#ok<AGROW>
                    end
                catch
                end
            end
        end
    end

    if isempty(raizes)
        error('ganho_lgr: especificacao %s = %g inatingivel no ramo sinal=%+d', criterio, alvo, sinal_busca);
    end

    [~, idx] = min(abs(raizes));
    K = raizes(idx);
end

function val = err_lgr(L, k, criterio, alvo)
    p = pole(feedback(L, k));
    if strcmp(criterio, 'zeta')
        pc = p(imag(p) > 1e-2);
        if isempty(pc)
            val = NaN;
            return;
        end
        [~, idx] = max(abs(pc));
        val = -real(pc(idx)) / abs(pc(idx)) - alvo;
    else
        pr = real(p(abs(imag(p)) < 1e-3));
        if isempty(pr)
            val = NaN;
            return;
        end
        val = min(pr) - alvo;
    end
end

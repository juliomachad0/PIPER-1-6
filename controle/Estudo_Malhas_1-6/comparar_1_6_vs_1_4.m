%% comparar_1_6_vs_1_4.m - Comparacao Piper 1/6 vs Piper 1/4 em VT0 = 15 m/s, H0 = 100 m
% Executa o projeto do Piper 1/6 (Estudo_Malhas_1-6) e recalcula o Piper 1/4 na mesma
% condicao de equilibrio (VT0 = 15 m/s, H0 = 100 m de equilibrium.m) sem alterar Estudo_Malhas/.

%% 1. RESULTADOS DO PIPER 1/6 (VT0 = 15 m/s, H0 = 100 m)
evalc('item5_projeto_controle;');
res16.par_gen = par_gen; res16.par_aero = par_aero; res16.par_prop = par_prop;
res16.Xe = Xe; res16.Ue = Ue; res16.Xe_eq = Xe_eq_ref; res16.Ue_eq = Ue_eq_ref;
res16.A_long = A_long; res16.B_long = B_long; res16.A_lat = A_lat; res16.B_lat = B_lat;
res16.Kq = Kq; res16.Kp_sas = Kp_sas; res16.Kr = Kr;
res16.C_theta = C_theta; res16.C_vel = C_vel; res16.C_alt = C_alt;
res16.C_phi = C_phi; res16.C_psi = C_psi;
res16.gm = [gm_th, gm_vl, gm_al, gm_ph, gm_ps];
res16.pm = [pm_th, pm_vl, pm_al, pm_ph, pm_ps];
res16.max_re_long = max(real(pole(G_long_cl)));
res16.max_re_lat  = max(real(pole(G_lat_cl)));

%% 2. RECALCULO DO PIPER 1/4 NA MESMA CONDICAO (VT0 = 15 m/s, H0 = 100 m)
% Dados fundamentais do Piper 1/4 (Marcelo, Tabelas 2.1, 2.2, 2.3 e 2.4 - coluna 15 m/s)
pg14.S = 0.8169; pg14.c = 0.3491; pg14.b = 2.34; pg14.m = 7.62;
pg14.Ixx = 0.5528; pg14.Iyy = 0.6335; pg14.Izz = 1.0783; pg14.Ixz = 0.0120; pg14.Ixy = 0; pg14.Iyz = 0;
AR14 = 6.7030;
pa14.Vref = VT0;
pa14.CL.null = 0.14135; pa14.CL.alpha = (2*pi)/(1 + 2/AR14); pa14.CL.q = 7.3859;
pa14.CD.null = 0.02269;
pa14.Cm.null = 0; pa14.Cm.alpha = -2.0327; pa14.Cm.q = -12.9568; pa14.Cm.ce = -1.1982;
pa14.CY.beta = -0.1373; pa14.CY.p = 0.1434; pa14.CY.r = 0.1311; pa14.CY.ca = 0; pa14.CY.cr = -0.0926;
pa14.Cl.beta = -0.0782; pa14.Cl.p = -0.5095; pa14.Cl.r = 0.1969; pa14.Cl.ca = -0.3421; pa14.Cl.cr = -0.0130;
pa14.Cn.beta = 0.0710;  pa14.Cn.p = -0.0531; pa14.Cn.r = -0.0899; pa14.Cn.ca = -0.0137; pa14.Cn.cr = 0.0562;
pp14.Fmax = 146; pp14.xF = 0; pp14.yF = 0; pp14.zF = 0; pp14.aF = 0; pp14.bF = 0;

eq14 = @(v) [1 0 0 0 0; 0 0 1 0 0; 0 0 0 0 1] * eye(5,12) * ...
    dyn_rigidbody(0, [VT0*cos(v(3)); 0; VT0*sin(v(3)); 0; 0; 0; 0; v(3); 0; 0; 0; -H0], ...
                     [v(1); v(2); 0; 0], pg14, pa14, pp14);
sol14 = fsolve(eq14, [0.05; -0.15; 0.10], optimoptions('fsolve', 'Display', 'off'));
Xe14 = [VT0*cos(sol14(3)); 0; VT0*sin(sol14(3)); 0; 0; 0; 0; sol14(3); 0; 0; 0; -H0];
Ue14 = [sol14(1); sol14(2); 0; 0];
[Af14, Bf14, Cf14, Df14] = lin(Xe14, Ue14, pg14, pa14, pp14);

A_long14 = Af14(idx_long, idx_long); B_long14 = Bf14(idx_long, idu_long);
C_long14 = Cf14(idy_long, idx_long); D_long14 = Df14(idy_long, idu_long);
A_lat14  = Af14(idx_lat, idx_lat);   B_lat14  = Bf14(idx_lat, idu_lat);
C_lat14  = Cf14(idy_lat, idx_lat);   D_lat14  = Df14(idy_lat, idu_lat);

G_long14 = ss(A_long14, B_long14, C_long14, D_long14);
G_lat14  = ss(A_lat14, B_lat14, C_lat14, D_lat14);

% Mesma regra automatica MIL-F-8785C Nivel 1 para Kq
p_sp14 = eig(A_long14(1:4,1:4)); [~, o14] = sort(abs(p_sp14), 'descend'); p_sp14 = p_sp14(o14(1:2));
z_sp14 = -real(p_sp14(1)+p_sp14(2)) / (2*sqrt(real(p_sp14(1)*p_sp14(2))));
if z_sp14 >= zeta_sp_nivel1(1) && z_sp14 <= zeta_sp_nivel1(2)
    Kq14 = 0;
else
    Kq14 = busca_lgr(G_long14(3,2), 'zeta', zeta_sp_alvo, -sign(B_long14(3,2)));
end
G_long14_sas = feedback(G_long14, [0 0 0 0 0; 0 0 Kq14 0 0]);
C_th14 = pidtune(G_long14_sas(4,2), 'PI', wc_theta, pidtuneOptions('PhaseMargin', PM_theta));
G_long14_th = feedback(G_long14_sas * blkdiag(1, C_th14), [0 0 0 0 0; 0 0 0 1 0]);
C_vl14 = pidtune(G_long14_th(1,1), 'PI', wc_vel, pidtuneOptions('PhaseMargin', PM_vel));
C_al14 = pidtune(G_long14_th(5,2), 'PI', wc_alt, pidtuneOptions('PhaseMargin', PM_alt));
G_long14_cl = feedback(G_long14_th * blkdiag(C_vl14, C_al14), [1 0 0 0 0; 0 0 0 0 1]);

% Especificacoes originais da Parte 1 (Marcelo Cap. 4) para o Piper 1/4 @ 15 m/s, 100 m
wc_phi14 = 1.394; PM_phi14 = 72; ts_psi14 = 32.5;
Kp14 = busca_lgr(G_lat14(2,1), 'polo_real', polo_roll_alvo, -sign(B_lat14(2,1)));
G_lat14_p = feedback(G_lat14, [0 Kp14 0 0 0; 0 0 0 0 0]);
Kr14 = busca_lgr(minreal(Gw * G_lat14_p(3,2)), 'zeta', zeta_dr_alvo, sign(B_lat14(3,2)));
G_lat14_sas = feedback(G_lat14, [0 Kp14 0 0 0; 0 0 Kr14*Gw 0 0]);
C_ph14 = pidtune(G_lat14_sas(4,1), 'PI', wc_phi14, pidtuneOptions('PhaseMargin', PM_phi14));
G_lat14_phi = feedback(G_lat14_sas * blkdiag(C_ph14, 1), [0 0 0 1 0; 0 0 0 0 0]);
C_ps14 = Xe14(1) / (g * (ts_psi14 / 4));
G_lat14_cl = feedback(G_lat14_phi * blkdiag(C_ps14, 1), [0 0 0 0 1; 0 0 0 0 0]);

[gm14_th, pm14_th] = margin(C_th14 * G_long14_sas(4,2));
[gm14_vl, pm14_vl] = margin(C_vl14 * G_long14_th(1,1));
[gm14_al, pm14_al] = margin(C_al14 * G_long14_th(5,2));
[gm14_ph, pm14_ph] = margin(C_ph14 * G_lat14_sas(4,1));
[gm14_ps, pm14_ps] = margin(C_ps14 * G_lat14_phi(5,1));

%% 3. IMPRESSAO DAS TABELAS COMPARATIVAS
fprintf('\n================ COMPARACAO: PARAMETROS FUNDAMENTAIS (1/6 vs 1/4) ================\n');
fprintf('%-16s | %15s | %15s\n', 'Parametro', 'Piper 1/6', 'Piper 1/4');
fprintf('----------------------------------------------------------------------------------\n');
fprintf('%-16s | %15.4f | %15.4f\n', 'm (kg)',        res16.par_gen.m,    pg14.m);
fprintf('%-16s | %15.4f | %15.4f\n', 'S (m^2)',       res16.par_gen.S,    pg14.S);
fprintf('%-16s | %15.4f | %15.4f\n', 'b (m)',         res16.par_gen.b,    pg14.b);
fprintf('%-16s | %15.4f | %15.4f\n', 'c_bar (m)',     res16.par_gen.c,    pg14.c);
fprintf('%-16s | %15.4f | %15.4f\n', 'Ixx (kg.m^2)',  res16.par_gen.Ixx,  pg14.Ixx);
fprintf('%-16s | %15.4f | %15.4f\n', 'Iyy (kg.m^2)',  res16.par_gen.Iyy,  pg14.Iyy);
fprintf('%-16s | %15.4f | %15.4f\n', 'Izz (kg.m^2)',  res16.par_gen.Izz,  pg14.Izz);
fprintf('%-16s | %15.4f | %15.4f\n', 'Ixz (kg.m^2)',  res16.par_gen.Ixz,  pg14.Ixz);
fprintf('%-16s | %15.4f | %15.4f\n', 'Fmax (N)',      res16.par_prop.Fmax, pp14.Fmax);
fprintf('%-16s | %15.4f | %15.4f\n', 'Vref (m/s)',    res16.par_aero.Vref, pa14.Vref);
fprintf('%-16s | %15.4f | %15.4f\n', 'CL_0*',         res16.par_aero.CL.null, pa14.CL.null);
fprintf('%-16s | %15.4f | %15.4f\n', 'CL_alpha*',     res16.par_aero.CL.alpha, pa14.CL.alpha);
fprintf('%-16s | %15.4f | %15.4f\n', 'CD_0*',         res16.par_aero.CD.null, pa14.CD.null);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cm_0',          res16.par_aero.Cm.null, pa14.Cm.null);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cm_alpha',      res16.par_aero.Cm.alpha, pa14.Cm.alpha);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cm_q',          res16.par_aero.Cm.q, pa14.Cm.q);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cm_de',         res16.par_aero.Cm.ce, pa14.Cm.ce);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cl_p',          res16.par_aero.Cl.p, pa14.Cl.p);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cl_da',         res16.par_aero.Cl.ca, pa14.Cl.ca);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cn_beta',       res16.par_aero.Cn.beta, pa14.Cn.beta);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cn_r',          res16.par_aero.Cn.r, pa14.Cn.r);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cn_da',         res16.par_aero.Cn.ca, pa14.Cn.ca);
fprintf('%-16s | %15.4f | %15.4f\n', 'Cn_dr',         res16.par_aero.Cn.cr, pa14.Cn.cr);

fprintf('\n================ COMPARACAO: EQUILIBRIO (VT0 = 15 m/s, H0 = 100 m) ================\n');
fprintf('%-16s | %-15s | %-15s | %-15s\n', 'Variavel', 'Piper 1/6 fsolve', 'equilibrium.m', 'Piper 1/4 fsolve');
fprintf('-----------------------------------------------------------------------------------\n');
fprintf('%-16s | %15.4f | %15.4f | %15.4f\n', 'u0 (m/s)',      res16.Xe(1), res16.Xe_eq(1), Xe14(1));
fprintf('%-16s | %15.4f | %15.4f | %15.4f\n', 'w0 (m/s)',      res16.Xe(3), res16.Xe_eq(3), Xe14(3));
fprintf('%-16s | %15.4f | %15.4f | %15.4f\n', 'theta0 (rad)',  res16.Xe(8), res16.Xe_eq(8), Xe14(8));
fprintf('%-16s | %15.2f | %15.2f | %15.2f\n', 'theta0 (deg)',  rad2deg(res16.Xe(8)), rad2deg(res16.Xe_eq(8)), rad2deg(Xe14(8)));
fprintf('%-16s | %15.4f | %15.4f | %15.4f\n', 'Pi0 (manete)',  res16.Ue(1), res16.Ue_eq(1), Ue14(1));
fprintf('%-16s | %15.4f | %15.4f | %15.4f\n', 'de0 (rad)',     res16.Ue(2), res16.Ue_eq(2), Ue14(2));

fprintf('\n================ AUTOVALORES EM MALHA ABERTA (15 m/s, 100 m) ================\n');
disp('--- Piper 1/6 Longitudinal ---'); damp(res16.A_long);
disp('--- Piper 1/4 Longitudinal (@15 m/s) ---'); damp(A_long14);
disp('--- Piper 1/6 Latero-Direcional ---'); damp(res16.A_lat);
disp('--- Piper 1/4 Latero-Direcional (@15 m/s) ---'); damp(A_lat14);

fprintf('\n================ COMPARACAO: GANHOS, MARGENS E POLOS FECHADOS (15 m/s, 100 m) ================\n');
fprintf('%-20s | %-20s | %-20s\n', 'Parametro', 'Piper 1/6', 'Piper 1/4 (@15m/s)');
fprintf('---------------------------------------------------------------------\n');
fprintf('%-20s | %+20.5f | %+20.5f\n', 'Kq (SAS Arf.)',     res16.Kq,         Kq14);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'Kp_sas (SAS Rol.)', res16.Kp_sas,     Kp14);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'Kr (Yaw Damper)',   res16.Kr,         Kr14);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'C_theta.Kp',        res16.C_theta.Kp, C_th14.Kp);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'C_theta.Ki',        res16.C_theta.Ki, C_th14.Ki);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'C_vel.Kp',          res16.C_vel.Kp,   C_vl14.Kp);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'C_vel.Ki',          res16.C_vel.Ki,   C_vl14.Ki);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'C_alt.Kp',          res16.C_alt.Kp,   C_al14.Kp);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'C_alt.Ki',          res16.C_alt.Ki,   C_al14.Ki);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'C_phi.Kp',          res16.C_phi.Kp,   C_ph14.Kp);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'C_phi.Ki',          res16.C_phi.Ki,   C_ph14.Ki);
fprintf('%-20s | %+20.5f | %+20.5f\n', 'C_psi',             res16.C_psi,      C_ps14);
fprintf('%-20s | %20.2f | %20.2f\n',   'GM theta (lin)',    res16.gm(1),      gm14_th);
fprintf('%-20s | %20.1f | %20.1f\n',   'PM theta (deg)',    res16.pm(1),      pm14_th);
fprintf('%-20s | %20.2f | %20.2f\n',   'GM vel (lin)',      res16.gm(2),      gm14_vl);
fprintf('%-20s | %20.1f | %20.1f\n',   'PM vel (deg)',      res16.pm(2),      pm14_vl);
fprintf('%-20s | %20.2f | %20.2f\n',   'GM alt (lin)',      res16.gm(3),      gm14_al);
fprintf('%-20s | %20.1f | %20.1f\n',   'PM alt (deg)',      res16.pm(3),      pm14_al);
fprintf('%-20s | %20.2f | %20.2f\n',   'GM phi (lin)',      res16.gm(4),      gm14_ph);
fprintf('%-20s | %20.1f | %20.1f\n',   'PM phi (deg)',      res16.pm(4),      pm14_ph);
fprintf('%-20s | %20.2f | %20.2f\n',   'GM psi (lin)',      res16.gm(5),      gm14_ps);
fprintf('%-20s | %20.1f | %20.1f\n',   'PM psi (deg)',      res16.pm(5),      pm14_ps);
fprintf('%-20s | %+20.4f | %+20.4f\n', 'max Re(long MIMO)', res16.max_re_long, max(real(pole(G_long14_cl))));
fprintf('%-20s | %+20.4f | %+20.4f\n', 'max Re(lat MIMO)',  res16.max_re_lat,  max(real(pole(G_lat14_cl))));

function K = busca_lgr(L, criterio, alvo, sinal_busca)
    Kg = sinal_busca * logspace(-4, 1, 4000);
    e = arrayfun(@(k) err_l(L, k, criterio, alvo), Kg);
    raizes = [];
    for i = 1:(numel(Kg)-1)
        if isfinite(e(i)) && isfinite(e(i+1)) && (e(i)*e(i+1) <= 0)
            try
                kr = fzero(@(k) err_l(L, k, criterio, alvo), [Kg(i), Kg(i+1)]);
                if isfinite(kr), raizes(end+1) = kr; end %#ok<AGROW>
            catch
            end
        end
    end
    [~, idx] = min(abs(raizes));
    K = raizes(idx);
end

function val = err_l(L, k, criterio, alvo)
    p = pole(feedback(L, k));
    if strcmp(criterio, 'zeta')
        pc = p(imag(p) > 1e-2);
        if isempty(pc), val = NaN; return; end
        [~, idx] = max(abs(pc));
        val = -real(pc(idx)) / abs(pc(idx)) - alvo;
    else
        pr = real(p(abs(imag(p)) < 1e-3));
        if isempty(pr), val = NaN; return; end
        val = min(pr) - alvo;
    end
end

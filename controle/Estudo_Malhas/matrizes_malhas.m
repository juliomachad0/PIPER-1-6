%% matrizes.m - Matrizes A, B, C e D analiticas (Metodo Nelson)
%trim_analitico_14;
trim_numerico_matlabfcn;

CM_u = 0;
CM_alphadot = 0;

% %% ================= DINAMICA LONGITUDINAL =================
% Xu = -(2 * CD0) * Q * S / (m * VT0);
% Xw = -(CD_alpha - CL0) * Q * S / (m * VT0);
% Xq = 0;
% 
% Zu = -(2 * CL0) * Q * S / (m * VT0);
% Zw = -(CL_alpha + CD0) * Q * S / (m * VT0);
% Zq = -CL_q * (c / (2 * VT0)) * Q * S / m;
% 
% Mu = CM_u * (Q * S * c) / (VT0 * Jyy);
% Mw = CM_alpha * (Q * S * c) / (VT0 * Jyy);
% Mw_dot = CM_alphadot * (c / (2 * VT0)) * (Q * S * c) / (VT0 * Jyy);
% Mq = CM_q * (c / (2 * VT0)) * (Q * S * c) / Jyy;
% 
% X_pi = T_max / m;
% Z_pi = 0;
% M_pi = 0;
% 
% X_de = 0;
% Z_de = -CL_de * Q * S / m;
% M_de = CM_de * Q * S * c / Jyy;
% 
% A_long = [
%     Xu,              Xw,              Xq - w0,         -g*cos(theta0), 0;
%     Zu,              Zw,              u0 + Zq,         -g*sin(theta0), 0;
%     Mu + Mw_dot*Zu,  Mw + Mw_dot*Zw,  Mq + Mw_dot*u0,   0,             0;
%     0,               0,               1,                0,             0;
%     -sin(theta0),    cos(theta0),     0,               -u0*cos(theta0) - w0*sin(theta0), 0
% ];
% 
% B_long = [
%     X_pi,  X_de;
%     Z_pi,  Z_de;
%     M_pi,  M_de + Mw_dot*Z_de;
%     0,     0;
%     0,     0
% ];
% 
% C_long = [
%     1,    0,      0, 0,  0;
%     0,    1/VT0,  0, 0,  0;
%     0,    0,      1, 0,  0;
%     0,    0,      0, 1,  0;
%     0,    0,      0, 0, -1
% ];
% 
% D_long = zeros(5, 2);
% 
% %% ============== DINAMICA LATERO-DIRECIONAL ==============
% Yv = CY_beta * Q * S / (m * VT0);
% Yp = CY_p * (b / (2 * VT0)) * Q * S / m;
% Yr = CY_r * (b / (2 * VT0)) * Q * S / m;
% 
% Lv = CL_beta * Q * S * b / (VT0 * Jxx);
% Lp = CL_p * (b / (2 * VT0)) * Q * S * b / Jxx;
% Lr = CL_r * (b / (2 * VT0)) * Q * S * b / Jxx;
% 
% Nv = CN_beta * Q * S * b / (VT0 * Jzz);
% Np = CN_p * (b / (2 * VT0)) * Q * S * b / Jzz;
% Nr = CN_r * (b / (2 * VT0)) * Q * S * b / Jzz;
% 
% Y_da = CY_da * Q * S / m;
% Y_dr = CY_dr * Q * S / m;
% 
% L_da = CL_da * Q * S * b / Jxx;
% L_dr = CL_dr * Q * S * b / Jxx;
% 
% N_da = CN_da * Q * S * b / Jzz;
% N_dr = CN_dr * Q * S * b / Jzz;
% 
% den = 1 - (Jxz^2 / (Jxx * Jzz));
% 
% Lv_ast = (Lv + (Jxz / Jxx) * Nv) / den;
% Lp_ast = (Lp + (Jxz / Jxx) * Np) / den;
% Lr_ast = (Lr + (Jxz / Jxx) * Nr) / den;
% 
% Nv_ast = (Nv + (Jxz / Jzz) * Lv) / den;
% Np_ast = (Np + (Jxz / Jzz) * Lp) / den;
% Nr_ast = (Nr + (Jxz / Jzz) * Lr) / den;
% 
% L_da_ast = (L_da + (Jxz / Jxx) * N_da) / den;
% L_dr_ast = (L_dr + (Jxz / Jxx) * N_dr) / den;
% 
% N_da_ast = (N_da + (Jxz / Jzz) * L_da) / den;
% N_dr_ast = (N_dr + (Jxz / Jzz) * L_dr) / den;
% 
% A_lat = [
%     Yv,      Yp,       -(u0 - Yr),   g*cos(theta0), 0;
%     Lv_ast,  Lp_ast,   Lr_ast,       0,             0;
%     Nv_ast,  Np_ast,   Nr_ast,       0,             0;
%     0,       1,        tan(theta0),  0,             0;
%     0,       0,        sec(theta0),  0,             0
% ];
% 
% B_lat = [
%     Y_da,      Y_dr;
%     L_da_ast,  L_dr_ast;
%     N_da_ast,  N_dr_ast;
%     0,         0;
%     0,         0
% ];
% 
% C_lat = [
%     1/VT0, 0, 0, 0, 0;
%     0,     1, 0, 0, 0;
%     0,     0, 1, 0, 0;
%     0,     0, 0, 1, 0;
%     0,     0, 0, 0, 1
% ];
% 
% D_lat = zeros(5, 2);
% 
% disp('=== MATRIZES LONGITUDINAIS (NELSON) ===');
% A_long, B_long, C_long, D_long
% 
% disp('=== MATRIZES LATERO-DIRECIONAIS (NELSON) ===');
% A_lat, B_lat, C_lat, D_lat
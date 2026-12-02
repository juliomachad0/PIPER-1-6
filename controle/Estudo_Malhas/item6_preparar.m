%% item6_preparar.m - Prepara ganhos e referencias para Malha Fechada (Item 6)
item5_projeto_controle; % Carrega matrizes, Xe, Ue, par_* e ganhos (C_alt, C_theta, C_vel, C_phi, C_psi, Kq, Kp_sas, Kr)
%item5_projeto_controle;
% Referencias iniciais (equilibrio) e degraus de teste (aplicados em t = 5 s)
H_ini   = H0;               % 100 m
H_fim   = H0 + 10;          % Degrau de +10 m na altitude (vai para 110 m)

VT_ini  = VT0;              % 15 m/s
VT_fim  = VT0 + 2;          % Degrau de +2 m/s na velocidade (vai para 17 m/s)

psi_ini = 0;                % 0 rad
psi_fim = deg2rad(20);      % Degrau de +20 graus na guinada (rumo)

% Limites fisicos dos atuadores (Piper 1/6: +/- 25 deg e throttle [0, 1])
lim_sup = deg2rad(25);      % 0.4363 rad

disp('Pronto! Parametros e ganhos carregados para malha_fechada.slx.');
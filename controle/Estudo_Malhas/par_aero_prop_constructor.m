%% par_aero_gen_prop_constructor.m
% Constrói as structs par_gen, par_aero e par_prop a partir das variáveis
% já carregadas no workspace (ex.: via trim_analitico_14.m).

%% 1. Parâmetros Gerais e Inerciais (par_gen - 10 campos)
par_gen.S   = S;
par_gen.c   = c;
par_gen.b   = b;
par_gen.m   = m;
par_gen.Ixx = Jxx;
par_gen.Iyy = Jyy;
par_gen.Izz = Jzz;
par_gen.Ixz = Jxz;
par_gen.Ixy = 0;
par_gen.Iyz = 0;

%% 2. Parâmetros Aerodinâmicos (par_aero - 7 campos)
par_aero.Vref = VT0;

% Sustentação (CL)
par_aero.CL.null  = CL0;
par_aero.CL.alpha = CL_alpha;
par_aero.CL.q     = CL_q;

% Arrasto (CD)
par_aero.CD.null  = CD0;

% Momento de Arfagem (Cm)
par_aero.Cm.null  = CM0;
par_aero.Cm.alpha = CM_alpha;
par_aero.Cm.q     = CM_q;
par_aero.Cm.ce    = CM_de;

% Força Lateral (CY)
par_aero.CY.beta  = CY_beta;
par_aero.CY.p     = CY_p;
par_aero.CY.r     = CY_r;
par_aero.CY.ca    = CY_da;
par_aero.CY.cr    = CY_dr;

% Momento de Rolamento (Cl)
par_aero.Cl.beta  = CL_beta;
par_aero.Cl.p     = CL_p;
par_aero.Cl.r     = CL_r;
par_aero.Cl.ca    = CL_da;
par_aero.Cl.cr    = CL_dr;

% Momento de Guinada (Cn)
par_aero.Cn.beta  = CN_beta;
par_aero.Cn.p     = CN_p;
par_aero.Cn.r     = CN_r;
par_aero.Cn.ca    = CN_da;
par_aero.Cn.cr    = CN_dr;

%% 3. Parâmetros Propulsivos (par_prop - 6 campos)
par_prop.Fmax = T_max;
par_prop.xF   = 0;
par_prop.yF   = 0;
par_prop.zF   = 0;
par_prop.aF   = 0;
par_prop.bF   = 0;

disp('Structs par_gen, par_aero e par_prop construídas com sucesso.');
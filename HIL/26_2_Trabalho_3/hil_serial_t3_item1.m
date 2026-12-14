function dU = hil_serial_t3_item1(long_inputs, lat_inputs, pos_ne, t_sim)
% hil_serial_t3_item1 - Ponte serial PC <-> ESP32-S3 para Trabalho 3 Item 1
% (item1_HIl_with_guidance_embedded.slx — Piloto Automatico Completo Embarcado:
%  Guiagem LOS/Loiter + Controle Longitudinal e Latero-Direcional Tustin).
%
% Se seletor_controle_mnl_t3 == 1 (PA MATLAB), retorna [0;0;0;0] imediatamente
% sem abrir porta serial. Se == 2 (PA HIL ESP32-S3), faz upload dinamico dos WPs
% e da configuracao (R_accept, loiter_mode, R_loiter, Ts) na 1a chamada e opera
% em malha fechada a 50 Hz.
%
% Protocolo binario (UART @ 115200 baud, little-endian, esp32_pa_piper16.ino):
%   Upload WPs (1x)  : [0xBB 0x66] + uint8 N + N*(4 floats LE) -> ACK [0x66 0xBB N]
%   Upload CFG (1x)  : [0xCC 0x77] + float R_accept + uint8 loiter_mode + float R_loiter + float Ts
%                      -> ACK [0x77 0xCC]
%   Passo PC -> MCU  : [0xAA 0x56] + 13 floats LE = [long(5), lat(5), xN, xE, t_sim]
%   Passo MCU -> PC  : [0x56 0xAA] + 4  floats LE = [du_T, du_e, du_a, du_r]

persistent sp fail_count log_fid log_cleaner last_wp r_acc_local last_wp_reached

dU = zeros(4, 1);

sel = 1;
try
    sel = evalin('base', 'seletor_controle_mnl_t3');
catch
end

if sel ~= 2
    return; % Modo PA MATLAB: nao abre serial
end

if isempty(fail_count), fail_count = 0; end
if isempty(last_wp_reached), last_wp_reached = false; end
MAX_FAILS = 5;

if isempty(sp) || ~isvalid(sp)
    port_name = 'COM9';
    baud_rate = 115200;
    try, port_name = evalin('base', 'HIL_MCUport'); catch, end
    try, baud_rate = evalin('base', 'HIL_MCUbaud'); catch, end

    try
        sp = serialport(port_name, baud_rate, 'Timeout', 1);
    catch ME
        error('hil_serial_t3_item1:noPort', ...
            'ESP32-S3 nao encontrado em %s (%s). Verifique a porta COM e tente novamente.', ...
            port_name, ME.message);
    end
    pause(2.5); % Aguarda eventual reset DTR ao abrir porta serial
    flush(sp);
    fail_count = 0;

    % --- 1) Upload dinamico de Waypoints (protocolo HIL_MatlabBridge: 0xBB 0x66) ---
    try
        WPs_local = evalin('base', 'WPs');
    catch
        try, delete(sp); catch, end
        sp = [];
        error('hil_serial_t3_item1:noWPs', ...
            'Variavel WPs nao encontrada no base workspace. Execute preparar_t3_item1.');
    end

    N = size(WPs_local, 1);
    if N < 2 || N > 32
        try, delete(sp); catch, end
        sp = [];
        error('hil_serial_t3_item1:badN', ...
            'WPs deve ter entre 2 e 32 linhas (tem %d).', N);
    end

    wp_pkt = [uint8([187 102 N]), typecast(single(reshape(WPs_local(:, 1:4)', 1, [])), 'uint8')];
    write(sp, wp_pkt, 'uint8');
    ack_wp = read(sp, 3, 'uint8');
    if numel(ack_wp) ~= 3 || ack_wp(1) ~= 102 || ack_wp(2) ~= 187 || ack_wp(3) ~= N
        try, delete(sp); catch, end
        sp = [];
        error('hil_serial_t3_item1:wpAck', ...
            'Falha no ACK do WP_UPLOAD (recebido: %s). Verifique se esp32_pa_piper16.ino esta gravado.', ...
            mat2str(ack_wp));
    end
    fprintf('hil_serial_t3_item1: %d waypoints enviados ao ESP32-S3 com sucesso.\n', N);

    % --- 2) Upload dinamico de Configuracao (R_accept, loiter_mode, R_loiter, Ts) ---
    r_acc_local = 80;
    lmode_local = 1;
    r_loi_local = 120;
    ts_local    = 0.02;
    try, r_acc_local = evalin('base', 'R_accept');       catch, end
    try, lmode_local = evalin('base', 'loiter_mode_t3'); catch, end
    try, r_loi_local = evalin('base', 'R_loiter_t3');    catch, end
    try, ts_local    = evalin('base', 'Ts_hil');         catch, end

    cfg_pkt = [uint8([204 119]), ...
               typecast(single(r_acc_local), 'uint8'), ...
               uint8(lmode_local), ...
               typecast(single(r_loi_local), 'uint8'), ...
               typecast(single(ts_local),    'uint8')];
    write(sp, cfg_pkt, 'uint8');
    ack_cfg = read(sp, 2, 'uint8');
    if numel(ack_cfg) ~= 2 || ack_cfg(1) ~= 119 || ack_cfg(2) ~= 204
        try, delete(sp); catch, end
        sp = [];
        error('hil_serial_t3_item1:cfgAck', ...
            'Falha no ACK do CFG_UPLOAD (recebido: %s).', mat2str(ack_cfg));
    end
    fprintf('hil_serial_t3_item1: CFG enviada (R_accept=%.0f m | loiter_mode=%d | R_loiter=%.0f m | Ts=%.3f s).\n', ...
        r_acc_local, lmode_local, r_loi_local, ts_local);

    last_wp = WPs_local(end, 1:2);
    last_wp_reached = false;

    log_path = fullfile(fileparts(mfilename('fullpath')), 'hil_t3_item1_log.csv');
    log_fid  = fopen(log_path, 'w');
    if log_fid > 0
        fprintf(log_fid, 't,VT,alpha,q,theta,H,beta,p,r,phi,psi,xN,xE,du_T,du_e,du_a,du_r\n');
        log_cleaner = onCleanup(@() local_close_t3(log_fid)); %#ok<NASGU>
    end
end

% Monitora chegada ao ultimo waypoint (apenas aviso informativo no console)
xN_now = double(pos_ne(1));
xE_now = double(pos_ne(2));
if ~isempty(last_wp) && ~last_wp_reached
    if hypot(last_wp(1) - xN_now, last_wp(2) - xE_now) <= r_acc_local
        last_wp_reached = true;
        fprintf('hil_serial_t3_item1: ultimo WP alcancado em t = %.1f s (mantendo orbita ate StopTime).\n', double(t_sim));
    end
end

pkt13 = [double(long_inputs(:)); double(lat_inputs(:)); xN_now; xE_now; double(t_sim)];
if numel(pkt13) ~= 13
    error('hil_serial_t3_item1:badSize', 'Esperado 13 elementos (5+5+2+1), recebido %d.', numel(pkt13));
end

ok = false;
try
    frame = [uint8([170 86]), typecast(single(pkt13(:)'), 'uint8')]; % 0xAA 0x56
    write(sp, frame, 'uint8');
    buf = read(sp, 18, 'uint8');
    if numel(buf) == 18 && buf(1) == 86 && buf(2) == 170             % 0x56 0xAA
        dU = double(typecast(uint8(buf(3:18)), 'single')');
        ok = true;
    end
catch
    ok = false;
end

if ~ok
    fail_count = fail_count + 1;
    warning('hil_serial_t3_item1: sem resposta do ESP32-S3 (%d/%d)', fail_count, MAX_FAILS);
    if fail_count >= MAX_FAILS
        try, delete(sp); catch, end
        sp = [];
        error('hil_serial_t3_item1:lostLink', ...
            'ESP32-S3 perdeu conexao (%d falhas consecutivas). Simulacao abortada.', MAX_FAILS);
    end
    dU = zeros(4, 1);
else
    fail_count = 0;
end

if ~isempty(log_fid) && log_fid > 0
    fprintf(log_fid, '%.4f', double(t_sim));
    fprintf(log_fid, ',%.6g', pkt13(1:12));
    fprintf(log_fid, ',%.6g,%.6g,%.6g,%.6g\n', dU(1), dU(2), dU(3), dU(4));
end
end

function local_close_t3(fid)
try, fclose(fid); catch, end
end

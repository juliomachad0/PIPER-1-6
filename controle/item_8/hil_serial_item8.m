function dU = hil_serial_item8(long_inputs, lat_inputs, ref_guiagem, t_sim)
% hil_serial_item8 - Ponte serial PC <-> Arduino para o Item 8 (item8_malha_HIL.slx)
% Se seletor_controle_mnl_item8 == 1 (controle MATLAB), retorna [0;0;0;0] imediatamente
% sem abrir porta serial. Se == 2 (controle HIL), comunica com arduino_hil_piper16.ino.
%
% Protocolo binario (UART @ 115200 baud):
%   PC -> Arduino : [0xAA 0x55] + 14 floats LE = [long(5), lat(5), ref(3), t_sim]
%   Arduino -> PC : [0x55 0xAA] + 4  floats LE = [du_T, du_e, du_a, du_r]

persistent sp fail_count log_fid log_cleaner

dU = zeros(4, 1);

% Le modo selecionado no base workspace (padrao = 1: MATLAB)
sel = 1;
try
    sel = evalin('base', 'seletor_controle_mnl_item8');
catch
end

if sel ~= 2
    return; % Modo MATLAB: nao abre serial
end

if isempty(fail_count), fail_count = 0; end
MAX_FAILS = 5;

if isempty(sp) || ~isvalid(sp)
    port_name = 'COM4';
    baud_rate = 115200;
    try, port_name = evalin('base', 'HIL_MCUport'); catch, end
    try, baud_rate = evalin('base', 'HIL_MCUbaud'); catch, end

    try
        sp = serialport(port_name, baud_rate, 'Timeout', 1);
    catch ME
        error('hil_serial_item8:noPort', ...
            'Arduino nao encontrado em %s (%s). Verifique a porta COM e tente novamente.', ...
            port_name, ME.message);
    end
    pause(3); % Aguarda reset DTR do Arduino Mega
    flush(sp);
    fail_count = 0;

    log_path = fullfile(fileparts(mfilename('fullpath')), 'hil_item8_log.csv');
    log_fid  = fopen(log_path, 'w');
    if log_fid > 0
        fprintf(log_fid, 't,VT,alpha,q,theta,H,beta,p,r,phi,psi,VT_ref,H_ref,psi_ref,du_T,du_e,du_a,du_r\n');
        log_cleaner = onCleanup(@() local_close(log_fid)); %#ok<NASGU>
    end
end

pkt14 = [double(long_inputs(:)); double(lat_inputs(:)); double(ref_guiagem(:)); double(t_sim)];
if numel(pkt14) ~= 14
    error('hil_serial_item8:badSize', 'Esperado 14 elementos (5+5+3+1), recebido %d.', numel(pkt14));
end

ok = false;
try
    write(sp, uint8([170 85]), 'uint8');
    write(sp, single(pkt14(:)'), 'single');
    buf = read(sp, 18, 'uint8');
    if numel(buf) == 18 && buf(1) == 85 && buf(2) == 170
        dU = double(typecast(uint8(buf(3:18)), 'single')');
        ok = true;
    end
catch
    ok = false;
end

if ~ok
    fail_count = fail_count + 1;
    warning('hil_serial_item8: sem resposta do Arduino (%d/%d)', fail_count, MAX_FAILS);
    if fail_count >= MAX_FAILS
        try, delete(sp); catch, end
        sp = [];
        error('hil_serial_item8:lostLink', ...
            'Arduino perdeu conexao (%d falhas consecutivas). Simulacao abortada.', MAX_FAILS);
    end
    dU = zeros(4, 1);
else
    fail_count = 0;
end

if ~isempty(log_fid) && log_fid > 0
    fprintf(log_fid, '%.4f', t_sim);
    fprintf(log_fid, ',%.6g', pkt14(1:13));
    fprintf(log_fid, ',%.6g,%.6g,%.6g,%.6g\n', dU(1), dU(2), dU(3), dU(4));
end
end

function local_close(fid)
try, fclose(fid); catch, end
end

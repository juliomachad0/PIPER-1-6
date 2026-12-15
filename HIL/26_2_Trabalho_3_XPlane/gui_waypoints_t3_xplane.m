function gui_waypoints_t3_xplane()
%% gui_waypoints_t3_xplane - Interface visual de Waypoints para Trabalho 3 Item 2 (X-Plane)
% Permite escolher/clicar waypoints, alternar entre PA MATLAB (1) e PA HIL ESP32-S3 (2)
% via Select_CTRL_T3_XP, escolher Modo Loiter (0 ou 1), simular GuidancePA_HIL_XPlane.slx,
% pausar o X-Plane ao final e plotar/salvar/comparar os resultados.

    global GlobalSocket;
    import XPlaneConnect.*;

    xpDir = fileparts(mfilename('fullpath'));

    if ~evalin('base', 'exist(''K_ari'', ''var'') && exist(''Select_CTRL_T3_XP'', ''var'')')
        evalin('base', 'preparar_t3_xplane;');
    end

    H0         = evalin('base', 'H0');
    VT0        = evalin('base', 'VT0');
    port_ini   = 'COM9';
    sel_ini    = 1;
    loiter_ini = 1;
    r_acc_ini  = 80;
    r_loi_ini  = 150;
    tsim_ini   = 200;
    missao_ini = 1;
    try, port_ini   = evalin('base', 'HIL_MCUport');       catch, end
    try, sel_ini    = evalin('base', 'Select_CTRL_T3_XP'); catch, end
    try, loiter_ini = evalin('base', 'loiter_mode_t3');    catch, end
    try, r_acc_ini  = evalin('base', 'R_accept');          catch, end
    try, r_loi_ini  = evalin('base', 'R_loiter_t3');       catch, end
    try, tsim_ini   = evalin('base', 'T_sim_xp');          catch, end
    try, missao_ini = evalin('base', 'missao_t3');         catch, end

    wp_data = getPresetMissionXP(missao_ini, H0, VT0);

    %% ========== Janela Principal ==========
    fig = uifigure('Name', 'Trabalho 3 Item 2 (X-Plane) - Waypoints PA MATLAB vs HIL ESP32-S3', ...
        'Position', [80 60 1080 710], ...
        'Color', [0.95 0.95 0.95]);

    ax = uiaxes(fig, 'Position', [20 20 620 665]);
    ax.XLabel.String = 'Leste x_E (m)';
    ax.YLabel.String = 'Norte x_N (m)';
    ax.XGrid = 'on'; ax.YGrid = 'on'; ax.Box = 'on'; ax.FontSize = 11;
    hold(ax, 'on');
    ax.ButtonDownFcn = @mapClick;

    px = 660; pw = 400;

    uilabel(fig, 'Position', [px 665 pw 28], ...
        'Text', 'Missao X-Plane (T3 Item 2)', ...
        'FontSize', 15, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    uilabel(fig, 'Position', [px 632 110 22], 'Text', 'Missao Preset:', 'FontSize', 11);
    ddMission = uidropdown(fig, 'Position', [px+115 630 285 26], ...
        'Items', {'Missao 1 - 6 WPs (Alt/Vel variaveis)', ...
                  'Missao 2 - 6 WPs (Alt/Vel constantes)', ...
                  'Missao 3 - Triangulo Estendido 3D (4 WPs)'}, ...
        'ItemsData', [1, 2, 3], 'Value', missao_ini, ...
        'ValueChangedFcn', @onMissionChanged);

    tbl = uitable(fig, 'Position', [px 430 pw 192], ...
        'ColumnName', {'#', 'Norte (m)', 'Leste (m)', 'Alt (m)', 'Vel (m/s)'}, ...
        'ColumnWidth', {30, 82, 82, 78, 78}, ...
        'ColumnEditable', [false true true true true], ...
        'CellEditCallback', @tableEdited);

    uibutton(fig, 'Position', [px 392 195 30], 'Text', 'Remover Ultimo', 'ButtonPushedFcn', @removeLastWP);
    uibutton(fig, 'Position', [px+205 392 195 30], 'Text', 'Limpar Tudo', 'ButtonPushedFcn', @clearWPs);

    y = 352;
    uilabel(fig, 'Position', [px y 90 22], 'Text', 'Alt prox WP:', 'FontSize', 10.5);
    fldAlt = uieditfield(fig, 'numeric', 'Position', [px+92 y 68 22], 'Value', H0, 'Limits', [20 1000]);
    uilabel(fig, 'Position', [px+164 y 22 22], 'Text', 'm', 'FontSize', 10);

    uilabel(fig, 'Position', [px+205 y 90 22], 'Text', 'Vel prox WP:', 'FontSize', 10.5);
    fldVel = uieditfield(fig, 'numeric', 'Position', [px+298 y 68 22], 'Value', VT0, 'Limits', [10 25]);
    uilabel(fig, 'Position', [px+370 y 30 22], 'Text', 'm/s', 'FontSize', 10);

    y = y - 32;
    uilabel(fig, 'Position', [px y 90 22], 'Text', 'R_accept:', 'FontSize', 10.5);
    fldRacc = uieditfield(fig, 'numeric', 'Position', [px+92 y 68 22], 'Value', r_acc_ini, 'Limits', [20 500], ...
        'ValueChangedFcn', @(~,~) updateMap());
    uilabel(fig, 'Position', [px+164 y 22 22], 'Text', 'm', 'FontSize', 10);

    uilabel(fig, 'Position', [px+205 y 90 22], 'Text', 'R_loiter:', 'FontSize', 10.5);
    fldRloi = uieditfield(fig, 'numeric', 'Position', [px+298 y 68 22], 'Value', r_loi_ini, 'Limits', [60 500], ...
        'ValueChangedFcn', @(~,~) updateMap());
    uilabel(fig, 'Position', [px+370 y 30 22], 'Text', 'm', 'FontSize', 10);

    y = y - 32;
    uilabel(fig, 'Position', [px y 115 22], 'Text', 'Tempo simulacao:', 'FontSize', 10.5);
    fldStop = uieditfield(fig, 'numeric', 'Position', [px+120 y 70 22], 'Value', tsim_ini, 'Limits', [20 2000]);
    uilabel(fig, 'Position', [px+195 y 22 22], 'Text', 's', 'FontSize', 10);

    uilabel(fig, 'Position', [px+225 y 65 22], 'Text', 'Porta COM:', 'FontSize', 10.5);
    fldPort = uieditfield(fig, 'text', 'Position', [px+298 y 95 22], 'Value', port_ini);

    y = y - 36;
    uilabel(fig, 'Position', [px y 110 22], 'Text', 'Modo PA:', 'FontSize', 11, 'FontWeight', 'bold');
    ddPA = uidropdown(fig, 'Position', [px+115 y-2 285 26], ...
        'Items', {'1 - PA Completo MATLAB (X-Plane)', '2 - PA Completo HIL ESP32-S3 (X-Plane)'}, ...
        'ItemsData', [1, 2], 'Value', sel_ini);

    y = y - 36;
    uilabel(fig, 'Position', [px y 110 22], 'Text', 'Modo Loiter:', 'FontSize', 11, 'FontWeight', 'bold');
    ddLoiter = uidropdown(fig, 'Position', [px+115 y-2 285 26], ...
        'Items', {'0 - LOS Unwrap + Rate Limiter (+/-6 deg/s)', '1 - Orbita Circular Campo Vetorial'}, ...
        'ItemsData', [0, 1], 'Value', loiter_ini, ...
        'ValueChangedFcn', @(~,~) updateMap());

    uibutton(fig, 'Position', [px 145 pw 46], ...
        'Text', 'SIMULAR NO X-PLANE', ...
        'FontSize', 15, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.15 0.55 0.25], 'FontColor', 'white', ...
        'ButtonPushedFcn', @runSimulation);

    uibutton(fig, 'Position', [px 102 pw 34], ...
        'Text', 'COMPARAR MATLAB vs HIL (X-Plane)', ...
        'FontSize', 12, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.20 0.40 0.70], 'FontColor', 'white', ...
        'ButtonPushedFcn', @runCompare);

    lblStatus = uilabel(fig, 'Position', [px 50 pw 45], ...
        'Text', 'X-Plane pronto. Escolha a missao/modo e clique SIMULAR NO X-PLANE.', ...
        'FontSize', 10, 'WordWrap', 'on', 'FontColor', [0.25 0.25 0.25]);

    uilabel(fig, 'Position', [px 15 pw 32], ...
        'Text', 'Modelo: GuidancePA_HIL_XPlane.slx | Seletor: Select_CTRL_T3_XP | WPs enviados ao ESP32-S3 via Serial.', ...
        'FontSize', 9, 'WordWrap', 'on', 'FontColor', [0.45 0.45 0.45]);

    updateTable();
    updateMap();

    %% ==================== CALLBACKS ====================
    function onMissionChanged(~, ~)
        wp_data = getPresetMissionXP(ddMission.Value, H0, VT0);
        updateTable();
        updateMap();
        lblStatus.Text = sprintf('Preset Missao %d carregado (%d waypoints).', ddMission.Value, size(wp_data,1));
        lblStatus.FontColor = [0.25 0.25 0.25];
    end

    function mapClick(~, event)
        pt = event.IntersectionPoint;
        wp_data(end+1, :) = [pt(2), pt(1), fldAlt.Value, fldVel.Value];
        updateTable();
        updateMap();
        lblStatus.Text = sprintf('WP%d adicionado: N=%.0f  E=%.0f  Alt=%.0f  V=%.0f', ...
            size(wp_data,1), pt(2), pt(1), fldAlt.Value, fldVel.Value);
    end

    function removeLastWP(~, ~)
        if size(wp_data, 1) > 1
            wp_data(end, :) = [];
            updateTable();
            updateMap();
        end
    end

    function clearWPs(~, ~)
        wp_data = [0, 0, H0, VT0];
        updateTable();
        updateMap();
    end

    function tableEdited(~, event)
        row = event.Indices(1); col = event.Indices(2);
        if col >= 2 && col <= 5
            wp_data(row, col-1) = event.NewData;
            updateMap();
        end
    end

    function updateTable()
        n = size(wp_data, 1);
        tbl.Data = [num2cell((1:n)'), num2cell(wp_data)];
    end

    function updateMap(xN_traj, xE_traj, cor_traj)
        cla(ax); hold(ax, 'on');
        n = size(wp_data, 1);
        R = fldRacc.Value;
        th_c = linspace(0, 2*pi, 100);

        if n > 1
            plot(ax, wp_data(:,2), wp_data(:,1), 'k--', 'LineWidth', 1.0);
        end
        for i = 1:n
            plot(ax, wp_data(i,2) + R*cos(th_c), wp_data(i,1) + R*sin(th_c), 'r:', 'LineWidth', 0.9);
            plot(ax, wp_data(i,2), wp_data(i,1), 'rs', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
            text(ax, wp_data(i,2) + 18, wp_data(i,1) + 18, ...
                sprintf('WP%d (%.0fm)', i, wp_data(i,3)), 'FontSize', 8.5, 'FontWeight', 'bold', 'Color', [0.75 0 0]);
        end
        if ddLoiter.Value == 1 && n >= 2
            Rl = fldRloi.Value;
            plot(ax, wp_data(end,2) + Rl*cos(th_c), wp_data(end,1) + Rl*sin(th_c), 'g--', 'LineWidth', 1.2);
        end
        plot(ax, 0, 0, 'go', 'MarkerSize', 10, 'MarkerFaceColor', 'g');

        if nargin >= 2 && ~isempty(xN_traj)
            if nargin < 3, cor_traj = 'b'; end
            plot(ax, xE_traj, xN_traj, cor_traj, 'LineWidth', 2.0);
        end

        if n > 1
            m = max([R*2, fldRloi.Value + 40, 150]);
            ax.XLim = [min(wp_data(:,2)) - m, max(wp_data(:,2)) + m];
            ax.YLim = [min(wp_data(:,1)) - m, max(wp_data(:,1)) + m];
        else
            ax.XLim = [-250 250]; ax.YLim = [-250 250];
        end
        axis(ax, 'equal');
        ax.Title.String = sprintf('Mapa X-Plane (%d waypoints) — Clique para adicionar', n);
        ax.ButtonDownFcn = @mapClick;
        hold(ax, 'off');
    end

    function runSimulation(~, ~)
        if size(wp_data, 1) < 2 || size(wp_data, 1) > 32
            lblStatus.Text = 'Use entre 2 e 32 waypoints.';
            lblStatus.FontColor = [0.8 0 0];
            return;
        end

        sel_mode = ddPA.Value;
        if sel_mode == 2
            lblStatus.Text = sprintf('Enviando %d WPs ao ESP32-S3 (%s) e simulando no X-Plane...', size(wp_data,1), fldPort.Value);
        else
            lblStatus.Text = 'Simulando PA MATLAB em GuidancePA_HIL_XPlane.slx...';
        end
        lblStatus.FontColor = [0 0 0.65]; drawnow;

        try
            % Limpa porta serial para forcar novo WP_UPLOAD + CFG_UPLOAD
            try, evalin('base', 'clear hil_serial_t3_item1'); catch, end
            try
                sp_tmp = serialportfind;
                if ~isempty(sp_tmp), delete(sp_tmp); end
            catch
            end

            % Publica variaveis no base workspace
            assignin('base', 'Select_CTRL_T3_XP',          sel_mode);
            assignin('base', 'seletor_controle_mnl_t3',    sel_mode);
            assignin('base', 'seletor_controle_mnl_item8', sel_mode);
            assignin('base', 'missao_t3',                  ddMission.Value);
            assignin('base', 'loiter_mode_t3',             ddLoiter.Value);
            assignin('base', 'R_accept',                   fldRacc.Value);
            assignin('base', 'R_loiter_t3',                fldRloi.Value);
            assignin('base', 'T_sim_xp',                   fldStop.Value);
            assignin('base', 't3_xplane_262',              fldStop.Value);
            assignin('base', 'HIL_MCUport',                strtrim(fldPort.Value));
            assignin('base', 'WPs',                        wp_data);

            mdlName = 'GuidancePA_HIL_XPlane';
            mdlPath = fullfile(xpDir, [mdlName '.slx']);
            load_system(mdlPath);
            set_param(mdlName, 'StopTime', 't3_xplane_262');

            out = sim(mdlName);
            assignin('base', 'out', out);

            % Pausa simulacao no X-Plane ao encerrar (igual gui_waypoints_HIL_MB.m)
            try
                if isempty(GlobalSocket)
                    GlobalSocket = openUDP('127.0.0.1', 49009);
                end
                pauseSim(1, GlobalSocket);
                fprintf('X-Plane: Simulacao pausada.\n');
            catch ME_xp
                warning('Nao foi possivel pausar o X-Plane automaticamente: %s', ME_xp.message);
            end

            % Sobrepoe trajetoria no mapa da GUI
            try
                if isa(out.XplaneSimulationData, 'timeseries')
                    XP = double(squeeze(out.XplaneSimulationData.Data));
                else
                    XP = double(squeeze(out.XplaneSimulationData.signals.values));
                end
                cor_tr = 'b'; if sel_mode == 2, cor_tr = 'm'; end
                updateMap(XP(:, 9), XP(:, 10), cor_tr);
            catch
            end

            evalin('base', 'plotar_e_salvar_t3_xplane;');

            if sel_mode == 2
                lblStatus.Text = 'Simulacao HIL (ESP32-S3) no X-Plane concluida e salva!';
            else
                lblStatus.Text = 'Simulacao PA MATLAB no X-Plane concluida e salva!';
            end
            lblStatus.FontColor = [0 0.5 0];
        catch ME
            lblStatus.Text = sprintf('Erro: %s', ME.message);
            lblStatus.FontColor = [0.8 0 0];
            fprintf('Erro na simulacao X-Plane:\n%s\n', getReport(ME));
        end
    end

    function runCompare(~, ~)
        try
            assignin('base', 'missao_t3',      ddMission.Value);
            assignin('base', 'loiter_mode_t3', ddLoiter.Value);
            evalin('base', 'comparar_t3_xplane_manual;');
            lblStatus.Text = 'Comparacao X-Plane (PA MATLAB vs PA HIL) gerada com sucesso!';
            lblStatus.FontColor = [0 0.45 0.2];
        catch ME
            lblStatus.Text = sprintf('Aviso: %s', ME.message);
            lblStatus.FontColor = [0.8 0 0];
        end
    end
end

function WPs = getPresetMissionXP(id, H0, VT0)
    switch id
        case 1
            WPs = [
                  0,    0,  H0,      VT0;
                300,    0,  H0 - 15, VT0;
                500,  100,  H0 + 10, VT0 + 2;
                500,  400,  H0,      VT0;
                300,  500,  H0,      VT0;
                  0,  500,  H0,      VT0;
            ];
        case 2
            WPs = [
                  0,    0,  H0,  VT0;
                300,    0,  H0,  VT0;
                500,  100,  H0,  VT0;
                500,  400,  H0,  VT0;
                300,  500,  H0,  VT0;
                  0,  500,  H0,  VT0;
            ];
        otherwise
            WPs = [
                  0,    0,  H0,      VT0;
                700,    0,  H0 + 25, VT0 + 1;
                350,  600,  H0 - 15, VT0;
                  0,    0,  H0,      VT0;
            ];
    end
end

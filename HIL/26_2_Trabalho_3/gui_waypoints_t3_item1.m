function gui_waypoints_t3_item1()
%% gui_waypoints_t3_item1 - Interface visual de Waypoints para o Trabalho 3 Item 1
% Permite escolher/clicar waypoints, selecionar Modo PA (1=MATLAB | 2=HIL ESP32-S3),
% selecionar Modo Loiter (0=LOS+RL | 1=Orbita Circular Campo Vetorial), simular
% diretamente item1_HIl_with_guidance_embedded.slx e plotar/comparar os resultados.
%
% Uso:
%   preparar_t3_item1;
%   gui_waypoints_t3_item1;

    t3Dir   = fileparts(mfilename('fullpath'));
    rootDir = fileparts(fileparts(t3Dir));

    addpath(fullfile(rootDir, 'modelos', 'Não Linear'));
    addpath(fullfile(rootDir, 'controle', 'Estudo_Malhas_1-6'));
    addpath(fullfile(rootDir, 'controle', 'item_8'));
    addpath(t3Dir);

    if ~evalin('base', 'exist(''K_ari'', ''var'') && exist(''par_aero'', ''var'')')
        evalin('base', 'preparar_t3_item1;');
    end

    H0   = evalin('base', 'H0');
    VT0  = evalin('base', 'VT0');
    port_ini   = 'COM9';
    sel_ini    = 1;
    loiter_ini = 1;
    r_acc_ini  = 80;
    r_loi_ini  = 150;
    tsim_ini   = 260;
    missao_ini = 1;
    try, port_ini   = evalin('base', 'HIL_MCUport');             catch, end
    try, sel_ini    = evalin('base', 'seletor_controle_mnl_t3'); catch, end
    try, loiter_ini = evalin('base', 'loiter_mode_t3');          catch, end
    try, r_acc_ini  = evalin('base', 'R_accept');                catch, end
    try, r_loi_ini  = evalin('base', 'R_loiter_t3');             catch, end
    try, tsim_ini   = evalin('base', 'T_sim_t3');                catch, end
    try, missao_ini = evalin('base', 'missao_t3');               catch, end

    wp_data = getPresetMission(missao_ini, H0, VT0);

    %% ========== Janela Principal ==========
    fig = uifigure('Name', 'Trabalho 3 Item 1 - Waypoints PA Completo (MATLAB vs HIL ESP32-S3)', ...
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
        'Text', 'Missao e Configuracao (T3 Item 1)', ...
        'FontSize', 15, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    % Seletor de Missao Pre-definida
    uilabel(fig, 'Position', [px 632 110 22], 'Text', 'Missao Preset:', 'FontSize', 11);
    ddMission = uidropdown(fig, 'Position', [px+115 630 285 26], ...
        'Items', {'Conjunto 1 - 6 WPs (Alt/Vel variaveis)', ...
                  'Conjunto 2 - 6 WPs (Alt/Vel constantes)', ...
                  'Missao 3 - Triangulo Estendido 3D'}, ...
        'ItemsData', [1, 2, 3], 'Value', missao_ini, ...
        'ValueChangedFcn', @onMissionChanged);

    % Tabela de Waypoints
    tbl = uitable(fig, 'Position', [px 430 pw 192], ...
        'ColumnName', {'#', 'Norte (m)', 'Leste (m)', 'Alt (m)', 'Vel (m/s)'}, ...
        'ColumnWidth', {30, 82, 82, 78, 78}, ...
        'ColumnEditable', [false true true true true], ...
        'CellEditCallback', @tableEdited);

    uibutton(fig, 'Position', [px 392 195 30], 'Text', 'Remover Ultimo', 'ButtonPushedFcn', @removeLastWP);
    uibutton(fig, 'Position', [px+205 392 195 30], 'Text', 'Limpar Tudo', 'ButtonPushedFcn', @clearWPs);

    % Controles do Proximo WP e Parametros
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
        'Items', {'1 - PA Completo MATLAB (MNL)', '2 - PA Completo HIL ESP32-S3 (Serial)'}, ...
        'ItemsData', [1, 2], 'Value', sel_ini);

    y = y - 36;
    uilabel(fig, 'Position', [px y 110 22], 'Text', 'Modo Loiter:', 'FontSize', 11, 'FontWeight', 'bold');
    ddLoiter = uidropdown(fig, 'Position', [px+115 y-2 285 26], ...
        'Items', {'0 - LOS Unwrap + Rate Limiter (+/-6 deg/s)', '1 - Orbita Circular Campo Vetorial'}, ...
        'ItemsData', [0, 1], 'Value', loiter_ini, ...
        'ValueChangedFcn', @(~,~) updateMap());

    % Botoes de Acao
    uibutton(fig, 'Position', [px 145 pw 46], ...
        'Text', 'SIMULAR (T3 ITEM 1)', ...
        'FontSize', 15, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.15 0.55 0.25], 'FontColor', 'white', ...
        'ButtonPushedFcn', @runSimulation);

    uibutton(fig, 'Position', [px 102 pw 34], ...
        'Text', 'COMPARAR MATLAB vs HIL (Salvos)', ...
        'FontSize', 12, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.20 0.40 0.70], 'FontColor', 'white', ...
        'ButtonPushedFcn', @runCompare);

    lblStatus = uilabel(fig, 'Position', [px 50 pw 45], ...
        'Text', 'Pronto. Clique no mapa para adicionar WPs ou escolha um preset e clique SIMULAR.', ...
        'FontSize', 10, 'WordWrap', 'on', 'FontColor', [0.25 0.25 0.25]);

    uilabel(fig, 'Position', [px 15 pw 32], ...
        'Text', 'ARI ativo (K_ari = -0.3716, C_psi = 0.15). WPs sao enviados ao ESP32-S3 automaticamente via Serial.', ...
        'FontSize', 9, 'WordWrap', 'on', 'FontColor', [0.45 0.45 0.45]);

    updateTable();
    updateMap();

    %% ==================== CALLBACKS ====================
    function onMissionChanged(~, ~)
        wp_data = getPresetMission(ddMission.Value, H0, VT0);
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
            lblStatus.Text = 'Ultimo waypoint removido.';
        else
            lblStatus.Text = 'WP1 (origem) e fixo e nao pode ser removido.';
        end
    end

    function clearWPs(~, ~)
        wp_data = [0, 0, H0, VT0];
        updateTable();
        updateMap();
        lblStatus.Text = 'Waypoints limpos. Apenas WP1 na origem.';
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
        ax.Title.String = sprintf('Mapa de Waypoints (%d pontos) — Clique para adicionar', n);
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
            lblStatus.Text = sprintf('Enviando %d WPs ao ESP32-S3 (%s) e simulando HIL...', size(wp_data,1), fldPort.Value);
        else
            lblStatus.Text = 'Simulando PA Completo MATLAB em item1_HIl_with_guidance_embedded.slx...';
        end
        lblStatus.FontColor = [0 0 0.65]; drawnow;

        try
            % Limpa porta serial antiga para garantir novo WP_UPLOAD + CFG_UPLOAD
            try, evalin('base', 'clear hil_serial_t3_item1'); catch, end
            try
                sp_tmp = serialportfind;
                if ~isempty(sp_tmp), delete(sp_tmp); end
            catch
            end

            % Publica configuracoes escolhidas na GUI no base workspace
            assignin('base', 'seletor_controle_mnl_t3',    sel_mode);
            assignin('base', 'seletor_controle_mnl_item8', sel_mode);
            assignin('base', 'missao_t3',                  ddMission.Value);
            assignin('base', 'loiter_mode_t3',             ddLoiter.Value);
            assignin('base', 'R_accept',                   fldRacc.Value);
            assignin('base', 'R_loiter_t3',                fldRloi.Value);
            assignin('base', 'T_sim_t3',                   fldStop.Value);
            assignin('base', 'HIL_MCUport',                strtrim(fldPort.Value));
            assignin('base', 'WPs',                        wp_data);

            mdlPath = fullfile(t3Dir, 'item1_HIl_with_guidance_embedded.slx');
            load_system(mdlPath);
            out = sim('item1_HIl_with_guidance_embedded', 'StopTime', num2str(fldStop.Value));
            assignin('base', 'out', out);

            % Extrai xN e xE para sobrepor no mapa da GUI
            if isprop(out, 'xN_item_7') || isfield(out, 'xN_item_7')
                xN_v = extrairVec(out.xN_item_7);
                xE_v = extrairVec(out.xE_item_7);
            else
                xN_v = extrairVec(out.xN);
                xE_v = extrairVec(out.xE);
            end
            cor_tr = 'b'; if sel_mode == 2, cor_tr = 'm'; end
            updateMap(xN_v, xE_v, cor_tr);

            evalin('base', 'plotar_e_salvar_t3_item1;');

            if sel_mode == 2
                lblStatus.Text = 'Simulacao HIL (ESP32-S3) concluida e salva!';
            else
                lblStatus.Text = 'Simulacao PA MATLAB concluida e salva!';
            end
            lblStatus.FontColor = [0 0.5 0];
        catch ME
            lblStatus.Text = sprintf('Erro: %s', ME.message);
            lblStatus.FontColor = [0.8 0 0];
            fprintf('Erro na simulacao T3 Item 1:\n%s\n', getReport(ME));
        end
    end

    function runCompare(~, ~)
        try
            assignin('base', 'missao_t3',      ddMission.Value);
            assignin('base', 'loiter_mode_t3', ddLoiter.Value);
            evalin('base', 'comparar_t3_item1_manual;');
            lblStatus.Text = 'Comparacao PA MATLAB vs PA HIL gerada com sucesso!';
            lblStatus.FontColor = [0 0.45 0.2];
        catch ME
            lblStatus.Text = sprintf('Aviso: %s', ME.message);
            lblStatus.FontColor = [0.8 0 0];
        end
    end
end

function WPs = getPresetMission(id, H0, VT0)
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

function v = extrairVec(sig)
    if isa(sig, 'timeseries')
        v = squeeze(sig.Data);
    elseif isstruct(sig) && isfield(sig, 'signals')
        v = squeeze(sig.signals.values);
    else
        v = squeeze(sig);
    end
    v = double(v(:));
end

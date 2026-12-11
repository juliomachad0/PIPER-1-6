function gui_waypoints_item9()
%% gui_waypoints_item9 - Interface visual de Waypoints para o Item 9 (Piper 1/6 atualizado)
% Permite clicar no mapa para posicionar waypoints, definir altitude/velocidade,
% simular diretamente NL_guidance_trabalho2_Item9.slx com os parametros e ganhos
% atualizados do Piper 1/6 (Estudo_Malhas_1-6) e gerar os graficos via plotar_item9.
%
% Uso:
%   >> gui_waypoints_item9

    %% ========== Inicializacao automatica (Piper 1/6 atualizado) ==========
    item9Dir = fileparts(mfilename('fullpath'));
    rootDir  = fileparts(fileparts(item9Dir));

    addpath(fullfile(rootDir, 'modelos', 'Não Linear'));
    addpath(fullfile(rootDir, 'controle', 'Estudo_Malhas_1-6'));
    addpath(item9Dir);

    % Se ainda nao rodou preparar_item9 no base workspace, carrega agora
    if ~evalin('base', 'exist(''C_psi'', ''var'') && exist(''par_aero'', ''var'')')
        evalin('base', 'preparar_item9;');
    end

    par_aero  = evalin('base', 'par_aero');
    par_prop  = evalin('base', 'par_prop');
    par_gen   = evalin('base', 'par_gen');
    Xe        = evalin('base', 'Xe');
    Ue        = evalin('base', 'Ue');
    theta0    = evalin('base', 'theta0');
    H0        = evalin('base', 'H0');
    VT0       = evalin('base', 'VT0');
    C_alt     = evalin('base', 'C_alt');
    C_theta   = evalin('base', 'C_theta');
    C_vel     = evalin('base', 'C_vel');
    C_phi     = evalin('base', 'C_phi');
    C_psi     = evalin('base', 'C_psi');
    Kq        = evalin('base', 'Kq');
    Kp_sas    = evalin('base', 'Kp_sas');
    Kr        = evalin('base', 'Kr');
    lim_sup   = evalin('base', 'lim_sup');

    %% ========== Waypoints iniciais (curva suave em U/retangulo) ==========
    wp_data = [
          0,    0, H0,      VT0;
        300,    0, H0,      VT0;
        500,  100, H0 + 10, VT0 + 2;
        500,  400, H0 + 10, VT0 + 2;
        300,  500, H0,      VT0;
          0,  500, H0,      VT0;
    ];

    %% ========== Criar Figura ==========
    fig = uifigure('Name', 'Waypoints Item 9 - Piper J-3 Cub 1/6 (Atualizado)', ...
        'Position', [100 100 1000 650], ...
        'Color', [0.95 0.95 0.95]);

    %% ========== Mapa 2D (UIAxes) ==========
    ax = uiaxes(fig, 'Position', [20 20 580 600]);
    ax.XLabel.String = 'Leste (m)';
    ax.YLabel.String = 'Norte (m)';
    ax.Title.String  = 'Clique para adicionar waypoints';
    ax.XGrid = 'on';
    ax.YGrid = 'on';
    ax.Box = 'on';
    ax.FontSize = 11;
    hold(ax, 'on');
    ax.ButtonDownFcn = @mapClick;

    %% ========== Painel Lateral ==========
    panelX = 620;
    panelW = 360;

    uilabel(fig, 'Position', [panelX 600 panelW 30], ...
        'Text', 'Waypoints (Piper 1/6)', ...
        'FontSize', 16, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center');

    tbl = uitable(fig, 'Position', [panelX 360 panelW 235], ...
        'ColumnName', {'#', 'Norte (m)', 'Leste (m)', 'Alt (m)', 'Vel (m/s)'}, ...
        'ColumnWidth', {30, 75, 75, 70, 70}, ...
        'ColumnEditable', [false true true true true], ...
        'CellEditCallback', @tableEdited);

    uibutton(fig, 'Position', [panelX 320 170 30], ...
        'Text', 'Remover Ultimo', ...
        'ButtonPushedFcn', @removeLastWP);

    uibutton(fig, 'Position', [panelX+180 320 170 30], ...
        'Text', 'Limpar Tudo', ...
        'ButtonPushedFcn', @clearWPs);

    yPos = 270;
    uilabel(fig, 'Position', [panelX yPos 160 22], 'Text', 'Altitude do proximo WP:', 'FontSize', 11);
    fldAlt = uieditfield(fig, 'numeric', 'Position', [panelX+170 yPos 80 22], 'Value', H0, 'Limits', [0 1000]);
    uilabel(fig, 'Position', [panelX+255 yPos 30 22], 'Text', 'm');

    yPos = yPos - 35;
    uilabel(fig, 'Position', [panelX yPos 160 22], 'Text', 'Velocidade do proximo WP:', 'FontSize', 11);
    fldVel = uieditfield(fig, 'numeric', 'Position', [panelX+170 yPos 80 22], 'Value', VT0, 'Limits', [8 30]);
    uilabel(fig, 'Position', [panelX+255 yPos 30 22], 'Text', 'm/s');

    yPos = yPos - 35;
    uilabel(fig, 'Position', [panelX yPos 160 22], 'Text', 'Raio de aceitacao:', 'FontSize', 11);
    fldRaccept = uieditfield(fig, 'numeric', 'Position', [panelX+170 yPos 80 22], 'Value', 80, 'Limits', [10 500]);
    uilabel(fig, 'Position', [panelX+255 yPos 30 22], 'Text', 'm');

    yPos = yPos - 35;
    uilabel(fig, 'Position', [panelX yPos 160 22], 'Text', 'Tempo de simulacao:', 'FontSize', 11);
    fldStopTime = uieditfield(fig, 'numeric', 'Position', [panelX+170 yPos 80 22], 'Value', 180, 'Limits', [10 5000]);
    uilabel(fig, 'Position', [panelX+255 yPos 30 22], 'Text', 's');

    uibutton(fig, 'Position', [panelX 100 panelW 50], ...
        'Text', 'SIMULAR (ITEM 9)', ...
        'FontSize', 15, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.2 0.6 0.2], ...
        'FontColor', 'white', ...
        'ButtonPushedFcn', @runSimulation);

    lblStatus = uilabel(fig, 'Position', [panelX 55 panelW 40], ...
        'Text', 'Pronto. Clique no mapa para adicionar waypoints.', ...
        'FontSize', 10, 'WordWrap', 'on', 'FontColor', [0.3 0.3 0.3]);

    uilabel(fig, 'Position', [panelX 15 panelW 40], ...
        'Text', 'WP1 e fixo na origem (0, 0, H0, VT0). A guiagem inicia mirando WP2.', ...
        'FontSize', 9, 'WordWrap', 'on', 'FontColor', [0.5 0.5 0.5]);

    updateTable();
    updateMap();

    %% ==================== CALLBACKS ====================
    function mapClick(~, event)
        pt = event.IntersectionPoint;
        leste = pt(1);
        norte = pt(2);
        wp_data(end+1, :) = [norte, leste, fldAlt.Value, fldVel.Value];
        updateTable();
        updateMap();
        lblStatus.Text = sprintf('WP%d adicionado: N=%.0f  E=%.0f  Alt=%.0f  V=%.0f', ...
            size(wp_data, 1), norte, leste, fldAlt.Value, fldVel.Value);
    end

    function removeLastWP(~, ~)
        if size(wp_data, 1) > 1
            wp_data(end, :) = [];
            updateTable();
            updateMap();
            lblStatus.Text = 'Ultimo waypoint removido.';
        else
            lblStatus.Text = 'WP1 e fixo e nao pode ser removido.';
        end
    end

    function clearWPs(~, ~)
        wp_data = [0, 0, H0, VT0];
        updateTable();
        updateMap();
        lblStatus.Text = 'Waypoints resetados. Apenas WP1 (origem).';
    end

    function tableEdited(~, event)
        row = event.Indices(1);
        col = event.Indices(2);
        if col >= 2 && col <= 5
            wp_data(row, col-1) = event.NewData;
            updateMap();
        end
    end

    function updateTable()
        n = size(wp_data, 1);
        tbl.Data = [num2cell((1:n)'), num2cell(wp_data)];
    end

    function updateMap(xN_traj, xE_traj)
        cla(ax);
        hold(ax, 'on');
        n = size(wp_data, 1);
        R = fldRaccept.Value;
        th_c = linspace(0, 2*pi, 100);

        if n > 1
            plot(ax, wp_data(:,2), wp_data(:,1), '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
        end
        for i = 1:n
            plot(ax, wp_data(i,2) + R*cos(th_c), wp_data(i,1) + R*sin(th_c), 'r--', 'LineWidth', 0.5);
            plot(ax, wp_data(i,2), wp_data(i,1), 'rs', 'MarkerSize', 9, 'MarkerFaceColor', 'r');
            text(ax, wp_data(i,2) + R*0.25, wp_data(i,1) + R*0.25, ...
                sprintf('WP%d\n%.0fm', i, wp_data(i,3)), 'FontSize', 9, 'FontWeight', 'bold', 'Color', 'r');
        end
        plot(ax, 0, 0, 'go', 'MarkerSize', 11, 'MarkerFaceColor', 'g');

        if nargin == 2 && ~isempty(xN_traj)
            plot(ax, xE_traj, xN_traj, 'b-', 'LineWidth', 2.0);
        end

        if n > 1
            margem = max(R * 2, 100);
            ax.XLim = [min(wp_data(:,2)) - margem, max(wp_data(:,2)) + margem];
            ax.YLim = [min(wp_data(:,1)) - margem, max(wp_data(:,1)) + margem];
        else
            ax.XLim = [-200 200];
            ax.YLim = [-200 200];
        end
        ax.XLabel.String = 'Leste (m)';
        ax.YLabel.String = 'Norte (m)';
        ax.Title.String  = sprintf('Mapa de Waypoints (%d pontos)', n);
        ax.ButtonDownFcn = @mapClick;
        hold(ax, 'off');
    end

    function runSimulation(~, ~)
        if size(wp_data, 1) < 2
            lblStatus.Text = 'Adicione pelo menos 2 waypoints para simular.';
            lblStatus.FontColor = [0.8 0 0];
            return;
        end

        lblStatus.Text = 'Simulando NL_guidance_trabalho2_Item9.slx...';
        lblStatus.FontColor = [0 0 0.6];
        drawnow;

        try
            R_accept_val = fldRaccept.Value;
            t_stop       = fldStopTime.Value;

            % Interpola trechos com variacao de altitude > 25 m para suavizar subida/descida
            max_dalt = 25;
            wp_interp = wp_data(1, :);
            for i = 2:size(wp_data, 1)
                dalt = abs(wp_data(i,3) - wp_data(i-1,3));
                if dalt > max_dalt
                    n_sub = ceil(dalt / max_dalt);
                    for k = 1:n_sub-1
                        wp_interp(end+1, :) = wp_data(i-1,:) + (k/n_sub) * (wp_data(i,:) - wp_data(i-1,:)); %#ok<AGROW>
                    end
                end
                wp_interp(end+1, :) = wp_data(i, :); %#ok<AGROW>
            end

            % Publica todos os parametros atualizados do Piper 1/6 no base workspace
            assignin('base', 'par_aero',  par_aero);
            assignin('base', 'par_prop',  par_prop);
            assignin('base', 'par_gen',   par_gen);
            assignin('base', 'Xe',        Xe);
            assignin('base', 'Ue',        Ue);
            assignin('base', 'theta0',    theta0);
            assignin('base', 'theta_ref', theta0);
            assignin('base', 'H0',        H0);
            assignin('base', 'VT0',       VT0);
            assignin('base', 'C_alt',     C_alt);
            assignin('base', 'C_theta',   C_theta);
            assignin('base', 'C_vel',     C_vel);
            assignin('base', 'C_phi',     C_phi);
            assignin('base', 'C_psi',     C_psi);
            assignin('base', 'Kq',        Kq);
            assignin('base', 'Kp_sas',    Kp_sas);
            assignin('base', 'Kr',        Kr);
            assignin('base', 'lim_sup',   lim_sup);
            assignin('base', 'WPs',       wp_interp);
            assignin('base', 'R_accept',  R_accept_val);

            modelPath = fullfile(item9Dir, 'NL_guidance_trabalho2_Item9.slx');
            load_system(modelPath);
            out = sim('NL_guidance_trabalho2_Item9', 'StopTime', num2str(t_stop));

            assignin('base', 'out', out);
            assignin('base', 'WPs', wp_data);
            assignin('base', 'R_accept', R_accept_val);

            % Sobrepoe trajetoria no mapa da GUI (suporta struct, timeseries ou array)
            if isa(out.Y, 'timeseries')
                Y = double(squeeze(out.Y.Data));
            elseif isstruct(out.Y) && isfield(out.Y, 'signals')
                Y = double(squeeze(out.Y.signals.values));
            else
                Y = double(squeeze(out.Y));
            end
            if size(Y, 2) ~= 21 && size(Y, 1) == 21, Y = Y.'; end
            updateMap(Y(:, 10), Y(:, 11));

            % Gera graficos completos e tabela resumo via plotar_item9
            evalin('base', 'plotar_item9;');
            lblStatus.Text = 'Simulacao concluida com sucesso!';
            lblStatus.FontColor = [0 0.5 0];
        catch ME
            lblStatus.Text = sprintf('Erro: %s', ME.message);
            lblStatus.FontColor = [0.8 0 0];
            fprintf('Erro na simulacao:\n%s\n', getReport(ME));
        end
    end
end

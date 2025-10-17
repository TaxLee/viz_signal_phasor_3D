function visualize_phasor_3D()
% =========================================================================
%  visualize_phasor_3D.m — Interactive phasor visualization demo
%
%  Project : PIT – Pressure-Interpolation Tool
%  Module  : Viz
%
%  Author       : Shuijin Li
%  Email        : lishuijin@nbu.edu.cn
%  Updated Date : 2025.10.17
%  Update Log   : Parametric layout design; all dimensions calculated from params
%
%  Inputs  : (none - standalone demo)
%  Outputs : (none - opens interactive figure)
%
%  Notes   :
%     - Interactive demo: visualize A * exp(-i*omega*t)
%     - 3D trajectory: x = t, y = Re{A e^{-i omega t}}, z = Im{A e^{-i omega t}}
%     - Projections: (t,Re), (t,Im), (Re,Im)
%     - LaTeX renderer for plot labels
%     - Play button animates a point moving along trajectory
%     - Time convention: exp(-i*w*t). Physical signal is real part: Re{...}
%     - All layout dimensions stored in struct 'p' for easy adjustment
% =========================================================================

%% Parametric layout configuration
% All dimensions defined here. Modify these to adjust layout without conflicts.
% Units: normalized coordinates [0,1]
%
% USAGE:
%   - To resize plots: adjust p.col1Width, p.plot2D1H, p.plot2D2H
%   - To add spacing: increase p.hGap, p.vGap
%   - To prevent overlap: increase p.safetyGap, p.safetyGapCtrl
%   - To resize controls: adjust p.ctrlHeight, p.ctrlRowH
%   - All positions auto-calculate from these parameters
%
% Layout structure (with safety gaps):
%   ┌────────────────────────────────────────────────┐ ← p.margin
%   │ ┌───────────────┐  ┌───────────────────────┐  │
%   │ │               │  │  Time-Real (top)      │  │ ← p.safetyGap
%   │ │  3D Plot      │  ├───────────────────────┤  │
%   │ │               │  │  Time-Imag (middle)   │  │ ← p.vGap + safetyGap
%   │ │               │  ├───────────────────────┤  │
%   │ │               │  │  Complex Plane (bot)  │  │ ← p.vGap + safetyGap
%   │ └───────────────┘  └───────────────────────┘  │
%   ├────────────────────────────────────────────────┤ ← p.ctrlHeight
%   │  Re{A} [━━━━━] |1.0| Im{A} [━━━━] |0.5| ...   │
%   │  f(Hz) |1.0|          [▶ Play]  Speed [━━━]   │ ← p.safetyGapCtrl
%   └────────────────────────────────────────────────┘
%      ↑                  ↑
%   p.hGap            p.safetyGap (inner padding)

p = struct();

% --- Figure dimensions ---
p.figPos = [0.05 0.05 0.90 0.85];  % figure position [left bottom width height]
p.margin = 0.05;                    % outer margin
p.hGap = 0.03;                      % horizontal gap between columns
p.vGap = 0.015;                     % vertical gap between plots

% --- Safety gaps (prevent overlapping and crowding) ---
p.safetyGap = 0.03;                % safety margin around each plot window (inner padding)
p.safetyGapCtrl = 0.01;            % safety gap between adjacent controls
% Safety gaps ensure:
%   - No overlap between plot borders and figure edges
%   - No conflict between adjacent plots
%   - Visual breathing room around each element
%   - Robust layout even with varying window sizes

% --- Control bar dimensions ---
p.ctrlHeight = 0.12;                % total height of control bar
p.ctrlRowH = 0.03;                  % height of each control row
p.ctrlRowGap = 0.005;               % gap between control rows
p.ctrlLabelW = 0.10;                % width of control labels
p.ctrlSliderW = 0.25;               % width of sliders
p.ctrlEditW = 0.08;                 % width of edit boxes
p.ctrlBtnW = 0.12;                  % width of play button
p.ctrlSpeedW = 0.20;                % width of speed slider

% --- Plot area dimensions (calculated) ---
p.plotTop = 1 - p.margin;           % top of plot area
p.plotBottom = p.ctrlHeight;        % bottom of plot area (above controls)
p.plotHeight = p.plotTop - p.plotBottom;

% Left column (3D plot)
p.col1Left = p.margin;
p.col1Width = 0.50;

% Right column (2D plots)
p.col2Left = p.col1Left + p.col1Width + p.hGap;
p.col2Width = 1 - p.col2Left - p.margin;

% Right column plot heights (distribute available height)
p.plot2DTop = p.plotTop;
p.plot2D1H = 0.30;                  % time-real height
p.plot2D2H = 0.20;                  % time-imag height
p.plot2D3H = p.plotHeight - p.plot2D1H - p.plot2D2H - 2*p.vGap; % complex plane (remaining)

% --- Control positions (calculated) ---
p.ctrlRow1Y = p.ctrlHeight - p.margin - p.ctrlRowH;
p.ctrlRow2Y = p.ctrlRow1Y - p.ctrlRowH - p.ctrlRowGap;
p.ctrlRow3Y = p.ctrlRow2Y - p.ctrlRowH - p.ctrlRowGap;

% --- Font sizes ---
p.fontLabel = 11;
p.fontTitle = 12;
p.fontCtrl = 11;
p.fontEdit = 10;

%% Signal parameters
fs = 2000;          % sample rate for plotting
f0 = 1.0;           % base frequency (Hz)
omega = 2*pi*f0;
T = 1/f0;
nPeriods = 2;       % how many periods to compute/display
tSpan = linspace(0, nPeriods*T, round(fs*nPeriods*T)+1);
a_real = 1.0;
a_imag = 0.5;
A = a_real + 1i*a_imag;

%% Create figure
hFig = figure('Name','Phasor 3D Visualization','NumberTitle','off','Units','normalized',...
    'Position',p.figPos,'Color',[1 1 1]);

%% Create axes using parametric layout with safety gaps
% Left: 3D trajectory (with safety margins)
ax3D_pos = [p.col1Left + p.safetyGap, ...
            p.plotBottom + p.safetyGap, ...
            p.col1Width - 2*p.safetyGap, ...
            p.plotHeight - 2*p.safetyGap];
ax3D = subplot('Position', ax3D_pos);
hold(ax3D,'on'); grid(ax3D,'on'); view(ax3D,[-30 20]);
xlabel(ax3D,'$t\ \mathrm{(s)}$','Interpreter','latex','FontSize',p.fontLabel);
ylabel(ax3D,'$\Re\{A e^{-i\omega t}\}$','Interpreter','latex','FontSize',p.fontLabel);
zlabel(ax3D,'$\Im\{A e^{-i\omega t}\}$','Interpreter','latex','FontSize',p.fontLabel);
title(ax3D,'3D Trajectory: $(t,\Re,\Im)$','Interpreter','latex','FontSize',p.fontTitle,'FontWeight','bold');

% Right top: Time - Real part (with safety margins)
axTime_pos = [p.col2Left + p.safetyGap, ...
              p.plot2DTop - p.plot2D1H, ...
              p.col2Width - 2*p.safetyGap, ...
              p.plot2D1H - p.safetyGap];
axTime = subplot('Position', axTime_pos);
hold(axTime,'on'); grid(axTime,'on');
xlabel(axTime,'$t\ \mathrm{(s)}$','Interpreter','latex','FontSize',p.fontLabel);
ylabel(axTime,'$\Re\{A e^{-i\omega t}\}$','Interpreter','latex','FontSize',p.fontLabel);
title(axTime,'Time Domain -- Real Part','Interpreter','latex','FontSize',p.fontTitle,'FontWeight','bold');

% Right middle: Time - Imaginary part (with safety margins)
axTimeIm_pos = [p.col2Left + p.safetyGap, ...
                p.plot2DTop - p.plot2D1H - p.vGap - p.plot2D2H + p.safetyGap, ...
                p.col2Width - 2*p.safetyGap, ...
                p.plot2D2H - 2*p.safetyGap];
axTimeIm = subplot('Position', axTimeIm_pos);
hold(axTimeIm,'on'); grid(axTimeIm,'on');
xlabel(axTimeIm,'$t\ \mathrm{(s)}$','Interpreter','latex','FontSize',p.fontLabel);
ylabel(axTimeIm,'$\Im\{A e^{-i\omega t}\}$','Interpreter','latex','FontSize',p.fontLabel);
title(axTimeIm,'Time Domain -- Imag Part','Interpreter','latex','FontSize',p.fontTitle,'FontWeight','bold');

% Right bottom: Complex plane (with safety margins)
axCplx_pos = [p.col2Left + p.safetyGap, ...
              p.plotBottom + p.safetyGap, ...
              p.col2Width - 2*p.safetyGap, ...
              p.plot2D3H - 2*p.safetyGap];
axCplx = subplot('Position', axCplx_pos);
hold(axCplx,'on'); grid(axCplx,'on');
xlabel(axCplx,'$\Re\{ \}$','Interpreter','latex','FontSize',p.fontLabel);
ylabel(axCplx,'$\Im\{ \}$','Interpreter','latex','FontSize',p.fontLabel);
title(axCplx,'Complex Plane (Re vs Im)','Interpreter','latex','FontSize',p.fontTitle,'FontWeight','bold');
axis(axCplx,'equal');

%% Precompute trajectory
tip = A .* exp(-1i*omega*tSpan);    % complex tip positions
Re_t = real(tip);
Im_t = imag(tip);

% 3D trajectory plot
hTraj = plot3(ax3D, tSpan, Re_t, Im_t, '-', 'LineWidth', 1.4);
% Projections onto three faces: (t,Re,0), (t,0,Im), (min(tSpan),Re,Im) -> complex plane projection at constant t
hProj1 = plot3(ax3D, tSpan, Re_t, zeros(size(Im_t)), ':', 'LineWidth', 1);
hProj2 = plot3(ax3D, tSpan, zeros(size(Re_t)), Im_t, ':', 'LineWidth', 1);
% current moving point on 3D
hPoint3D = plot3(ax3D, tSpan(1), Re_t(1), Im_t(1), 'ro', 'MarkerFaceColor','r','MarkerSize',8);

% Time domain plots (Real & Imag)
hTimeReal = plot(axTime, tSpan, Re_t, '-', 'LineWidth', 1.2);
hMarkerReal = plot(axTime, tSpan(1), Re_t(1), 'ro', 'MarkerFaceColor','r');
hTimeIm = plot(axTimeIm, tSpan, Im_t, '-', 'LineWidth', 1.2);
hMarkerIm = plot(axTimeIm, tSpan(1), Im_t(1), 'ro', 'MarkerFaceColor','r');

% Complex plane plot
hCplxTraj = plot(axCplx, Re_t, Im_t, '-', 'LineWidth', 1.2);
hCplxPoint = plot(axCplx, Re_t(1), Im_t(1), 'ro', 'MarkerFaceColor','r', 'MarkerSize',8);

% Set sensible limits
xlim(ax3D, [tSpan(1) tSpan(end)]);
ylim(ax3D, 1.2*[min(Re_t) max(Re_t)]);
zlim(ax3D, 1.2*[min(Im_t) max(Im_t)]);
% complex plane limits
limRe = 1.2*max(abs([Re_t(:); Im_t(:); real(A); imag(A)]));
xlim(axCplx, [-limRe limRe]); ylim(axCplx, [-limRe limRe]);

%% UI controls: parametric layout with safety gaps
% Calculate positions based on parameters
% Left column controls (add safety gaps between elements)
c1_labelX = p.col1Left;
c1_sliderX = c1_labelX + p.ctrlLabelW + p.safetyGapCtrl;
c1_editX = c1_sliderX + p.ctrlSliderW + p.safetyGapCtrl;

% Right column controls (add safety gaps between elements)
c2_btnX = p.col2Left;
c2_labelX = p.col2Left;
c2_sliderX = c2_labelX + p.ctrlLabelW + p.safetyGapCtrl;
c2_valX = c2_sliderX + p.ctrlSpeedW + p.safetyGapCtrl;

% ===== Row 1: Complex amplitude - Real part =====
uicontrol('Style','text','Units','normalized',...
    'Position',[c1_labelX, p.ctrlRow1Y, p.ctrlLabelW, p.ctrlRowH],...
    'String','Re{A}:','FontSize',p.fontCtrl,'HorizontalAlignment','left','FontWeight','bold');
hReal = uicontrol('Style','slider','Units','normalized',...
    'Position',[c1_sliderX, p.ctrlRow1Y, p.ctrlSliderW, p.ctrlRowH*0.8],...
    'Min',-2,'Max',2,'Value',a_real,'Callback',@paramChanged);
hRealVal = uicontrol('Style','edit','Units','normalized',...
    'Position',[c1_editX, p.ctrlRow1Y, p.ctrlEditW, p.ctrlRowH],...
    'String',num2str(a_real),'Callback',@realEdit,'FontSize',p.fontEdit);

% ===== Row 2: Complex amplitude - Imaginary part =====
uicontrol('Style','text','Units','normalized',...
    'Position',[c1_labelX, p.ctrlRow2Y, p.ctrlLabelW, p.ctrlRowH],...
    'String','Im{A}:','FontSize',p.fontCtrl,'HorizontalAlignment','left','FontWeight','bold');
hImag = uicontrol('Style','slider','Units','normalized',...
    'Position',[c1_sliderX, p.ctrlRow2Y, p.ctrlSliderW, p.ctrlRowH*0.8],...
    'Min',-2,'Max',2,'Value',a_imag,'Callback',@paramChanged);
hImagVal = uicontrol('Style','edit','Units','normalized',...
    'Position',[c1_editX, p.ctrlRow2Y, p.ctrlEditW, p.ctrlRowH],...
    'String',num2str(a_imag),'Callback',@imagEdit,'FontSize',p.fontEdit);

% ===== Row 3: Frequency control =====
uicontrol('Style','text','Units','normalized',...
    'Position',[c1_labelX, p.ctrlRow3Y, p.ctrlLabelW, p.ctrlRowH],...
    'String','f (Hz):','FontSize',p.fontCtrl,'HorizontalAlignment','left','FontWeight','bold');
hFreq = uicontrol('Style','edit','Units','normalized',...
    'Position',[c1_sliderX, p.ctrlRow3Y, p.ctrlEditW, p.ctrlRowH],...
    'String',num2str(f0),'Callback',@freqEdit,'FontSize',p.fontEdit);

% ===== Playback controls (right column) =====
hPlay = uicontrol('Style','togglebutton','Units','normalized',...
    'Position',[c2_btnX, p.ctrlRow1Y, p.ctrlBtnW, p.ctrlRowH*1.3],...
    'String','▶ Play','FontSize',p.fontTitle,'FontWeight','bold','Callback',@playCB);

uicontrol('Style','text','Units','normalized',...
    'Position',[c2_labelX, p.ctrlRow2Y, p.ctrlLabelW, p.ctrlRowH],...
    'String','Speed:','FontSize',p.fontCtrl,'HorizontalAlignment','left','FontWeight','bold');
hSpeed = uicontrol('Style','slider','Units','normalized',...
    'Position',[c2_sliderX, p.ctrlRow2Y, p.ctrlSpeedW, p.ctrlRowH*0.8],...
    'Min',0.1,'Max',5,'Value',1,'Callback',@speedChanged);
hSpeedVal = uicontrol('Style','text','Units','normalized',...
    'Position',[c2_valX, p.ctrlRow2Y, 0.05, p.ctrlRowH],...
    'String','1.0x','FontSize',p.fontEdit,'HorizontalAlignment','left');

%% Animation control (timer)
isPlaying = false;
animTimer = timer('ExecutionMode','fixedRate','Period',0.02,'BusyMode','drop','TimerFcn',@onTick);

% state for animation
idx = 1;
speed = 1;

% initial update of numeric displays
set(hRealVal,'String',sprintf('%.4g',a_real));
set(hImagVal,'String',sprintf('%.4g',a_imag));
set(hSpeedVal,'String','1.0x');

%% Nested callback functions
    function paramChanged(~,~)
        a_real = get(hReal,'Value');
        a_imag = get(hImag,'Value');
        set(hRealVal,'String',sprintf('%.4g',a_real));
        set(hImagVal,'String',sprintf('%.4g',a_imag));
        recomputeAndRedraw();
    end

    function realEdit(src,~)
        v = str2double(get(src,'String'));
        if isnan(v), v = 0; end
        v = max(min(v,2),-2);
        set(hReal,'Value',v);
        set(src,'String',sprintf('%.4g',v));
        paramChanged();
    end

    function imagEdit(src,~)
        v = str2double(get(src,'String'));
        if isnan(v), v = 0; end
        v = max(min(v,2),-2);
        set(hImag,'Value',v);
        set(src,'String',sprintf('%.4g',v));
        paramChanged();
    end

    function freqEdit(src,~)
        v = str2double(get(src,'String'));
        if isnan(v) || v<=0, v = 1; end
        f0 = v;
        omega = 2*pi*f0;
        % recompute time vector to keep good resolution
        tSpan = linspace(0, nPeriods*(1/f0), round(fs*nPeriods*(1/f0))+1);
        recomputeAndRedraw();
    end

    function speedChanged(~,~)
        speed = get(hSpeed,'Value');
        set(hSpeedVal,'String',sprintf('%.1fx',speed));
    end

    function recomputeAndRedraw()
        % recompute A and tip positions, update all plots and axis limits
        A = get(hReal,'Value') + 1i*get(hImag,'Value');
        tip = A .* exp(-1i*omega*tSpan);
        Re_t = real(tip);
        Im_t = imag(tip);
        % update 3D trajectory and projections
        set(hTraj,'XData',tSpan,'YData',Re_t,'ZData',Im_t);
        set(hProj1,'XData',tSpan,'YData',Re_t,'ZData',zeros(size(Im_t)));
        set(hProj2,'XData',tSpan,'YData',zeros(size(Re_t)),'ZData',Im_t);
        set(hPoint3D,'XData',tSpan(1),'YData',Re_t(1),'ZData',Im_t(1));
        % time plots
        set(hTimeReal,'XData',tSpan,'YData',Re_t);
        set(hMarkerReal,'XData',tSpan(1),'YData',Re_t(1));
        set(hTimeIm,'XData',tSpan,'YData',Im_t);
        set(hMarkerIm,'XData',tSpan(1),'YData',Im_t(1));
        % complex plane
        set(hCplxTraj,'XData',Re_t,'YData',Im_t);
        set(hCplxPoint,'XData',Re_t(1),'YData',Im_t(1));
        % limits
        xlim(ax3D,[tSpan(1) tSpan(end)]);
        ylim(ax3D,1.2*[min(Re_t) max(Re_t)]);
        zlim(ax3D,1.2*[min(Im_t) max(Im_t)]);
        limRe = 1.2*max(abs([Re_t(:); Im_t(:); real(A); imag(A)]));
        xlim(axCplx,[-limRe limRe]); ylim(axCplx,[-limRe limRe]);
        % reset index
        idx = 1;
        drawnow;
    end

    function playCB(src,~)
        if get(src,'Value')==1
            set(src,'String','⏸ Stop');
            if ~isPlaying
                start(animTimer);
                isPlaying = true;
            end
        else
            set(src,'String','▶ Play');
            if isPlaying
                stop(animTimer);
                isPlaying = false;
            end
        end
    end

    function onTick(~,~)
        % advance index according to speed and wrap
        if isempty(tSpan), return; end
        step = max(1,round( (speed*10) )); % arbitrary mapping speed->step
        idx = idx + step;
        if idx > numel(tSpan)
            idx = 1;
        end
        % update moving markers
        set(hPoint3D,'XData', tSpan(idx),'YData', real(A*exp(-1i*omega*tSpan(idx))),...
            'ZData', imag(A*exp(-1i*omega*tSpan(idx))) );
        set(hMarkerReal,'XData', tSpan(idx),'YData', real(A*exp(-1i*omega*tSpan(idx))) );
        set(hMarkerIm,'XData', tSpan(idx),'YData', imag(A*exp(-1i*omega*tSpan(idx))) );
        set(hCplxPoint,'XData', real(A*exp(-1i*omega*tSpan(idx))),'YData', imag(A*exp(-1i*omega*tSpan(idx))) );
        % optionally pan x-limits of time plots so that time appears to move left->right
        % We'll make a sliding window showing one period:
        win = nPeriods*(1/f0)/2; % half of displayed span as window
        tcur = tSpan(idx);
        % define window center moving left->right
        tmin = tcur - win/2;
        tmax = tcur + win/2;
        % clamp to full range
        if tmin < tSpan(1), tmin = tSpan(1); tmax = tSpan(1)+win; end
        if tmax > tSpan(end), tmax = tSpan(end); tmin = tSpan(end)-win; end
        xlim(axTime, [tmin tmax]);
        xlim(axTimeIm, [tmin tmax]);
        % also update 3D view so that time axis appears left->right (we keep time on x-axis)
        drawnow limitrate;
    end

%% cleanup on close
set(hFig,'CloseRequestFcn',@onClose);
    function onClose(~,~)
        try
            if isvalid(animTimer)
                stop(animTimer);
                delete(animTimer);
            end
        catch
        end
        delete(hFig);
    end

% initial draw
recomputeAndRedraw();

end

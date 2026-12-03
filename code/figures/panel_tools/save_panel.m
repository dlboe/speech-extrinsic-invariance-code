function save_panel(figh, fname, varargin)
% save_panel - export a panel as fname.png (200 dpi) and fname.pdf (vector,
% text kept as text with embedded fonts), then the axis-stripped "clean"
% pair fname_clean.png/.pdf used when assembling the multi-panel figures.
% Panels listed in panel_sizes.csv are exported at the pixel size and dpi of
% that panel in the published figure, so each panel has the same size as in
% the published figure.
% Brain-surface maps should pass 'vector', false: their 3-D surface is
% rasterised inside the PDF either way.
I.clean = true; I.vector = true; I.resolution = 200;
I = parse_optInputs_keyvalue(varargin, I);
Q = figure_params();
set(findall(figh, '-property', 'FontName'), 'FontName', Q.font);
mkpdir([fname '.png']);
% if this panel is listed in panel_sizes.csv, resize the canvas to the pixel
% size of the panel in the published figure, so it fits the figure layout
% without stretching.
I.resolution = match_canvas(figh, fname, I.resolution);   % export at the dpi listed in panel_sizes.csv (150 for Supp 2 and 4)
export_pair(figh, fname, I);
if I.clean
    axs = findobj(figh, 'Type', 'axes');
    set(groot, 'CurrentFigure', figh);   % cleanaxes clears labels/title on the current axes (gca), so make sure it is this figure's (invisible figures can lose "current" to another open figure)
    for a = axs(:)'
        cleanaxes(a, 'ticklength', 0.01);
    end
    legend(figh.CurrentAxes, 'off');
    delete(findobj(figh, 'Type', 'legend'));
    % clean version: keep the overflow triangles, drop their value labels (set as text in the assembled figure)
    delete(findobj(figh, 'Tag', 'overflow_label'));
    match_plotbox(figh, fname);   % timecourse panels: plot box at the same place as in the published figure
    export_pair(figh, [fname '_clean'], I);
end
end

function export_pair(figh, f, I)
R = trim_to_cap(figh);   % capped panels: y-axis line ends at the cap (per export, after MATLAB's own layout)
cleanup = onCleanup(@() untrim(R));
% export the whole figure canvas ('Padding','figure'), without cropping, so
% each file has the same size and aspect ratio as the panel in the published
% figure and fits the figure layout without stretching.
exportgraphics(figh, [f '.png'], 'Resolution', I.resolution, 'BackgroundColor', 'none', 'Padding', 'figure');
if I.vector
    exportgraphics(figh, [f '.pdf'], 'ContentType', 'vector', 'BackgroundColor', 'none', 'Padding', 'figure');
else
    exportgraphics(figh, [f '.pdf'], 'ContentType', 'image', 'Resolution', 300, 'BackgroundColor', 'none', 'Padding', 'figure');
end
end

function res = match_canvas(figh, fname, res)
persistent T
if isempty(T)
    T = readtable(fullfile(fileparts(mfilename('fullpath')), 'panel_sizes.csv'), 'Delimiter', ',', 'TextType', 'char');
end
key = regexprep(strrep(fname, [pkg_dirs().figures '/'], ''), '_clean$', '');
k = find(strcmp(T.panel, key), 1);
if isempty(k), return; end
res = T.dpi(k);   % same physical size (inches) as the published panel, so text gets the same room
ppi = get(groot, 'ScreenPixelsPerInch');
set(figh, 'Units', 'pixels');
pos = get(figh, 'Position');
set(figh, 'Position', [pos(1) pos(2) T.width_px(k) * ppi / res, T.height_px(k) * ppi / res]);
drawnow;
end

function match_plotbox(figh, fname)
% The timecourse panels in the published figures are cropped tight to the
% axes, so their plot box fills the canvas. Put the (single) axes' plot box
% at the same place, so it lines up with the tick labels in the figure layout.
% Only panels with ax_* in panel_sizes.csv; clean pass only (no tick labels).
T = readtable(fullfile(fileparts(mfilename('fullpath')), 'panel_sizes.csv'), 'Delimiter', ',', 'TextType', 'char');
k = find(strcmp(T.panel, strrep(fname, [pkg_dirs().figures '/'], '')), 1);
if isempty(k) || ~ismember('ax_l', T.Properties.VariableNames) || isnan(T.ax_l(k)), return; end
ax = findobj(figh, 'Type', 'axes');
if numel(ax) ~= 1, warning('match_plotbox: %d axes in %s, skipped', numel(ax), fname); return; end
set(ax, 'XTick', get(ax, 'XTick'), 'YTick', get(ax, 'YTick'));   % freeze ticks, so a bigger box doesn't add tick marks
if ismember('ytick_mult', T.Properties.VariableNames) && ~isnan(T.ytick_mult(k))   % keep every ytick_mult-th tick (coarser tick step, as in the published panel)
    yt = get(ax, 'YTick'); st = T.ytick_mult(k) * median(diff(yt));
    set(ax, 'YTick', yt(abs(yt/st - round(yt/st)) < 1e-6));
end
set(ax, 'Units', 'normalized', 'InnerPosition', [T.ax_l(k) T.ax_b(k) T.ax_w(k) T.ax_h(k)]);
drawnow;
end

function R = trim_to_cap(figh)
% For panels drawn with estimate_axes(..., cap): shorten the plot box
% from the top so it covers 0..cap at the same units per pixel as the box
% MATLAB lays out for 0..(cap + bracket room). Applied just before each export
% and undone after it (untrim), so the clean pass gets MATLAB's usual
% re-layout once tick labels are removed. Legends keep their position.
R = struct('ax', {}, 'op', {}, 'lg', {}, 'lp', {}, 'yl', {});
for ax = findobj(figh, 'Type', 'axes')'
    if ~isstruct(ax.UserData) || ~isfield(ax.UserData, 'cap_frac'), continue; end
    lg = findobj(figh, 'Type', 'legend'); lp = arrayfun(@(l) l.Position, lg, 'uni', 0);
    set(ax, 'Units', 'normalized');
    yl = ylim(ax); ylim(ax, [0 yl(2) / ax.UserData.cap_frac]); drawnow;   % layout as for the full 0..top axis
    R(end+1) = struct('ax', ax, 'op', ax.OuterPosition, 'lg', lg, 'lp', {lp}, 'yl', yl); %#ok<AGROW>
    p = ax.InnerPosition;
    ylim(ax, yl);
    ax.InnerPosition = [p(1) p(2) p(3) p(4) * ax.UserData.cap_frac];
    for i = 1:numel(lg), lg(i).Position = lp{i}; end
    drawnow;
end
end

function untrim(R)
for r = R
    if ~isvalid(r.ax), continue; end
    r.ax.OuterPosition = r.op;   % back to MATLAB's automatic layout
    for i = 1:numel(r.lg), if isvalid(r.lg(i)), r.lg(i).Position = r.lp{i}; end, end
end
end

function fig1_hypothesis_schematics(~)
% fig1_hypothesis_schematics - schematic (NOT data) plots for the Fig 1D
% (speech-specific) and 1E (hierarchical) hypothesis panels, drawn in the
% same style as the data panels: grey band, black group line, translucent
% participant dots (area ~ sqrt weight) in the group greys. No axes or text
% are drawn (axes and labels are part of the figure layout). The canvas spans
% y = -0.1..1.1 (headroom for dots); the group lines sit at 0.40 / 0.65 /
% 0.90 of the 0..1 axis.
setup_paths();
Q = figure_params();
outdir = [pkg_dirs().figures '/fig1/hypothesis_schematics'];
if ~exist(outdir, 'dir'), mkdir(outdir); end
% group means (made-up values for illustration)
% D: non-selective vs speech-selective; dot greys as in Fig 2D-F
draw_schematic([outdir '/speech-specific_hypothesis'], [0.40 0.90], ...
    {[0.72 0.72 0.72], [0.10 0.10 0.10]}, {Q.gray_nonsel, Q.gray_speech});
% E: hierarchy bins lower -> higher; fills/dot greys as in Fig 3C-D (bin_panel)
fills = num2cell(repmat(linspace(0.9, 0.3, 3)', 1, 3), 2);
draw_schematic([outdir '/hierarchical_hypothesis'], [0.40 0.65 0.90], fills, {[], [], []});
fprintf('fig1_hypothesis_schematics: done (%s)\n', outdir);
end

function draw_schematic(fname, h, fills, dotcols)
% Fixed, point-symmetric dot layout (dot i mirrors dot 8-i through the
% centre of the group's line: opposite x and y offsets, same size), so the
% dots sit evenly around the line; equal weights in each pair keep the
% weighted mean on the line. Same style as plot_estimate_dots.
Q = figure_params();
n = numel(h);
dx = [-0.07  0.12 -0.13  0.00  0.13 -0.12  0.07];
dy = [-0.17 -0.11 -0.05  0.00  0.05  0.11  0.17];
w  = [ 0.10  0.35  0.18  0.60  0.18  0.35  0.10];
hw = 0.3; ci = [-0.045 0.045]; band = [0.55 0.55 0.55];
figh = figure('Visible', 'off', 'Color', 'none', 'Units', 'inches', 'Position', [1 1 0.55 + 0.5*n 2.1]);
ax = axes(figh, 'Position', [0 0 1 1]); hold(ax, 'on');
for g = 1:n
    fc = fills{g};
    if mean(fc) < 0.45, dc = [0.1 0.1 0.1]; else, dc = 0.6*fc + 0.1; end   % as plot_estimate_dots
    if ~isempty(dotcols{g}), dc = dotcols{g}; end
    patch(ax, g + [-hw hw hw -hw], h(g) + ci([1 1 2 2]), band, 'FaceAlpha', 0.55, 'EdgeColor', 0.65*band, 'LineWidth', 0.8);
    [~, o] = sort(w, 'descend');                     % big dots first, small ones on top
    scatter(ax, g + dx(o), h(g) + dy(o), dot_area(w(o)), dc, 'filled', 'MarkerFaceAlpha', Q.dot_alpha, ...
        'MarkerEdgeColor', 'w', 'LineWidth', 0.5);
    plot(ax, g + [-hw hw], h(g) * [1 1], '-', 'Color', 'k', 'LineWidth', 2.5);
end
set(ax, 'XLim', [0.45 n + 0.55], 'YLim', [-0.1 1.1], 'Visible', 'off');
exportgraphics(figh, [fname '.pdf'], 'ContentType', 'vector', 'BackgroundColor', 'none', 'Padding', 'figure');
exportgraphics(figh, [fname '.png'], 'Resolution', 300, 'BackgroundColor', 'none', 'Padding', 'figure');
close(figh);
end

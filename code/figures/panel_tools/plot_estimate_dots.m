function plot_estimate_dots(ax, x, h, ci, r, w, varargin)
% plot_estimate_dots - group estimate plot for one group (in place of a bar + error bar):
%   1. central 68% bootstrap interval as a mid-grey band (full group width)
%   2. per-participant IC/CC values as translucent dots, area ~ sqrt(weight),
%      weight = participant's summed CC (so the group ratio is the weighted
%      mean of the dots); dot tone follows the group's fill
%   3. group IC/CC ratio as a thick black line on top
% Option 'cap': participants above the cap are drawn as a triangle at the
% cap, labelled with their value (so related panels can share one y-axis).
% Options 'dotcolor' (group grey; overrides 'fill') and 'bandcolor' (e.g. green/red in Supp 4).
I.fill = [0.7 0.7 0.7]; I.halfwidth = 0.3; I.seed = 7; I.cap = Inf; I.fontsize = 7;
I.dotcolor = []; I.bandcolor = [0.55 0.55 0.55];
I.scale = 1;   % linear size factor for dots, triangles and lines (panels drawn on a larger canvas, e.g. Supp 2)
I = parse_optInputs_keyvalue(varargin, I);
hold(ax, 'on');
hw = I.halfwidth;
patch(ax, x + [-hw hw hw -hw], ci([1 1 2 2]), I.bandcolor, 'FaceAlpha', 0.55, ...
    'EdgeColor', 0.65*I.bandcolor, 'LineWidth', 0.8*I.scale);
k = isfinite(r(:)) & isfinite(w(:));
r = r(k); w = w(k);
[w, o] = sort(w, 'descend'); r = r(o);          % big dots first, small ones on top
fc = I.fill;
if mean(fc) < 0.45, dc = [0.1 0.1 0.1]; else, dc = 0.6*fc + 0.1; end
if ~isempty(I.dotcolor), dc = I.dotcolor; end
rs = RandStream('mt19937ar', 'Seed', I.seed);
xj = x + (rand(rs, numel(r), 1) - 0.5) * (hw * 4/3);
over = r > I.cap;
if sum(over) > 1   % overflow triangles share one height, so keep them at least 0.7*hw apart (re-centred on their mean)
    io = find(over); [xs, o2] = sort(xj(io)); d = 0.7 * hw;
    for i = 2:numel(xs), xs(i) = max(xs(i), xs(i-1) + d); end
    xj(io(o2)) = xs - mean(xs) + mean(xj(io));
end
Q = figure_params();
scatter(ax, xj(~over), r(~over), I.scale^2 * dot_area(w(~over)), dc, 'filled', 'MarkerFaceAlpha', Q.dot_alpha, 'MarkerEdgeColor', 'w', 'LineWidth', 0.5*I.scale);
Q = figure_params();
if any(over)   % one label per group, listing all overflow values (avoids overlapping labels)
    plot(ax, xj(over), I.cap*ones(sum(over),1), '^', 'MarkerSize', 5*I.scale, 'MarkerFaceColor', dc, 'MarkerEdgeColor', dc, 'LineStyle', 'none', 'Clipping', 'off');   % drawn at the axis end
    vals = sort(r(over));
    text(ax, max(xj(over)) + 0.05, I.cap, strjoin(arrayfun(@(v) sprintf('%.2f', v), vals, 'uni', 0), ', '), ...
        'FontName', Q.font, 'FontSize', I.fontsize, 'VerticalAlignment', 'middle', 'Clipping', 'off', 'Interpreter', 'none', 'Tag', 'overflow_label');
end
plot(ax, x + [-hw hw], [h h], '-', 'Color', 'k', 'LineWidth', 2.5*I.scale);
end

function ybr = estimate_axes(ax, vals, cap)
% estimate_axes - y-axis from 0 for estimate+dot panels; top = 1 or the next
% 0.2 step above the highest dot/interval. Returns the bracket height, just
% above the highest point.
% With a cap (shared y-axis for related panels), the axis is always 0..cap
% and values above it are shown as labelled triangles by plot_estimate_dots.
vals = vals(isfinite(vals));
if nargin > 2 && isfinite(cap)
    vals = min(vals, cap); top = cap * 1.05; yt = cap;   % bracket clears the overflow labels at the cap
else
    top = max(vals); yt = max(1, ceil(top/0.2)*0.2);
end
ybr = top + 0.04 * yt;
ylim(ax, [0 max(yt, ybr + 0.08*yt)]);
set(ax, 'YTick', 0:0.2:yt);
if nargin > 2 && isfinite(cap)
    % The y-axis line ends at the cap; the bracket and overflow
    % triangles sit above it (Clipping off). save_panel shortens the plot box
    % from the top once the canvas has its final size, keeping the same
    % units per pixel, so nothing that is plotted moves.
    yl = ylim(ax);
    ax.UserData.cap_frac = cap / yl(2);
    ylim(ax, [0 cap]);
end
end

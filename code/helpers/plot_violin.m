function plot_violin(data, varargin)
% plot_violin - violin plot with box-and-whisker overlay
% 
% Usage:
%   plot_violin(data)                    % data is [n x k] or cell array of k vectors
%   plot_violin(data, 'labels', {'A','B','C'}, 'colors', [r g b; ...])
%
% Options:
%   'labels'     - cell array of x-axis labels
%   'colors'     - [k x 3] RGB matrix, one row per distribution
%   'width'      - max half-width of violin (default 0.35)
%   'alpha'      - transparency of violin fill (default 0.5)

p = inputParser;
addParameter(p, 'labels', {});
addParameter(p, 'colors', lines(20));
addParameter(p, 'width', 0.35);
addParameter(p, 'alpha', 0.5);
parse(p, varargin{:});

% convert matrix input to cell array
if isnumeric(data)
    data = num2cell(data, 1);
end
k = length(data);

hold on;
for i = 1:k
    x = data{i}(isfinite(data{i}));
    col = p.Results.colors(i,:);
    w = p.Results.width;

    % --- violin ---
    [f, xi] = ksdensity(x);
    f = f / max(f) * w;  % normalize to max half-width
    fill([i+f, i-fliplr(f)], [xi, fliplr(xi)], col, ...
        'FaceAlpha', p.Results.alpha, 'EdgeColor', 'none');

    % --- box: 2.5th, 25th, 75th, 97.5th percentiles (95% CI) ---
    pcts = prctile(x, [2.5 25 50 75 97.5]);
    box_w = w * 0.3;

    % whiskers (2.5-97.5%)
    plot([i i], [pcts(1) pcts(5)], 'Color', col*0.6, 'LineWidth', 1.5);

    % IQR box (25-75%)
    rectangle('Position', [i-box_w, pcts(2), 2*box_w, pcts(4)-pcts(2)], ...
        'FaceColor', col*0.7, 'EdgeColor', col*0.4, 'LineWidth', 1.5);

    % median line
    plot([i-box_w, i+box_w], [pcts(3) pcts(3)], 'Color', 'w', 'LineWidth', 2.5);
end

% x-axis labels
set(gca, 'XTick', 1:k);
if ~isempty(p.Results.labels)
    set(gca, 'XTickLabel', p.Results.labels);
end
xlim([0.5 k+0.5]);
set(gcf, 'color', 'w');
hold off;
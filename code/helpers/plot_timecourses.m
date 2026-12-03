function plot_timecourses(X, varargin)
% plot_timecourses - plot one or more timecourses with consistent styling.

clear I;
I.t = []; % specify timepoints
I.linewidth = 2;
I.ylim = [];
I.xlim = [];
I.color = 'line-colors';
I.figsize = [500, 300];
I.figh = matlab.ui.Figure.empty;
I.smooth = 0; % smooth lines (assumes time axis is correct)
I.linenames = {};
I.xtick = [];
I.xticklabel = {};
I.xgrid = 'off';
I.ygrid = 'off';
I.xlines_black = [];
I.ylines_black = [];
I.xlines = [];
I.ylines = [];
I.xlines_color = [];
I.ylines_color = [];
I.xlines_style = {};
I.ylines_style = {};
I.xlinewidth = 2;
I.ylinewidth = 2;
I.fname = '';
I.xlabel = '';
I.ylabel = '';
I.title = '';
I.err = [];
I.linestyles = {};
I.fontsize = [];
I = parse_optInputs_keyvalue(varargin, I, 'ignore_mismatch_class', {'color', 'xticklabel'});

[n_tps, n_lines] = size(X);


if isempty(I.t)
	I.t = (1:n_tps)';
end

if isempty(I.figh)
	figh = figure;
else
	figh = I.figh;
end

if isempty(I.ylim)
	I.ylim = [min(X(:)), max(X(:))];
	I.ylim = I.ylim + [-1,1]*0.2*diff(I.ylim);
end

if isempty(I.xlim)
	I.xlim = [min(I.t(:)), max(I.t(:))];
end

if ischar(I.color)
	I.color = cmap_from_name(I.color);
end

if isempty(I.linestyles)
	I.linestyles = repmat({'-'}, 1, n_lines);
elseif length(I.linestyles)==1
	I.linestyles = repmat(I.linestyles, 1, n_lines);
end

if I.smooth>0
	d = diff(I.t);
	assert(all(d1==d));
	sr = 1/d(1);
	X = mysmooth(X, sr, I.smooth);
end

clf(figh);
set(figh, 'Position', [100, 100, I.figsize]);
hold on;
for i = 1:length(I.xlines_black)
	plot(I.xlim, [1, 1]*I.xlines_black(i), 'k-', 'LineWidth', I.xlinewidth);
end
for i = 1:length(I.ylines_black)
	plot(I.ylines_black(i)*[1,1], I.ylim, 'k--', 'LineWidth', I.ylinewidth);
end
for i = 1:length(I.xlines)
	plot(I.xlim, [1, 1]*I.xlines(i), 'Color', I.xlines_color, 'LineStyle', I.xlines_style, 'LineWidth', I.zlinewidth);
end
for i = 1:length(I.ylines)
	plot(I.ylines(i)*[1,1], I.ylim, 'Color', I.ylines_color, 'LineStyle', I.ylines_style, 'LineWidth', I.ylinewidth);
end

h = nan(1, n_lines);
for i = 1:n_lines
	if ~isempty(I.err)
		le = squeeze_dims(I.err(1,:,i),1);
		ue = squeeze_dims(I.err(2,:,i),1);
		he = shadedErrorBar(I.t, X(:,i), [X(:,i)-le, ue-X(:,i)]', {'LineStyle', I.linestyles{i}, 'LineWidth', I.linewidth, 'Color', I.color(mod(i-1,n_lines)+1,:)}, 1);
		h(i) = he.mainLine;
	else
		h(i) = plot(I.t, X(:,i), I.linestyles{i}, 'LineWidth', I.linewidth, 'Color', I.color(mod(i-1,n_lines)+1,:));
	end
end
ylim(I.ylim);
xlim(I.xlim);
if ~isempty(I.linenames)
	L = legend(h, I.linenames{:});
    L.AutoUpdate = 'off';
end
if ~isempty(I.xtick)
	set(gca, 'XTick', I.xtick);
end
if ~isempty(I.xticklabel)
	set(gca, 'XTickLabel', I.xticklabel);
end
set(gca, 'XGrid', I.xgrid, 'YGrid', I.ygrid);
xlabel(I.xlabel);
ylabel(I.ylabel);
title(I.title);

if ~isempty(I.fontsize)
    set(gca, 'FontSize', I.fontsize);
end

if ~isempty(I.fname)
	% Saves a raw version, then a "clean" version with axes/legend stripped
	% for compositing into a multi-panel figure.
	mkpdir([I.fname '.png']);
	exportgraphics(figh, [I.fname '.png'], 'Resolution', 200, 'BackgroundColor', 'none');
	cleanaxes(gca, 'ticklength', 0.01);
	legend off;
	exportgraphics(figh, [I.fname '_clean.png'], 'Resolution', 200, 'BackgroundColor', 'none');
end

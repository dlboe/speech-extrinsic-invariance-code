function colorbar_panel(fname, cmap_name, lim, tolabel, unit)
% colorbar_panel - standalone vector colour-scale key with end labels in
% the plotted units (e.g. log latency -> ms).
Q = figure_params();
figh = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 260 70]);
ax = axes(figh, 'Position', [0.25 0.45 0.5 0.3]);
cm = cmap_from_name(cmap_name);
image(ax, reshape(cm, 1, [], 3)); set(ax, 'XTick', [], 'YTick', [], 'Box', 'on');
annotation(figh, 'textbox', [0 0.3 0.24 0.6], 'String', sprintf('%.0f', tolabel(lim(1))), 'EdgeColor', 'none', ...
    'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle', 'FontName', Q.font, 'FontSize', 12);
annotation(figh, 'textbox', [0.76 0.3 0.24 0.6], 'String', sprintf('%.0f %s', tolabel(lim(2)), unit), 'EdgeColor', 'none', ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'FontName', Q.font, 'FontSize', 12);
mkpdir([fname '.pdf']);
exportgraphics(figh, [fname '.pdf'], 'ContentType', 'vector', 'BackgroundColor', 'none');
exportgraphics(figh, [fname '.png'], 'Resolution', 200, 'BackgroundColor', 'none');
close(figh);
end

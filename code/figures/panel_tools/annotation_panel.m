function annotation_panel(fname, lines)
% annotation_panel - small text-only vector panel (keys, significance
% labels) to be placed in the assembled figure. Text stays editable in the PDF.
Q = figure_params();
figh = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 360 30*numel(lines)+10]);
ax = axes(figh, 'Position', [0 0 1 1], 'Visible', 'off'); xlim(ax, [0 1]); ylim(ax, [0 numel(lines)]);
for k = 1:numel(lines)
    text(ax, 0.02, numel(lines) - k + 0.5, lines{k}, 'FontName', Q.font, 'FontSize', 12, 'VerticalAlignment', 'middle');
end
mkpdir([fname '.pdf']);
exportgraphics(figh, [fname '.pdf'], 'ContentType', 'vector', 'BackgroundColor', 'none');
exportgraphics(figh, [fname '.png'], 'Resolution', 200, 'BackgroundColor', 'none');
close(figh);
end

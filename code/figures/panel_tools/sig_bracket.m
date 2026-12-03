function sig_bracket(ax, x1, x2, y, label, varargin)
% sig_bracket - draw a significance bracket between x1 and x2 at height y.
Q = figure_params();
I.tick = 0.02; I.fontsize = 14; I.linewidth = 1.5;
I = parse_optInputs_keyvalue(varargin, I);
hold(ax, 'on');
plot(ax, [x1 x1 x2 x2], [y-I.tick y y y-I.tick], 'k-', 'LineWidth', I.linewidth, 'Clipping', 'off');
text(ax, mean([x1 x2]), y + I.tick*0.3, label, 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'bottom', 'FontName', Q.font, 'FontSize', I.fontsize, 'Clipping', 'off');
end

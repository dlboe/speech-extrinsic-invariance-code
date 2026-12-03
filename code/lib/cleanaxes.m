function cleanaxes(axh, varargin)

clear I;
I.ticklength = 0.02;
I.tickwidth = 2;
I.notick = false;
I.axes = true;
I = parse_optInputs_keyvalue(varargin, I);

box off;
if I.notick
    set(axh, 'XTick', [], 'YTick', [], 'ZTick', []);
else
    set(axh, 'TickLength', [I.ticklength, 0], 'linewidth', I.tickwidth);
end
set(axh, 'XTickLabel', [], 'YTickLabel', [], 'ZTickLabel', []);
xlabel(''); ylabel('');
if ~I.axes
    set(axh, 'visible', 'off');
end
title('');
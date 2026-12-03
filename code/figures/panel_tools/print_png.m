function print_png(figh, fname, res, size_px)
% Print figh to a PNG of exactly size_px ([width height], the pixel size of the
% published panel) at res dpi, regardless of screen size and resolution.
% The paper size is a quarter pixel smaller than size_px, so the size comes out
% exact whether print rounds partial pixels up (R2025b) or to the nearest pixel.
set(figh, 'PaperUnits', 'points', 'PaperPositionMode', 'manual', 'PaperPosition', [0 0 (size_px - 0.25) * 72 / res]);
print(fname, '-dpng', sprintf('-r%d', res));

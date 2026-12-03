function build_source_data(~)
% build_source_data - write "Source Data.xlsx": one sheet per figure, each
% block labelled by panel with a one-line description above its table.
% Blocks are collected by the figure scripts via sd_add().
setup_paths();
D = pkg_dirs();
out = [D.stats '/Source Data.xlsx'];
if exist(out, 'file'), delete(out); end
sheets = [arrayfun(@(i) sprintf('Fig %d', i), 1:5, 'uni', 0), arrayfun(@(i) sprintf('Supp Fig %d', i), 1:9, 'uni', 0)];
about = {'Source Data for "Speech-selective neural populations exhibit strong and rapid invariance to extrinsic acoustic variation" (NCOMMS-24-54782)'; ...
    'One sheet per figure. Each block starts with a row naming the panel (e.g. "Fig 2d") and a description, followed by a table with column headers.'; ...
    'Units are given in column names (s = seconds, ms = milliseconds, mm = millimetres). CC, IC and IC/CC ratios are unitless correlations / ratios.'; ...
    'Participants are identified by the anonymised codes used in the manuscript (UR#, HBRL#); electrodes by participant-electrode ID.'; ...
    'Error bounds are the values actually plotted: central 68% intervals of hierarchical bootstrap distributions (see Methods) unless stated otherwise.'; ...
    'Schematic panels (Fig 1a-e, 4a, 5a, Supp Fig 9a) contain no data and are not included.'};
writecell(about, out, 'Sheet', 'About', 'Range', 'A1');
missing = {};
for s = 1:numel(sheets)
    f =[D.sourcedata '/' strrep(sheets{s}, ' ', '_') '.mat'];
    if ~exist(f, 'file'), missing{end+1} = sheets{s}; continue; end %#ok<AGROW>
    L = load(f); B = L.B;
    [~, o] = sort(lower({B.panel})); B = B(o);   % panels in order (a, b, c ...)
    row = 1;
    for b = 1:numel(B)
        writecell({B(b).panel, B(b).description}, out, 'Sheet', sheets{s}, 'Range', sprintf('A%d', row));
        writetable(B(b).T, out, 'Sheet', sheets{s}, 'Range', sprintf('A%d', row + 1));
        row = row + height(B(b).T) + 4;
    end
    fprintf('%s: %d blocks, %d rows\n', sheets{s}, numel(B), row);
end
d = dir(out);
fprintf('Source Data.xlsx: %.1f MB\n', d.bytes/1e6);
if ~isempty(missing), fprintf(2, 'No Source Data for: %s\n', strjoin(missing, ', ')); end
end

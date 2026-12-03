function build_source_data(P)
% build_source_data - write "Source Data.xlsx": one sheet per figure, each
% block labelled by panel with a one-line description above its table.
% Blocks are collected by the figure scripts via sd_add(). P (run_precompute)
% supplies the electrode counts quoted on the About sheet.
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
about = [about; selectivity_note(P)];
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

% ---------------------------------------------------------------------
function L = selectivity_note(P)
% About-sheet lines explaining which electrodes have a speech-selectivity
% value and which of them enter the LMEs (Fig 3e, Supp Fig 7)
si = ~isnan(P.selectivity(:));
ratio = ~isnan(P.invar_indiv_rom(:));        % per-electrode IC/CC ratio, NaN when mean CC <= floor
lat = P.delay_reliable(:);
np = @(m) numel(unique(P.S.subj_index(m)));
L = {sprintf(['speech_selectivity_index is listed in every per-electrode block for each electrode where it was measured ' ...
        '(%d electrodes from the %d participants who completed the natural-sounds experiment), including blocks whose panel does not use it; ' ...
        'it is NaN for the other %d electrodes (%d participants).'], sum(si), np(si), sum(~si), np(~si)); ...
     sprintf(['Of these %d, %d electrodes (%d participants) also have a per-electrode IC/CC ratio (mean CC over %g-%g ms above %g) ' ...
        'and enter the LME of Supp Fig 7; %d of those (%d participants) also have a reliable response latency and enter the LME of Fig 3e. ' ...
        'Group-level IC/CC ratios (e.g. Fig 2, Supp Fig 4) average CC and IC across a group''s electrodes before forming the ratio, so they include every electrode in the group.'], ...
        sum(si), sum(si & ratio), np(si & ratio), 1000*P.fit_win, P.cc_boot_thresh, sum(si & ratio & lat), np(si & ratio & lat))};
end

function sd_add(sheet, panel, description, T)
% sd_add - register one Source Data block (a table) for a figure sheet.
% Blocks are appended to stats/sourcedata/<sheet>.mat and written to
% "Source Data.xlsx" by build_source_data.m.
D = pkg_dirs();
f = [D.sourcedata '/' strrep(sheet, ' ', '_') '.mat'];
mkpdir(f);
if exist(f, 'file'), L = load(f); B = L.B; else, B = struct('panel', {}, 'description', {}, 'T', {}); end
k = find(strcmp({B.panel}, panel) & strcmp({B.description}, description), 1);
if isempty(k), k = numel(B) + 1; end
B(k).panel = panel; B(k).description = description; B(k).T = T;
sheet_name = sheet; %#ok<NASGU>
save(f, 'B', 'sheet_name');
end

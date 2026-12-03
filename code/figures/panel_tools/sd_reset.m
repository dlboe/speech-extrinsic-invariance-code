function sd_reset(sheet)
% sd_reset - clear a sheet's Source Data blocks before its figure script reruns.
D = pkg_dirs();
f = [D.sourcedata '/' strrep(sheet, ' ', '_') '.mat'];
if exist(f, 'file'), delete(f); end
end

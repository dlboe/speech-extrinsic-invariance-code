function D = pkg_dirs()
% pkg_dirs - output folders for generated figure panels and statistics,
% inside this package (next to config.m).
release_root = fileparts(fileparts(fileparts(mfilename('fullpath'))));  % code/helpers -> release root
D.figures    = [release_root '/figures'];             % one subfolder per figure (fig1 ... supp9)
D.stats      = [release_root '/stats'];               % statistics, plus "Source Data.xlsx"
D.sourcedata = [release_root '/stats/sourcedata'];    % per-figure Source Data blocks
end

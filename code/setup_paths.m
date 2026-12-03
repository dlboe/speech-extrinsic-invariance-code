function setup_paths()
% setup_paths - add this package's code to the MATLAB path.
% Call once at the top of any top-level script before using any helper.
%
% code/lib holds the third-party and shared-lab functions this package
% calls, one file per function. Folders added later take precedence, so the
% project's own helpers win over any same-named library function.

release_root = fileparts(fileparts(mfilename('fullpath')));  % code/ -> release root

addpath(release_root);                              % config.m
addpath([release_root '/code']);                    % run_all.m, setup_paths.m
addpath([release_root '/code/lib']);
addpath([release_root '/code/precompute']);
addpath([release_root '/code/stats']);
addpath([release_root '/code/figures']);
addpath([release_root '/code/figures/panel_tools']);
addpath([release_root '/code/helpers']);

end

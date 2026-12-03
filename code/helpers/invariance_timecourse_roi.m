function [CC_roi, IC_roi, err, CC_boot_roi, IC_boot_roi] = invariance_timecourse_roi(CC, IC, S, elec_idx, varargin)

% Computes the CC and IC for a subset of electrodes and the bootstrapped error.
% INPUTS:
%   CC: [samples x electrodes]
%   IC: [samples x electrodes]
%   S: structure including electrode subject indices
%   elec_idx: electrode indices in ROI
% OUTPUTS:
%   CC_roi: averaged over electrodes in ROI [samples x 1]
%   IC_roi: averaged over electrodes in ROI [samples x 1]
%   err: [interval x samples x CC/IC] (formatted for plotting)

clear I;
I.nboots = 1000;
I.randseed = 1;
I = parse_optInputs_keyvalue(varargin, I);

% subject indices
si = S.subj_index(elec_idx);

% CC & IC
CC_roi = CC(:,elec_idx);
IC_roi = IC(:,elec_idx);

% bootstrapping across electrodes
CC_boot_roi = hierarch_bstrap(CC_roi', si, 'mean', I.nboots, 'randseed', I.randseed);
IC_boot_roi = hierarch_bstrap(IC_roi', si, 'mean', I.nboots, 'randseed', I.randseed);
CC_boot_err_roi = stderr_from_samples_withsub_corrected(CC_boot_roi)';
IC_boot_err_roi = stderr_from_samples_withsub_corrected(IC_boot_roi)';
err = cat(3,CC_boot_err_roi',IC_boot_err_roi');

% average over electrodes
CC_roi = mean(CC_roi,2);
IC_roi = mean(IC_roi,2);

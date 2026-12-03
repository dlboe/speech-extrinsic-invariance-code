function r = boot_invar(CC, IC, subj_index, elec, t, t_lim, nboot)
% boot_invar - hierarchical-bootstrap distribution of the group IC/CC ratio
% (mean IC over 0<t<t_lim divided by mean CC). CC and IC are each
% resampled with randseed 1, so the same participants/electrodes are drawn
% for both.
Q = figure_params();
CCb = hierarch_bstrap(CC(:,elec)', subj_index(elec), 'mean', nboot, 'randseed', Q.randseed);
ICb = hierarch_bstrap(IC(:,elec)', subj_index(elec), 'mean', nboot, 'randseed', Q.randseed);
tw = t > 0 & t < t_lim;
r = mean(ICb(:,tw),2) ./ mean(CCb(:,tw),2);
end

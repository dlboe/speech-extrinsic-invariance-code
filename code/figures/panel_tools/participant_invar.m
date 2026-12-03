function [ratio, subj, n_elec, ic_mean, cc_mean] = participant_invar(CC, IC, S, elec, t, t_lim)
% participant_invar - per-participant IC/CC ratio, for the dots overlaid on
% the group estimates. Same estimator as the group ratio (mean IC over
% 0<t<t_lim divided by mean CC), applied to each participant's electrodes in
% the group. Repeated entries in elec (e.g. matched sets drawn with
% replacement) are kept, exactly as they enter the group ratio. Participants
% whose mean CC is at or below the CC floor get NaN (no dot), as for the
% bootstrap ratios (Methods).
Q = figure_params();
elec = elec(:);
tw = t > 0 & t < t_lim;
si = S.subj_index(elec);
[u, ~, g] = unique(si, 'stable');
ratio = nan(numel(u),1); n_elec = zeros(numel(u),1);
ic_mean = nan(numel(u),1); cc_mean = nan(numel(u),1);
for k = 1:numel(u)
    e = elec(g == k);
    n_elec(k) = numel(e);
    cc_mean(k) = mean(mean(CC(tw, e), 2));
    ic_mean(k) = mean(mean(IC(tw, e), 2));
    if cc_mean(k) > Q.cc_floor, ratio(k) = ic_mean(k) / cc_mean(k); end
end
subj = reshape(S.all_subjid(u), [], 1);
end

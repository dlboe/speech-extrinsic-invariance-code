function T = boot_test(d_boot, observed, label, varargin)
% boot_test - summarise a bootstrap distribution of a difference.
% p = 2*min(P(d<=0), P(d>=0)), the rule used throughout the paper; when no
% sample lies on the far side of zero, p is reported as a bound 2/nboot.
I.comparison = ''; I.where = ''; I.units = 'difference in IC/CC ratio'; I.n = '';
I.p_multiplier = 1;   % Bonferroni factor (1 = none)
I.reported = true;
I = parse_optInputs_keyvalue(varargin, I);
nb = numel(d_boot);
T.label = label; T.where = I.where; T.comparison = I.comparison; T.units = I.units;
T.test = 'hierarchical bootstrap (participants, then electrodes within participant)';
T.observed = observed; T.boot_mean = mean(d_boot);
T.ci95 = prctile(d_boot, [2.5 97.5]);
T.n_far = min(sum(d_boot<=0), sum(d_boot>=0));
T.p = 2*T.n_far/nb;
T.p_bound = T.n_far == 0;
T.nboot = nb;
T.p_multiplier = I.p_multiplier;
T.p_adj = min(1, T.p*I.p_multiplier);
T.n = I.n; T.reported = I.reported;
T.string = format_stat(T);
end

function stats_extra(P)
% stats_extra - statistics that are not saved by the figure scripts:
%   1. pairwise differences between variation types WITHIN each electrode
%      group: per-type hierarchical bootstrap of the group IC/CC ratio
%      (0-500 ms) with randseed 1, so the same participants/electrodes are
%      drawn for every type (paired); difference of bootstrap ratios;
%      p = 2*min(P(d<=0), P(d>=0)), Bonferroni-corrected for the 3 pairs.
%   2. descriptive medians quoted in Results (latency, distance, int. window).
%   3. posterior summaries of the LME without random slopes (Results).
setup_paths();
Q = figure_params();
S = P.S; t = P.t; t_lim = P.t_lim;
ss = P.speech_sel_elec(:); ns = P.non_sel_elec(:);
vts = {'background', 'reverb', 'filter'};
CCv = cell(1,3); ICv = cell(1,3);
for i = 1:3
    CCv{i} = ccc_pair_wrapper(S.SLR, {'normal','fast','slow'}, S.stim_names, 'experiment', S.experiment_names{2}, 'vartype', vts(i));
    ICv{i} = ccc_pair_wrapper(S.SLR, {'normal-variation','fast-variation','slow-variation'}, S.stim_names, 'experiment', S.experiment_names{2}, 'vartype', vts(i));
end
tests = {};
grp = {ss, 'speech-selective'; ns, 'non-selective'};
pairs = [1 2; 1 3; 2 3];
for g = 1:2
    e = grp{g,1};
    obs = cellfun(@(c, ic) compute_invariance_metric(mean(c(:,e),2), mean(ic(:,e),2), t, t_lim), CCv, ICv);
    for nb = [Q.nboot_plot, Q.nboot_test]
        B = nan(nb, 3);
        for i = 1:3, B(:,i) = boot_invar(CCv{i}, ICv{i}, S.subj_index, e, t, t_lim, nb); end
        for k = 1:3
            a = pairs(k,1); b = pairs(k,2);
            T = boot_test(B(:,a) - B(:,b), obs(a) - obs(b), sprintf('vartype within %s: %s - %s', grp{g,2}, vts{a}, vts{b}), ...
                'where', 'Results text (Fig. 2c) and Supp. Fig. 2', 'p_multiplier', 3, ...
                'comparison', sprintf('%s electrodes: IC/CC ratio, %s minus %s (paired bootstrap)', grp{g,2}, vts{a}, vts{b}), ...
                'n', sprintf('n = %d %s electrodes from %d participants', numel(e), grp{g,2}, numel(unique(S.subj_index(e)))));
            tests{end+1} = T; %#ok<AGROW>
        end
    end
    fprintf('%s group ratios: background %.3f, reverb %.3f, filter %.3f\n', grp{g,2}, obs);
end
for k = 1:numel(tests)
    s = tests{k};
    fprintf('%-60s nboot=%5d obs=%+.4f bootmean=%+.4f CI95=[%+.4f %+.4f] p=%.5f far=%d padj=%.5f\n', ...
        s.label, s.nboot, s.observed, s.boot_mean, s.ci95, s.p, s.n_far, s.p_adj);
end
% posterior summaries of the LME without random participant slopes
% (quoted in the Results text, not shown in a figure)
lme_dir = [P.project_directory '/LME/no_slopes'];
names = {'alpha_s', 'alpha_h_dist', 'alpha_h_lat'};
labels = {'speech selectivity', 'distance from PAC', 'response latency'};
vals = cell(1,3);
for i = 1:3, L = load(fullfile(lme_dir, [names{i} '.mat'])); vals{i} = L.values(:); end
[~, lme] = posterior_table(vals, labels, names);
for i = 1:3
    lme{i}.label = ['LME, no random slopes: ' labels{i}];
    lme{i}.where = 'Results text (model without random slopes)';
    fprintf('%-60s %s\n', lme{i}.label, lme{i}.string);
end
tests = [tests, lme];
stats_save('extra', tests);
% descriptive medians (Results: "median response latency: 80 vs. 60 ms; distance: 25 vs. 17 mm;
% integration window: 159 vs. 96 ms")
r = P.delay_reliable(:); iw = P.int_win(:); d = S.te11_dist(:);
fprintf('median latency (reliable): speech-sel %.0f ms (n=%d), non-sel %.0f ms (n=%d)\n', ...
    1000*median(P.delay_all(ss(r(ss)))), sum(r(ss)), 1000*median(P.delay_all(ns(r(ns)))), sum(r(ns)));
fprintf('median latency (all): speech-sel %.0f ms, non-sel %.0f ms\n', 1000*median(P.delay_all(ss)), 1000*median(P.delay_all(ns)));
fprintf('median distance: speech-sel %.1f mm, non-sel %.1f mm\n', median(d(ss)), median(d(ns)));
fprintf('median integration window: speech-sel %.0f ms (n=%d), non-sel %.0f ms (n=%d)\n', ...
    1000*median(iw(ss), 'omitnan'), sum(isfinite(iw(ss))), 1000*median(iw(ns), 'omitnan'), sum(isfinite(iw(ns))));
end

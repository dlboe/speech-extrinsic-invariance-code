function [T, tests] = posterior_table(vals, labels, names)
% posterior_table - posterior median, 50% and 95% central intervals per
% fixed effect, plus the fraction of the posterior below zero.
n = numel(vals);
T = table(); tests = {};
for i = 1:n
    v = vals{i};
    p = prctile(v, [2.5 25 50 75 97.5]);
    T = [T; table(labels(i), names(i), numel(v), p(3), p(2), p(4), p(1), p(5), mean(v < 0), 'VariableNames', ...
        {'predictor','parameter','n_posterior_samples','median','q25','q75','q2_5','q97_5','posterior_fraction_below_0'})]; %#ok<AGROW>
    s.label = ['LME ' labels{i}]; s.test = 'Bayesian hierarchical LME (JAGS)'; s.median = p(3); s.ci95 = p([1 5]);
    s.ci50 = p([2 4]); s.n_samples = numel(v); s.frac_below0 = mean(v < 0);
    s.string = sprintf('posterior median = %.3f, 95%% central interval = [%.3f, %.3f]', p(3), p(1), p(5));
    tests{end+1} = s; %#ok<AGROW>
end
end

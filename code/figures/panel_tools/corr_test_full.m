function T = corr_test_full(x, y, label, where, comparison)
% corr_test_full - Spearman correlation in full reporting format.
% 95% CI via Fisher z with the Fieller-Hartley-Pearson variance 1.06/(n-3)
% for Spearman's rho; r and p are from corr(..., 'Type', 'Spearman').
x = x(:); y = y(:); k = isfinite(x) & isfinite(y); x = x(k); y = y(k);
n = numel(x);
[r, p] = corr(x, y, 'Type', 'Spearman');
z = atanh(r); se = sqrt(1.06/(n-3));
T.label = label; T.where = where; T.comparison = comparison;
T.test = 'Spearman rank correlation (two-sided)';
T.r = r; T.df = n - 2; T.n = n; T.p = p; T.ci95 = tanh(z + [-1 1]*1.96*se);
T.string = sprintf('r_s(%d) = %.2f, p = %s, 95%% CI = [%.2f, %.2f]', n-2, r, pfmt(p), T.ci95(1), T.ci95(2));
end
function s = pfmt(p)
if p < 0.001, s = sprintf('%.1e', p); else, s = sprintf('%.3f', p); end
end

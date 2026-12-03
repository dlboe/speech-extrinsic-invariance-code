function s = format_stat(T)
% format_stat - paste-ready result string.
if T.p_bound
    pstr = sprintf('p < %s', fmtp(2*T.p_multiplier/T.nboot));
else
    pstr = sprintf('p = %s', fmtp(T.p_adj));
end
if T.p_multiplier > 1, pstr = [pstr sprintf(' (Bonferroni-corrected, x%d)', T.p_multiplier)]; end
s = sprintf('%s = %.2f, 95%% CI = [%.2f, %.2f], %s', T.units, T.observed, T.ci95(1), T.ci95(2), pstr);
end
function s = fmtp(p)
if p >= 0.01, s = sprintf('%.2f', p); elseif p >= 0.001, s = sprintf('%.3f', p); else, s = sprintf('%.4f', p); end
end

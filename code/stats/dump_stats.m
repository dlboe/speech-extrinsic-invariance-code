function dump_stats(~)
% dump_stats - print every saved test/summary (for checking against the manuscript)
setup_paths();
d = dir([pkg_dirs().stats '/tests_*.mat']);
for f = 1:numel(d)
    L = load(fullfile(d(f).folder, d(f).name));
    fprintf('\n##### %s\n', d(f).name);
    for k = 1:numel(L.tests)
        s = L.tests{k};
        if isfield(s, 'nboot')
            fprintf('%-40s nboot=%5d obs=%+.4f bootmean=%+.4f CI95=[%+.4f %+.4f] p=%.5f far=%d bound=%d padj=%.5f\n   %s\n   %s\n', ...
                s.label, s.nboot, s.observed, s.boot_mean, s.ci95, s.p, s.n_far, s.p_bound, s.p_adj, s.n, s.string);
        elseif isfield(s, 'r')
            fprintf('%-40s %s (n=%d)\n', s.label, s.string, s.n);
        elseif isfield(s, 'median')
            fprintf('%-40s %s  50%%=[%.4f %.4f] P(<0)=%.4f\n', s.label, s.string, s.ci50, s.frac_below0);
        else
            disp(s);
        end
    end
end
end

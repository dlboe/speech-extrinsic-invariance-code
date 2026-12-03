function supp1_permutation_tests(P)
% supp1_permutation_tests - Supp. Fig. 1: CC and IC of each electrode group
% against a permutation null (words of the second context shuffled, 1,000
% permutations). The shaded band is the central 68% of the null
% distribution; marks show time points where the group CC/IC exceeds the
% null (Gaussian fit to the null, two-sided p < 1e-5).
% The permutation nulls are computed once and cached. The permutations are
% not seeded, so recomputing them gives a slightly different null; the
% cached file in the data release reproduces the published figure.
setup_paths();
figure_directory = [pkg_dirs().figures '/supp1'];
sd_reset('Supp Fig 1');
S = P.S; t = P.t; linecols = cmap_from_name('line-colors');
nperms = 1000;
perm_file = [P.project_directory '/significance-permtests/results_' num2str(nperms) 'perms.mat'];
if ~exist(perm_file, 'file')
    [CC,~,~,~,~,CC_perm] = ccc_pair_wrapper(S.SLR, {'normal','fast','slow'}, ...
        S.stim_names, 'vartype', {'background', 'reverb', 'filter'}, 'permtest', true, 'nperm', nperms);
    [IC,~,~,~,~,IC_perm] = ccc_pair_wrapper(S.SLR, {'normal-variation','fast-variation','slow-variation'}, ...
        S.stim_names, 'vartype', {'background', 'reverb', 'filter'}, 'permtest', true, 'nperm', nperms);
    save(mkpdir(perm_file), 'CC', 'IC', 'CC_perm', 'IC_perm', '-v7.3');
end
L = load(perm_file, 'CC', 'IC', 'CC_perm', 'IC_perm');
assert(max(abs(L.CC(:) - P.CC(:)), [], 'omitnan') < 1e-10, 'cached permutation CC does not match current CC');
grp = {P.speech_sel_elec(:), 'Speech-selective'; P.non_sel_elec(:), 'Non-selective'};
tests = {};
for g = 1:2
    xi = grp{g,1};
    CCm = mean(L.CC(:,xi),2); ICm = mean(L.IC(:,xi),2);
    CCp = squeeze(mean(L.CC_perm(:,xi,:),2)); ICp = squeeze(mean(L.IC_perm(:,xi,:),2));
    CC_lp = sig_via_null_gaussfit(CCm, CCp'); IC_lp = sig_via_null_gaussfit(ICm, ICp');
    CCb = ci68(CCp'); ICb = ci68(ICp');
    figh = figure('Visible', 'off');
    plot_timecourses([CCm, ICm], 't', t, 'linenames', {'CC','IC'}, 'figh', figh, 'linewidth', 5, 'xlim', [-0.2 1], ...
        'xlines_black', 0, 'ylines_black', 0, 'ylines', 0.2:0.2:1, 'ylines_color', [0.8 0.8 0.8], 'ylines_style', {'--'}, ...
        'color', linecols([1,2],:), 'xlabel', 'Time from onset of shared speech information (s)', 'ylabel', 'Correlation', ...
        'title', grp{g,2}, 'fontsize', 14);
    patch([t; flip(t)], [CCb(1,:)'; flip(CCb(2,:)')], linecols(1,:), 'FaceAlpha', 0.2, 'EdgeColor', 'none');
    patch([t; flip(t)], [ICb(1,:)'; flip(ICb(2,:)')], linecols(2,:), 'FaceAlpha', 0.2, 'EdgeColor', 'none');
    % significant time points drawn as line segments so they export as vector lines
    seg_line(t, CC_lp > 5, -0.018, linecols(1,:)); seg_line(t, IC_lp > 5, -0.02, linecols(2,:));
    save_panel(figh, [figure_directory '/' grp{g,2} '_' num2str(nperms) 'perms']); close(figh);
    T = tc_table(t, {'CC','IC'}, [CCm, ICm]);
    T.CC_null_CI68_lower = CCb(1,:)'; T.CC_null_CI68_upper = CCb(2,:)';
    T.IC_null_CI68_lower = ICb(1,:)'; T.IC_null_CI68_upper = ICb(2,:)';
    T.CC_signed_log10p = CC_lp(:); T.IC_signed_log10p = IC_lp(:);
    T.CC_significant = CC_lp(:) > 5; T.IC_significant = IC_lp(:) > 5;
    sd_add('Supp Fig 1', 'Supp Fig 1', sprintf(['%s electrodes (n = %d): mean CC and IC, central 68%% of the ' ...
        '1,000-permutation null, and per-time-point significance (signed -log10 p from a Gaussian fit to the null; ' ...
        'marked when > 5, i.e. p < 1e-5)'], grp{g,2}, numel(xi)), T);
    s.label = ['Supp Fig 1 ' grp{g,2}]; s.test = 'permutation test (1,000 permutations), Gaussian fit to null, per time point';
    s.n_sig_CC = sum(CC_lp > 5); s.n_sig_IC = sum(IC_lp > 5); s.n_timepoints = numel(t);
    s.first_sig_CC_s = t(find(CC_lp > 5, 1)); s.first_sig_IC_s = t(find(IC_lp > 5, 1));
    s.min_p_CC = 10^-max(CC_lp); s.min_p_IC = 10^-max(IC_lp);
    tests{end+1} = s; %#ok<AGROW>
end
stats_save('supp1', tests);
fprintf('supp1_permutation_tests: done.\n');
end

function seg_line(t, sig, y, col)
% draw runs of significant time points as horizontal segments
d = diff([0; sig(:); 0]); on = find(d == 1); off = find(d == -1) - 1;
for k = 1:numel(on)
    dt = t(2) - t(1);
    plot([t(on(k)) - dt/2, t(off(k)) + dt/2], [y y], '-', 'Color', col, 'LineWidth', 2);
end
end

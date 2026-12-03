function supp2_vartype_barplot(P)
% supp2_vartype_barplot - Supp. Fig. 2 (invariance by variation type):
% speech-selective vs non-selective electrodes, separately for each variation
% type (reverb, background, spectral; v2 experiment), with central 68%
% intervals and participant dots. Tests use 10,000 bootstrap samples and are
% Bonferroni-corrected for the three variation types (x3); significance
% brackets use the corrected p.
setup_paths();
Q = figure_params();
figure_directory = [pkg_dirs().figures '/supp2'];
sd_reset('Supp Fig 2');
S = P.S; t = P.t; t_lim = P.t_lim;
ss = P.speech_sel_elec(:); ns = P.non_sel_elec(:);
vts = {'reverb', 'background', 'filter'}; vlab = {'Reverb.', 'Background', 'Spec. Var.'};
tests = {};
figh = figure('Position', [100 100 400 300], 'Visible', 'off'); ax = gca; hold on;
allv = []; BT = table(); PT = table(); ET = table();
for i = 1:3
    CC_v = ccc_pair_wrapper(S.SLR, {'normal','fast','slow'}, S.stim_names, 'experiment', S.experiment_names{2}, 'vartype', vts(i));
    IC_v = ccc_pair_wrapper(S.SLR, {'normal-variation','fast-variation','slow-variation'}, S.stim_names, 'experiment', S.experiment_names{2}, 'vartype', vts(i));
    h = [compute_invariance_metric(mean(CC_v(:,ss),2), mean(IC_v(:,ss),2), t, t_lim), ...
         compute_invariance_metric(mean(CC_v(:,ns),2), mean(IC_v(:,ns),2), t, t_lim)];
    bss = boot_invar(CC_v, IC_v, S.subj_index, ss, t, t_lim, Q.nboot_plot);
    bns = boot_invar(CC_v, IC_v, S.subj_index, ns, t, t_lim, Q.nboot_plot);
    for nb = [Q.nboot_plot, Q.nboot_test]
        if nb == Q.nboot_plot, d = bss - bns;
        else, d = boot_invar(CC_v, IC_v, S.subj_index, ss, t, t_lim, nb) - boot_invar(CC_v, IC_v, S.subj_index, ns, t, t_lim, nb);
        end
        tests{end+1} = boot_test(d, h(1) - h(2), ['Supp Fig 2 ' vts{i}], 'where', 'Results; Fig. 2C (bottom), Supp. Fig. 2', ...
            'comparison', sprintf('speech-selective vs non-selective, IC/CC ratio, %s only (v2 experiment)', vts{i}), ...
            'p_multiplier', 3, 'n', sprintf('n = %d speech-selective electrodes (%d participants), %d non-selective (%d participants), v2 experiment', ...
            numel(ss), numel(unique(S.subj_index(ss))), numel(ns), numel(unique(S.subj_index(ns))))); %#ok<AGROW>
    end
    T = tests{end};
    [rs, s1, n1, ic1, cc1] = participant_invar(CC_v, IC_v, S, ss, t, t_lim);
    [rn, s2, n2, ic2, cc2] = participant_invar(CC_v, IC_v, S, ns, t, t_lim);
    c1 = ci68(bss); c2 = ci68(bns);
    plot_estimate_dots(ax, i-0.18, h(1), c1, rs, n1 .* cc1, 'fill', [0 0 0], 'dotcolor', Q.gray_speech, 'halfwidth', 0.15, 'cap', Q.cap_shared, 'fontsize', 16, 'scale', 1.7);
    plot_estimate_dots(ax, i+0.18, h(2), c2, rn, n2 .* cc2, 'fill', [0.7 0.7 0.7], 'dotcolor', Q.gray_nonsel, 'halfwidth', 0.15, 'cap', Q.cap_shared, 'fontsize', 16, 'scale', 1.7);
    allv = [allv; rs; rn; c1; c2]; %#ok<AGROW>
    marks(i) = struct('x', i, 'lab', sig_label(T.p_adj, T.p_bound)); %#ok<AGROW>
    BT = [BT; table(vts([i;i])', {'speech-selective';'non-selective'}, h', [c1(1); c2(1)], [c1(2); c2(2)], ...
        'VariableNames', {'variation_type','group','IC_CC_ratio','CI68_lower','CI68_upper'})]; %#ok<AGROW>
    PT = [PT; table([s1; s2], [repmat({'speech-selective'}, numel(s1), 1); repmat({'non-selective'}, numel(s2), 1)], ...
        repmat(vts(i), numel(s1)+numel(s2), 1), [n1; n2], [cc1; cc2], [ic1; ic2], [rs; rn], [n1.*cc1; n2.*cc2], ...
        [n1.*cc1/sum(n1.*cc1); n2.*cc2/sum(n2.*cc2)], 'VariableNames', ...
        {'participant','group','variation_type','n_electrodes','mean_CC_0_500ms','mean_IC_0_500ms','IC_CC_ratio','weight_summed_CC','weight_share'})]; %#ok<AGROW>
    tw = t > 0 & t < t_lim;
    E = elec_table(P, [ss; ns], 'x'); E.group = [repmat({'speech-selective'}, numel(ss), 1); repmat({'non-selective'}, numel(ns), 1)];
    E.variation_type = repmat(vts(i), height(E), 1);
    E.mean_CC_0_500ms = mean(CC_v(tw, [ss; ns]), 1)'; E.mean_IC_0_500ms = mean(IC_v(tw, [ss; ns]), 1)';
    E.IC_CC_ratio = E.mean_IC_0_500ms ./ E.mean_CC_0_500ms; E.IC_CC_ratio(E.mean_CC_0_500ms <= Q.cc_floor) = NaN;
    ET = [ET; E(:, {'participant','electrode','group','variation_type','mean_CC_0_500ms','mean_IC_0_500ms','IC_CC_ratio'})]; %#ok<AGROW>
end
ybr = estimate_axes(ax, allv, Q.cap_shared);   % same 0-1.2 y-axis as the main figures
for i = 1:3, sig_bracket(ax, i-0.18, i+0.18, ybr, marks(i).lab, 'fontsize', 22, 'linewidth', 1.5*1.7); end   % 22 pt is ~7 pt in the final figure; line width 1.7x larger because this panel is exported about twice as large as the main-figure panels
xlim([0.4 3.6]);
set(ax, 'xtick', 1:3, 'XTickLabel', vlab, 'FontSize', 22, 'LabelFontSizeMultiplier', 1, 'LineWidth', 0.5*1.7);   % 22 pt, axis label same size (Nature 5-7 pt at 88 mm)
 ylabel('Invariance (IC/CC)'); set(figh, 'color', 'w');
save_panel(figh, [figure_directory '/vartype_invariance_barplot'], 'clean', false); close(figh);
sd_add('Supp Fig 2', 'Supp Fig 2', 'group IC/CC ratio per variation type (black line) and central 68% bootstrap interval (band)', BT);
sd_add('Supp Fig 2', 'Supp Fig 2', 'per-participant IC/CC ratios (dots); dot area ~ sqrt(weight); group ratio = weighted mean of participant ratios', PT);
sd_add('Supp Fig 2', 'Supp Fig 2', 'per-electrode values per variation type (v2 experiment)', ET);
stats_save('supp2', tests);
fprintf('supp2_vartype_barplot: done.\n');
end

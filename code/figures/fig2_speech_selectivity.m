function fig2_speech_selectivity(P)
% fig2_speech_selectivity - Figure 2 panels B-F: electrode maps (B), CC/IC
% timecourses of speech-selective and non-selective electrodes (C), and
% invariance of speech-selective electrodes vs non-selective electrodes
% matched on distance, response latency or integration window (D-F).
%   - group IC/CC ratios shown with central 68% bootstrap intervals and
%     per-participant IC/CC dots
%   - significance tests use 10,000 bootstrap samples (1,000-sample results
%     are also saved for comparison)
%   - every panel saved as PNG + vector PDF; Source Data blocks registered
% Fig 2A (natural-sound rasters) is made by naturalsound_plots.m.

setup_paths();
Q = figure_params();
figure_directory = [pkg_dirs().figures '/fig2'];
sd_reset('Fig 2');
tests = {};

S = P.S; t = P.t; CC = P.CC; IC = P.IC; n_elec = P.n_elec;
ss_all = P.speech_sel_elec(:); ns_all = P.non_sel_elec(:);
t_lim = P.t_lim;
line_width = 5; linecols = cmap_from_name('line-colors');
tc_opts = {'linewidth', line_width, 'xlim', [-0.2 1], 'xlines_black', 0, 'ylines_black', 0, ...
    'ylines', 0.2:0.2:1, 'ylines_color', [0.8 0.8 0.8], 'ylines_style', {'--'}, 'color', linecols([1,2],:)};

%% Panel B: circle maps

hemis = {'rh','lh'};
grp = struct('name', {'speech-selective','non-selective'}, 'elec', {ss_all, ns_all}, ...
    'thresh', {P.thresh_sel, P.thresh_nonsel});
for g = 1:2
    xi = grp(g).elec;
    for h = 1:2
        figh = figure('Visible', 'off');
        plot_circle_map_from_coord(ones(size(xi)), S.fsav_verts(xi), S.hemis(xi), hemis{h}, ...
            'cmap', 'parula', 'radmm', 3, 'range', [-1 1], 'figh', figh);
        save_panel(figh, [figure_directory '/circle-maps/' grp(g).name '-' num2str(grp(g).thresh) ...
            '_' num2str(n_elec) '-elec_' hemis{h}], 'clean', false, 'vector', false);
        close(figh);
    end
    sd_add('Fig 2', 'Fig 2b', ['electrode locations, ' grp(g).name], ...
        [elec_table(P, xi, grp(g).name), coord_table(P, xi)]);
end

%% Panel C (top): CC/IC timecourses, speech-selective and non-selective

[CC_ss, IC_ss, err_ss] = invariance_timecourse_roi(CC, IC, S, ss_all);
[CC_ns, IC_ns, err_ns] = invariance_timecourse_roi(CC, IC, S, ns_all);
tc = {CC_ss, IC_ss, err_ss, ['speech-selective_thresh' num2str(P.thresh_sel)], 'speech-selective'; ...
      CC_ns, IC_ns, err_ns, ['non-selective_thresh' num2str(P.thresh_nonsel)], 'non-selective'};
for k = 1:2
    figh = figure('Visible', 'off');
    plot_timecourses([tc{k,1}, tc{k,2}], 't', t, 'linenames', {'CC','IC'}, 'figh', figh, 'err', tc{k,3}, tc_opts{:});
    save_panel(figh, [figure_directory '/timecourses/' tc{k,4}]); close(figh);
    sd_add('Fig 2', 'Fig 2c', ['CC and IC timecourses, ' tc{k,5} ' (mean across electrodes; bounds = central 68% bootstrap interval)'], ...
        tc_table(t, {'CC','IC'}, [tc{k,1}, tc{k,2}], tc{k,3}));
end

% overall speech-selective vs non-selective test (reported for Fig 2C)
invar_ss = compute_invariance_metric(CC_ss, IC_ss, t, t_lim);
invar_ns = compute_invariance_metric(CC_ns, IC_ns, t, t_lim);
for nb = [Q.nboot_plot, Q.nboot_test]
    d = boot_invar(CC, IC, S.subj_index, ss_all, t, t_lim, nb) - boot_invar(CC, IC, S.subj_index, ns_all, t, t_lim, nb);
    T = boot_test(d, invar_ss - invar_ns, 'Fig 2c overall', 'where', 'Results; Fig. 2C', ...
        'comparison', 'speech-selective vs non-selective electrodes, IC/CC ratio (0-500 ms)', ...
        'n', n_str(S, ss_all, 'speech-selective', ns_all, 'non-selective'));
    tests{end+1} = T; %#ok<AGROW>
end
T2c = tests{end};
% significance annotation for Fig 2C (separate text panel, shown between the two timecourse panels)
annotation_panel([figure_directory '/annotations/fig2c_speech-sel-vs-non-sel'], ...
    {sprintf('Speech-sel. vs. non-sel. IC/CC: %s', sig_label(T2c.p, T2c.p_bound))});
sd_add('Fig 2', 'Fig 2c', 'group IC/CC ratios (0-500 ms) used for the speech-selective vs non-selective test', ...
    table({'speech-selective';'non-selective'}, [invar_ss; invar_ns], 'VariableNames', {'group','IC_CC_ratio'}));
sd_add('Fig 2', 'Fig 2c', 'per-electrode values, speech-selective', elec_table(P, ss_all, 'speech-selective'));
sd_add('Fig 2', 'Fig 2c', 'per-electrode values, non-selective', elec_table(P, ns_all, 'non-selective'));

%% Panel C (bottom): speech-selective timecourses per variation type

variation_types = {'background', 'reverb', 'filter'};
for i = 1:numel(variation_types)
    CC_v = ccc_pair_wrapper(S.SLR, {'normal', 'fast', 'slow'}, S.stim_names, ...
        'experiment', S.experiment_names{2}, 'vartype', variation_types(i));
    IC_v = ccc_pair_wrapper(S.SLR, {'normal-variation', 'fast-variation', 'slow-variation'}, S.stim_names, ...
        'experiment', S.experiment_names{2}, 'vartype', variation_types(i));
    [CC_v_ss, IC_v_ss, err_v_ss] = invariance_timecourse_roi(CC_v, IC_v, S, ss_all);
    figh = figure('Visible', 'off');
    plot_timecourses([CC_v_ss, IC_v_ss], 't', t, 'linenames', {'CC','IC'}, 'figh', figh, 'err', err_v_ss, tc_opts{:});
    save_panel(figh, [figure_directory '/timecourses/speech-selective_' variation_types{i}]); close(figh);
    sd_add('Fig 2', 'Fig 2c', ['CC and IC timecourses, speech-selective, ' variation_types{i} ' only'], ...
        tc_table(t, {'CC','IC'}, [CC_v_ss, IC_v_ss], err_v_ss));
end

%% Panels D-F: matched electrode sets

% vname: internal key (file names, cached matched sets); dname: name used in
% plot labels and Source Data (delay is called response latency in the paper)
M(1).vname='delay';    M(1).dname='latency';  M(1).logt=1; M(1).label='response latency';   M(1).unit='ms'; M(1).scale=1000; M(1).quant_all=P.delay_all(:); M(1).elec_mask=P.delay_reliable(:);
M(2).vname='distance'; M(2).dname='distance'; M(2).logt=0; M(2).label='distance';           M(2).unit='mm'; M(2).scale=1;    M(2).quant_all=S.te11_dist(:);      M(2).elec_mask=true(n_elec,1);
M(3).vname='int_win';  M(3).dname='int_win';  M(3).logt=1; M(3).label='integration window'; M(3).unit='ms'; M(3).scale=1000; M(3).quant_all=P.int_win(:);   M(3).elec_mask=~isnan(P.int_win(:));
panel = struct('distance', 'Fig 2d', 'delay', 'Fig 2e', 'int_win', 'Fig 2f');

elecgroup_file = [P.project_directory '/electrode-groups/electrode-groups_speech-sel-' num2str(P.thresh_sel) ...
    '_non-sel-' num2str(P.thresh_nonsel) '_' num2str(n_elec) '-elec.mat'];
MM = load(elecgroup_file);

bars = struct('vname', {}, 'h', {}, 'ci', {}, 'dots', {});
for v = 1:numel(M)
    vn = M(v).vname; dn = M(v).dname; mask = M(v).elec_mask; pn = panel.(vn);
    ss = ss_all(mask(ss_all)); ns = ns_all(mask(ns_all));
    % Matched non-selective set: for each speech-selective electrode, the
    % non-selective electrode closest in this variable at the same quantile
    % (match_distribution_hist; deterministic). Reused from the electrode-group
    % file if it was built from this same speech-selective reference set.
    if ~(isfield(MM, [vn '_matched_elec']) && isequal(MM.([vn '_matched_ref'])(:), ss(:)))
        q_ss = M(v).quant_all(ss); q_ns = M(v).quant_all(ns);
        if M(v).logt, q_ss = log(q_ss); q_ns = log(q_ns); end
        [~, idx] = match_distribution_hist(q_ss, q_ns);
        MM.([vn '_matched_elec']) = ns(idx);
        MM.([vn '_matched_ref']) = ss(:);
        save(elecgroup_file, '-struct', 'MM', '-append');
        fprintf('%s-matched set built: %d matched to %d speech-selective electrodes\n', vn, numel(idx), numel(ss));
    end
    me = MM.([vn '_matched_elec'])(:);

    [CC_r, IC_r] = invariance_timecourse_roi(CC, IC, S, ss);
    invar_ref = compute_invariance_metric(CC_r, IC_r, t, t_lim);
    [CC_m, IC_m] = invariance_timecourse_roi(CC, IC, S, me);
    invar_m = compute_invariance_metric(CC_m, IC_m, t, t_lim);

    b_ref = boot_invar(CC, IC, S.subj_index, ss, t, t_lim, Q.nboot_plot);
    b_m   = boot_invar(CC, IC, S.subj_index, me, t, t_lim, Q.nboot_plot);
    for nb = [Q.nboot_plot, Q.nboot_test]
        if nb == Q.nboot_plot, d = b_ref - b_m;
        else, d = boot_invar(CC, IC, S.subj_index, ss, t, t_lim, nb) - boot_invar(CC, IC, S.subj_index, me, t, t_lim, nb);
        end
        T = boot_test(d, invar_ref - invar_m, [pn ' ' vn '-matched'], 'where', ['Results; Fig. ' pn(5:end)], ...
            'comparison', sprintf('speech-selective vs %s-matched non-selective electrodes, IC/CC ratio', vn), ...
            'n', n_str(S, ss, 'speech-selective', me, [vn '-matched non-selective']));
        tests{end+1} = T; %#ok<AGROW>
    end
    Tv = tests{end};

    % histogram (left half of panel)
    q_ss = M(v).quant_all(ss); q_ns = M(v).quant_all(ns); q_m = M(v).quant_all(me);
    if M(v).logt, f = @log; else, f = @(x) x; end
    [N0, edges] = histcounts(f(q_ns), 10);
    ctr = (edges(1:end-1) + edges(2:end))/2;
    N1 = histcounts(f(q_ss), edges); N2 = histcounts(f(q_m), edges);
    figh = figure('Position', [1500 450 400 420], 'Visible', 'off');
    plot([edges(1) ctr], [0 N1], 'Color', [0 0 0], 'LineStyle', '-', 'LineWidth', 6); hold on;
    plot([edges(1) ctr], [0 N0], 'Color', [0.75 0.75 0.75], 'LineStyle', ':', 'LineWidth', 6);
    plot([edges(1) ctr], [0 N2], 'Color', [0.6 0.6 0.6], 'LineStyle', '-.', 'LineWidth', 6);
    legend({'speech-sel', 'non-sel', [dn '-matched']}); ylabel('# electrodes');
    xlabel(ifelse(M(v).logt, ['log(' M(v).label ', s)'], [M(v).label ' (' M(v).unit ')']));
    set(figh, 'color', 'w');
    save_panel(figh, [figure_directory '/histograms/' vn '-matched']); close(figh);
    edges_raw = ifelse(M(v).logt, exp(edges), edges) * M(v).scale;   % histogram bins are in log(s) for delay/int_win; convert edges back to raw units
    sd_add('Fig 2', pn, sprintf('histogram (left): number of electrodes per %s bin', M(v).label), ...
        table(edges_raw(1:end-1)', edges_raw(2:end)', N1', N0', N2', 'VariableNames', ...
        {['bin_lower_' M(v).unit], ['bin_upper_' M(v).unit], 'n_speech_selective', 'n_non_selective', ['n_' dn '_matched']}));

    % right half of panel: 68% interval, participant dots, significance bracket
    [r_m, s_m, n_m, ic_m, cc_m] = participant_invar(CC, IC, S, me, t, t_lim);
    [r_r, s_r, n_r, ic_r, cc_r] = participant_invar(CC, IC, S, ss, t, t_lim);
    ci_m = ci68(b_m); ci_r = ci68(b_ref);
    figh = figure('Position', [100 100 150 300], 'Visible', 'off'); ax = gca;
    % no bars: 68% band, CC-weighted participant dots, group-ratio line
    plot_estimate_dots(ax, 1, invar_m, ci_m, r_m, n_m .* cc_m, 'fill', [0.7 0.7 0.7], 'dotcolor', Q.gray_matched, 'cap', Q.cap_shared);
    plot_estimate_dots(ax, 2, invar_ref, ci_r, r_r, n_r .* cc_r, 'fill', [0 0 0], 'dotcolor', Q.gray_speech, 'cap', Q.cap_shared);
    ybr = estimate_axes(ax, [r_m; r_r; ci_m(:); ci_r(:)], Q.cap_shared);   % shared y-axis 0-1.2 for Fig 2D-F
    sig_bracket(ax, 1, 2, ybr, sig_label(Tv.p, Tv.p_bound), 'fontsize', 21.5);   % ~7 pt in the final figure, where this panel is shown at 32% of its exported size
    xlim([0.4 2.6]);
    set(ax, 'xtick', 1:2, 'XTickLabel', {[dn '-matched'], 'speech-sel'}, 'TickLabelInterpreter', 'none'); set(figh, 'color', 'w');
    save_panel(figh, [figure_directory '/elec-groups_invariance-metric_' vn '-matched-only']); close(figh);
    bars(end+1) = struct('vname', vn, 'h', [invar_m invar_ref], 'ci', [ci_m ci_r], 'dots', {{r_m, r_r}}); %#ok<AGROW>

    sd_add('Fig 2', pn, 'right: group IC/CC ratio (black line) and central 68% bootstrap interval (band)', ...
        table({[dn '-matched non-selective']; 'speech-selective'}, [invar_m; invar_ref], [ci_m(1); ci_r(1)], [ci_m(2); ci_r(2)], ...
        [numel(me); numel(ss)], [numel(unique(me)); numel(unique(ss))], [numel(s_m); numel(s_r)], ...
        'VariableNames', {'group','IC_CC_ratio','CI68_lower','CI68_upper','n_electrode_entries','n_unique_electrodes','n_participants'}));
    % check: the group ratio equals the CC-weighted mean of the participant values (printed for comparison)
    chk = [sum(n_m.*cc_m.*r_m, 'omitnan')/sum(n_m.*cc_m.*isfinite(r_m)), sum(n_r.*cc_r.*r_r, 'omitnan')/sum(n_r.*cc_r.*isfinite(r_r))];
    fprintf('%s: weighted mean of shown participants = %.4f / %.4f (group ratio %.4f / %.4f)\n', vn, chk, invar_m, invar_ref);
    sd_add('Fig 2', pn, 'right: per-participant IC/CC ratios (dots); dot area ~ sqrt(weight); group ratio = weighted mean of participant ratios', ...
        [part_table(s_m, [dn '-matched non-selective'], n_m, cc_m, ic_m, r_m); part_table(s_r, 'speech-selective', n_r, cc_r, ic_r, r_r)]);
    sd_add('Fig 2', pn, 'per-electrode values, speech-selective (reference set)', elec_table(P, ss, 'speech-selective'));
    sd_add('Fig 2', pn, 'per-electrode values, non-selective (pool for matching)', elec_table(P, ns, 'non-selective'));
    sd_add('Fig 2', pn, sprintf('per-electrode values, %s-matched non-selective (draw_count = times drawn)', dn), ...
        elec_table(P, me, [dn '-matched non-selective']));
end

stats_save('fig2', tests);
save([pkg_dirs().stats '/bars_fig2.mat'], 'bars');
fprintf('fig2_speech_selectivity: done.\n');
end

% ---------------------------------------------------------------------
function s = n_str(S, a, an, b, bn)
s = sprintf('n = %d %s electrodes (%d unique) from %d participants; n = %d %s electrodes (%d unique) from %d participants', ...
    numel(a), an, numel(unique(a)), numel(unique(S.subj_index(a))), numel(b), bn, numel(unique(b)), numel(unique(S.subj_index(b))));
end

function T = part_table(subj, grp, n, cc, ic, r)
T = table(subj, repmat({grp}, numel(subj), 1), n, cc, ic, r, n.*cc, n.*cc/sum(n.*cc), 'VariableNames', ...
    {'participant','group','n_electrode_entries','mean_CC_0_500ms','mean_IC_0_500ms','IC_CC_ratio', ...
     'weight_summed_CC','weight_share'});
end

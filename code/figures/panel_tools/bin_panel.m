function tests = bin_panel(P, vname, quant_all, edges, scale, unit, elec_mask, panel, figure_directory, sheet, sig_fontsize)
% bin_panel - invariance binned by a hierarchy measure (Fig 3C-D, Supp 8B).
% Binning and per-bin invariance come from binned_invariance.m; this adds
% the panel with central 68% intervals, participant dots, the
% bin-3-vs-bin-1 bracket, a 10,000-sample test, and Source Data. The
% 1,000-sample test is also saved for comparison.
if nargin < 11, sig_fontsize = 23; end   % asterisk font size; chosen so the asterisks are ~7 pt in the final figure
Q = figure_params();
S = P.S; t = P.t; t_lim = P.t_lim;
n_bins = 3;
[bin_elec, invar_bin, ~, invar_bstrap, bin_str] = binned_invariance(P, vname, quant_all, edges, scale, unit, ...
    elec_mask, [figure_directory '/bin-timecourses-not-in-paper'], n_bins);
close all;
bin_str = regexprep(bin_str, '^(\d+)-Inf(\w+)$', '>=$1 $2');   % label the open-ended last bin as '>=<lower edge> <unit>'

tests = {};
d1000 = invar_bstrap(:,3) - invar_bstrap(:,1);
d10k = boot_invar(P.CC, P.IC, S.subj_index, bin_elec{3}, t, t_lim, Q.nboot_test) - ...
       boot_invar(P.CC, P.IC, S.subj_index, bin_elec{1}, t, t_lim, Q.nboot_test);
nstr = strjoin(arrayfun(@(i) sprintf('bin %d (%s): n = %d electrodes from %d participants', i, bin_str{i}, ...
    numel(bin_elec{i}), numel(unique(S.subj_index(bin_elec{i})))), 1:n_bins, 'uni', 0), '; ');
for d = {d1000, d10k}
    tests{end+1} = boot_test(d{1}, invar_bin(3) - invar_bin(1), [panel ' ' vname ' bins'], 'where', ['Results; ' panel], ...
        'comparison', sprintf('%s bin 3 (%s) vs bin 1 (%s), IC/CC ratio', vname, bin_str{3}, bin_str{1}), 'n', nstr); %#ok<AGROW>
end
T = tests{end};

cols = repmat(linspace(0.9, 0.3, n_bins)', 1, 3);
figh = figure('Position', [100 100 350 300], 'Visible', 'off'); ax = gca;
ci = ci68(invar_bstrap);
dots = cell(1, n_bins); allv = ci(:);
PT = table();
for i = 1:n_bins
    [r, s, n, ic, cc] = participant_invar(P.CC, P.IC, S, bin_elec{i}, t, t_lim);
    dots{i} = r; allv = [allv; r]; %#ok<AGROW>
    plot_estimate_dots(ax, i, invar_bin(i), ci(:,i), r, n .* cc, 'fill', cols(i,:), 'cap', Q.cap_shared);
    fprintf('%s bin %d: weighted mean of shown participants = %.4f (group ratio %.4f)\n', vname, i, ...
        sum(n.*cc.*r, 'omitnan')/sum(n.*cc.*isfinite(r)), invar_bin(i));
    PT = [PT; table(s, repmat(bin_str(i), numel(s), 1), n, cc, ic, r, n.*cc, n.*cc/sum(n.*cc), 'VariableNames', ...
        {'participant','bin','n_electrodes','mean_CC_0_500ms','mean_IC_0_500ms','IC_CC_ratio','weight_summed_CC','weight_share'})]; %#ok<AGROW>
end
ybr = estimate_axes(ax, allv, Q.cap_shared);   % shared y-axis 0-1.2 for Fig 3C-D and Supp 8B
sig_bracket(ax, 1, 3, ybr, sig_label(T.p, T.p_bound), 'fontsize', sig_fontsize);   % 23 pt is ~7 pt in the final figure, where this panel is shown at 30% of its exported size
xlim([0.4 n_bins+0.6]);
set(ax, 'xtick', 1:n_bins, 'XTickLabel', bin_str, 'XTickLabelRotation', 30); set(figh, 'color', 'w');
save_panel(figh, [figure_directory '/elec-groups_invariance-metric_' vname '-bins']); close(figh);

qmax = cellfun(@(e) max(quant_all(e))*scale, bin_elec);
sd_add(sheet, panel, sprintf(['group IC/CC ratio (black line) per %s bin and central 68%% bootstrap interval (band) ' ...
    '(upper edge of the last bin is open; largest value in it = %.0f %s)'], vname, qmax(end), unit), ...
    table(bin_str(:), invar_bin(:), ci(1,:)', ci(2,:)', cellfun(@numel, bin_elec(:)), ...
    cellfun(@(e) numel(unique(S.subj_index(e))), bin_elec(:)), qmax(:), 'VariableNames', ...
    {'bin','IC_CC_ratio','CI68_lower','CI68_upper','n_electrodes','n_participants',['max_value_in_bin_' unit]}));
sd_add(sheet, panel, 'per-participant IC/CC ratios (dots); dot area ~ sqrt(weight); group ratio = weighted mean of participant ratios', PT);
E = table();
for i = 1:n_bins, E = [E; elec_table(P, bin_elec{i}, bin_str{i})]; end %#ok<AGROW>
sd_add(sheet, panel, 'per-electrode values (group = bin)', E);
save([pkg_dirs().stats '/bars_' vname '-bins.mat'], 'invar_bin', 'ci', 'dots', 'bin_str', 'invar_bstrap');
end

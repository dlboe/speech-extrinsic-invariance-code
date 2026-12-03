function [bin_elec, invar_bin, err_bin, invar_bstrap, bin_str] = binned_invariance(P, vname, quant_all, edges, scale, unit, elec_mask, figure_directory, n_bins)
% binned_invariance - bin electrodes by a hierarchy measure (using fixed
% edges, in the measure's raw units) and compute per-bin invariance
% strength + bootstrap CI, saving one timecourse plot per bin.
% Shared by fig3_hierarchy.m (distance, delay) and supp8_integration_window.m
% (integration window) so the binning logic isn't duplicated.

S = P.S; CC = P.CC; IC = P.IC; t = P.t; nboot = P.nboot; t_lim = P.t_lim;
line_width = 5; linecols = cmap_from_name('line-colors');

all_elec_v = (1:P.n_elec)';
all_elec_v = all_elec_v(elec_mask(all_elec_v));
q = quant_all(all_elec_v); q = q(:);

bin_idx = nan(numel(q), 1);
for i = 1:n_bins
    if i < n_bins
        in_bin = q >= edges(i) & q < edges(i+1);
    else
        in_bin = q >= edges(i) & q <= edges(i+1);
    end
    bin_idx(in_bin) = i;
end
n_in_range = sum(~isnan(bin_idx));
fprintf('%s: %d / %d electrodes fall within [%.0f-%.0f%s]\n', vname, n_in_range, numel(q), edges(1)*scale, edges(end)*scale, unit);
bin_str = arrayfun(@(i) sprintf('%d-%d%s', round(edges(i)*scale), round(edges(i+1)*scale), unit), 1:n_bins, 'uni', 0);

invar_bin = nan(1, n_bins);
err_bin = nan(1, n_bins);
invar_bstrap = nan(nboot, n_bins);
bin_elec = cell(1, n_bins);

for i = 1:n_bins
    xi = all_elec_v(bin_idx == i);
    bin_elec{i} = xi;
    fprintf('%s bin %d (%s): %d electrodes\n', vname, i, bin_str{i}, numel(xi));

    [CC_bin, IC_bin, err_tc] = invariance_timecourse_roi(CC, IC, S, xi);
    invar_bin(i) = compute_invariance_metric(CC_bin, IC_bin, t, t_lim);

    CC_boot = hierarch_bstrap(CC(:,xi)', S.subj_index(xi), 'mean', nboot, 'randseed', 1);
    IC_boot = hierarch_bstrap(IC(:,xi)', S.subj_index(xi), 'mean', nboot, 'randseed', 1);
    invar_bstrap(:,i) = mean(IC_boot(:,t>0 & t<t_lim),2) ./ mean(CC_boot(:,t>0 & t<t_lim),2);
    err_bin(i) = std(invar_bstrap(:,i));

    figh = figure;
    plot_timecourses([CC_bin, IC_bin], 't', t, 'linenames', {'CC','IC'}, ...
        'fname', [figure_directory '/timecourses/' vname '-bin-' num2str(i)], 'figh', figh, 'err', err_tc, ...
        'linewidth', line_width, 'xlim', [-0.2 1], 'xlines_black', 0, 'ylines_black', 0, ...
        'ylines', 0.2:0.2:1, 'ylines_color', [0.8 0.8 0.8], 'ylines_style', {'--'}, 'color', linecols([1,2],:));
    close(figh);
end

end

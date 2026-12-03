function supp9_enhanced_model(P)
% supp9_enhanced_model - Supp. Fig. 9B-C: prediction accuracy of the linear
% STRF vs the STRF + spectrotemporal energy (enhanced) model (B), and the
% enhanced model's CC/IC timecourses (C; via model_panels). The scatter is
% drawn with a single scatter call (vector-friendly); PNG + PDF, Source Data,
% full-format correlation.
% 9B marker area scales with 1/variance of the bootstrapped IC/CC ratio
% (dot_sizes, the same sizing as Fig 4).
setup_paths();
fd = [pkg_dirs().figures '/supp9']; sd_reset('Supp Fig 9');
tests = model_panels(P, 'snh-combined', fd, 'Supp Fig 9', {'Supp Fig 9c (scatter, not in figure)', 'Supp Fig 9c'});
M = load([P.project_directory '/acoustic-model/predictions/combined_preds.mat'], 'pred_accuracy_cochleagram', 'pred_accuracy_combined');
ca = mean(M.pred_accuracy_cochleagram)'; cb = mean(M.pred_accuracy_combined)';
% Marker area scales with each electrode's reliability (1/variance of its
% bootstrapped IC/CC ratio, clipped at the 5th/95th percentiles; dot_sizes),
% the same rule as Fig 4b. All areas are scaled down by one factor because
% the points lie in a narrow diagonal band and would otherwise overlap
% heavily; relative sizes are unchanged.
area_factor = 0.33;
sz = area_factor * dot_sizes(P);
sel = P.selectivity(:);
[~, o] = sort(sz, 'descend');            % draw large markers first, small ones on top
figh = figure('Visible', 'off');
scatter(ca(o), cb(o), sz(o), sel(o), 'filled', 'MarkerEdgeColor', 'w', 'LineWidth', 1);
axis square; hold on; plot([0 0.6], [0 0.6], '--k');
xlim([0 0.6]); ylim([0 0.6]);   % one electrode with accuracy -0.007 is drawn on the axis
xlabel('cochleagram pred. acc.'); ylabel('cochleagram+energy pred. acc.');
cbh = colorbar; cbh.Label.String = 'speech selectivity'; colormap('autumn');
save_panel(figh, [fd '/model-comparison_scatter']); close(figh);
E = elec_table(P, (1:P.n_elec)', 'all');
E.prediction_accuracy_STRF_r = ca; E.prediction_accuracy_STRF_plus_energy_r = cb; E.bootstrap_SD_of_IC_CC = P.invar_boot_sd(:); E.marker_area_pt2 = sz;
sd_add('Supp Fig 9', 'Supp Fig 9b', ['per-electrode cross-validated prediction accuracy (Pearson r between predicted and measured ' ...
    'response; mean over the first dimension of the stored accuracy arrays) for the linear STRF (x) and STRF + spectrotemporal energy model (y); colour = speech ' ...
    'selectivity index; marker area scales with 1/variance of the bootstrapped IC/CC ratio, clipped at 5th/95th percentiles'], E);
stats_save('supp9', tests);
fprintf('supp9_enhanced_model: done.\n');
end

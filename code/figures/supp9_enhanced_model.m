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
% EDIT (2026-12-02): size markers with dot_sizes, as in Fig 4, instead of a
% min-max scaling of mean CC. Same electrode ordering (Spearman rho = 0.99
% with mean CC), but clipped at the 5th/95th percentiles so a few high-CC
% electrodes no longer dwarf the rest, and consistent with the legend.
% EDIT (2026-12-02): same sizing rule as Fig 4b, with every marker area scaled
% by one factor. At the exact Fig 4b size (factor ~1.1 at the printed sizes)
% the markers overlap heavily, because the points lie in a narrow diagonal
% band; one-third area keeps them legible (chosen by DB). Relative sizes, and
% hence the meaning "larger = more reliable", are unchanged.
area_factor = 0.33;
sz = area_factor * dot_sizes(P);
sel = P.selectivity(:);
[~, o] = sort(sz, 'descend');            % draw large markers first, small ones on top
figh = figure('Visible', 'off');
scatter(ca(o), cb(o), sz(o), sel(o), 'filled', 'MarkerEdgeColor', 'w', 'LineWidth', 1);
axis square; hold on; plot([0 0.6], [0 0.6], '--k');
xlim([0 0.6]); ylim([0 0.6]);   % EDIT (2026-12-02): same 0-0.6 axes as the published panel (one electrode at -0.007 sits on the axis)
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

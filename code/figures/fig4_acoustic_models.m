function fig4_acoustic_models(P)
% fig4_acoustic_models - Figure 4B-D (STRF model): model vs data invariance
% and CC/IC timecourses (B, D; see model_panels.m) and the split-half
% reliability of the data's invariance (C). Supp. Fig. 9C uses the same code
% with the enhanced model (supp9_enhanced_model.m).
%   - model predictions are read from the cached model SLR files
%     'snh-cochleagram' (Fig 4) and 'snh-combined' (Supp. Fig. 9)
%   - correlations reported in full format (r_s(df), p) with a 95% CI
%   - panels saved as PNG + vector PDF; Source Data registered
setup_paths();
tests = model_panels(P, 'snh-cochleagram', [pkg_dirs().figures '/fig4'], 'Fig 4', {'Fig 4b','Fig 4d'});

% Panel C: split-half reliability of the data's invariance (Spearman,
% unweighted, invar_reliable electrodes, Spearman-Brown corrected)
S = P.S; t = P.t; t_lim = P.t_lim; rel = P.invar_reliable(:);
CCs = ccc_pair_wrapper(S.SLR, {'normal','fast','slow'}, S.stim_names, 'vartype', {'background','reverb','filter'}, 'average_scramsets', false);
ICs = ccc_pair_wrapper(S.SLR, {'normal-variation','fast-variation','slow-variation'}, S.stim_names, 'vartype', {'background','reverb','filter'}, 'average_scramsets', false);
x1 = reshape(compute_invariance_metric(CCs(:,:,1), ICs(:,:,1), t, t_lim), [], 1);
x2 = reshape(compute_invariance_metric(CCs(:,:,2), ICs(:,:,2), t, t_lim), [], 1);
sz = dot_sizes(P);
figh = figure('Visible', 'off'); linecols = cmap_from_name('line-colors');
scatter(x1(rel), x2(rel), sz(rel), 'MarkerFaceColor', linecols(4,:), 'MarkerEdgeColor', 'w', 'LineWidth', 1);
hold on; plot([0 1], [0 1], '--k', 'LineWidth', 2); xlim([0.2 1]); ylim([0.2 1]); axis square;
xlabel('invariance, split 1'); ylabel('invariance, split 2');
save_panel(figh, [pkg_dirs().figures '/fig4/data_ratio-invariance_split-half-reliability_scatter_reliable']); close(figh);
T = corr_test_full(x1(rel), x2(rel), 'Fig 4c split-half', 'Results; Fig. 4C', ...
    'split 1 vs split 2 invariance (IC/CC), invar_reliable electrodes');
T.spearman_brown = 2*T.r/(1+T.r);
T.string = sprintf('%s; Spearman-Brown corrected r = %.2f', T.string, T.spearman_brown);
tests{end+1} = T;
E = elec_table(P, find(rel), 'invar_reliable');
E.IC_CC_split1 = x1(rel); E.IC_CC_split2 = x2(rel); E.marker_area_pt2 = sz(rel);
E.bootstrap_SD_of_IC_CC = P.invar_boot_sd(rel);
sd_add('Fig 4', 'Fig 4c', ['per-electrode IC/CC ratio in two independent halves of the data (marker area scales ' ...
    'with 1/variance of the bootstrapped IC/CC ratio, clipped at 5th/95th percentiles)'], E);
stats_save('fig4', tests);
fprintf('fig4_acoustic_models: done.\n');
end

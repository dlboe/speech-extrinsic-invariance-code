function tests = model_panels(P, model_name, figure_directory, sheet, panels)
% model_panels - data and model CC/IC timecourses for speech-selective and
% non-selective electrodes, and the model-vs-data invariance scatter.
% panels = {scatter panel label, timecourse panel label}
S = P.S; t = P.t; t_lim = P.t_lim; n_elec = P.n_elec;
t_idx = S.t_win >= P.fit_win(1) & S.t_win <= P.fit_win(2);
rel = P.invar_reliable(:);
line_width = 5; linecols = cmap_from_name('line-colors');
tc_opts = {'linewidth', line_width, 'xlim', [-0.2 1], 'xlines_black', 0, 'ylines_black', 0, ...
    'ylines', 0.2:0.2:1, 'ylines_color', [0.8 0.8 0.8], 'ylines_style', {'--'}, 'color', linecols([1,2],:)};

Mdl = load(get_model_SLR_wrapper(model_name, S, false));
CCm = ccc_pair_wrapper(Mdl.SLR, {'normal','fast','slow'}, S.stim_names, 'vartype', {'background','reverb','filter'});
ICm = ccc_pair_wrapper(Mdl.SLR, {'normal-variation','fast-variation','slow-variation'}, S.stim_names, 'vartype', {'background','reverb','filter'});
clear Mdl

grp = {P.speech_sel_elec(:), 'speech-selective'; P.non_sel_elec(:), 'non-selective'};
for g = 1:2
    for src = {'data', 'model'}
        if strcmp(src{1}, 'data'), A = P.CC; B = P.IC; else, A = CCm; B = ICm; end
        [c, i, e] = invariance_timecourse_roi(A, B, S, grp{g,1});
        figh = figure('Visible', 'off');
        plot_timecourses([c, i], 't', t, 'linenames', {'CC','IC'}, 'figh', figh, 'err', e, tc_opts{:});
        save_panel(figh, [figure_directory '/ROIs/' ifelse(strcmp(src{1},'data'), 'data', model_name) '_' grp{g,2}]); close(figh);
        sd_add(sheet, panels{2}, sprintf('CC and IC timecourses, %s electrodes, %s (bounds = central 68%% bootstrap interval)', ...
            grp{g,2}, ifelse(strcmp(src{1},'data'), 'neural data', [model_name ' model predictions'])), ...
            tc_table(t, {'CC','IC'}, [c, i], e));
    end
end

invar_model = nan(n_elec, 1);
for k = 1:n_elec
    cm = mean(CCm(t_idx, k), 'omitnan');
    if cm > P.cc_boot_thresh, invar_model(k) = mean(ICm(t_idx, k), 'omitnan') / cm; end
end
sz = dot_sizes(P);
figh = figure('Visible', 'off');
scatter(invar_model(rel), P.invar_indiv_rom(rel), sz(rel), 'MarkerFaceColor', linecols(4,:), 'MarkerEdgeColor', 'w', 'LineWidth', 1);
hold on; plot([0.2 1], [0.2 1], '--k', 'LineWidth', 2); xlim([0.2 1]); ylim([0.2 1]); axis square;
xlabel('Acoustic model'); ylabel('Data');
save_panel(figh, [figure_directory '/indiv-elec/' model_name '_ratio-invariance_scatter_reliable']); close(figh);
tests = {corr_test_full(invar_model(rel), P.invar_indiv_rom(rel), [panels{1} ' ' model_name ' vs data'], ...
    ['Results; ' panels{1}], sprintf('%s-model vs data invariance (IC/CC) across invar_reliable electrodes', model_name))};
E = elec_table(P, find(rel), 'invar_reliable');
E.IC_CC_data_ratio_of_window_means = P.invar_indiv_rom(rel); E.IC_CC_model = invar_model(rel);
E.marker_area_pt2 = sz(rel); E.bootstrap_SD_of_IC_CC = P.invar_boot_sd(rel);
sd_add(sheet, panels{1}, ['per-electrode invariance (IC/CC, 0-500 ms) for the model (x) and data (y); marker area ' ...
    'scales with 1/variance of the bootstrapped IC/CC ratio, clipped at 5th/95th percentiles'], E);
end

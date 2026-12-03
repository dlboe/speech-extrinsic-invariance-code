function supp7_lme_anatomical_roi(P)
% supp7_lme_anatomical_roi - Supp. Fig. 7: posterior distributions of the
% fixed effects of the LME with anatomical region (colour version), and the
% map of the anatomical regions. Violins drawn with plot_violin (whiskers
% 2.5-97.5th percentiles, matching the figure legend); posterior summaries
% to Source Data.
setup_paths();
fd = [pkg_dirs().figures '/supp7']; sd_reset('Supp Fig 7');
roi_dir = [P.project_directory '/LME/roi'];
names = {'alpha_s','alpha_roi_4','alpha_roi_5','alpha_roi_6','alpha_roi_7','alpha_roi_2','alpha_roi_3'};
labels = {'speech selectivity','TE1.0-TE1.2','TE1.1','planum polare','planum temporale','STG','STS'};
vals = cell(1, numel(names));
for i = 1:numel(names), L = load(fullfile(roi_dir, [names{i} '.mat'])); vals{i} = L.values(:); end
c = colororder('gem12'); colors = [0.8 0.8 0.8; c([3 4 5 6 7 9],:)];
figh = figure('Position', [100 100 700 300], 'Visible', 'off');
plot_violin([vals{:}], 'colors', colors);
hold on; yline(0, '--k', 'LineWidth', 2); ylim([-0.2 0.2]);
set(gca, 'xticklabel', {'selectivity','te10-te12','te11','pp','pt','stg','sts'}); ylabel('Coefficient');
save_panel(figh, [fd '/roi_posterior-distributions_color']); close(figh);
[T, tests] = posterior_table(vals, labels, names);
sd_add('Supp Fig 7', 'Supp Fig 7', ['posterior summaries of the fixed effects (LME with anatomical region; regression ' ...
    'coefficients in the units of the fitted model, see Methods); boxes = 25th-75th, whiskers = 2.5th-97.5th percentiles'], T);
% ROI label map (surface render, saved as raster)
C = config(); rois = {'te10-te12','te11','pp','pt','stg','sts'};
[vx, ~] = freesurfer_read_surf([C.electrode_localization_directory '/freesurfer/myfsaverage/surf/lh.inflated']);
label_map = nan(size(vx,1),1);
for i = 1:numel(rois)
    lb = read_label([C.electrode_localization_directory '/freesurfer/myfsaverage/label/lh.' rois{i} '.label']);
    label_map(lb.vnums+1) = i;
end
plot_fsaverage_1D_overlay_v2(label_map, 'lh', 'colormap', colors(2:end,:), 'color_range', [1 numel(rois)]);
save_panel(gcf, [fd '/roi_map'], 'clean', false, 'vector', false); close all;
stats_save('supp7', tests);
fprintf('supp7_lme_anatomical_roi: done.\n');
end

function supp_timecourse_grid(P, CCx, ICx, elec, name, fname, sheet, panel, desc)
% supp_timecourse_grid - one CC/IC timecourse panel (mean across electrodes,
% band = central 68% hierarchical-bootstrap interval) + Source Data block.
linecols = cmap_from_name('line-colors');
[c, i, e] = invariance_timecourse_roi(CCx, ICx, P.S, elec);
figh = figure('Visible', 'off');
plot_timecourses([c, i], 't', P.t, 'linenames', {'CC','IC'}, 'figh', figh, 'err', e, 'linewidth', 5, ...
    'xlim', [-0.2 1], 'xlines_black', 0, 'ylines_black', 0, 'ylines', 0.2:0.2:1, 'ylines_color', [0.8 0.8 0.8], ...
    'ylines_style', {'--'}, 'color', linecols([1,2],:), 'title', name);
save_panel(figh, fname); close(figh);
sd_add(sheet, panel, sprintf('%s (n = %d electrodes from %d participants); bounds = central 68%% bootstrap interval', ...
    desc, numel(elec), numel(unique(P.S.subj_index(elec)))), tc_table(P.t, {'CC','IC'}, [c, i], e));
end

function supp8_integration_window(P)
% supp8_integration_window - Supp. Fig. 8: map of integration windows (A)
% and invariance binned by integration window (B; via bin_panel: 68%
% intervals, participant dots, 10,000-sample bin-3-vs-bin-1 test);
% PNG + PDF; Source Data.
setup_paths();
fd = [pkg_dirs().figures '/supp8']; sd_reset('Supp Fig 8');
S = P.S; iw = P.int_win(:); iv = P.inv_var(:);
idx = find(~isnan(iw));
n = min(max((iv(idx) - prctile(iv(idx),5)) / (prctile(iv(idx),95) - prctile(iv(idx),5)), 0), 1);
radmm = 1.5 + n * (3.5 - 1.5);
qty = log(iw(idx));
c = median(qty, 'omitnan'); h = max(c - prctile(qty, 2.5), prctile(qty, 97.5) - c); lim = [c-h, c+h];
hemis = {'rh','lh'};
for q = 1:2
    figh = figure('Visible', 'off');
    plot_circle_map_from_coord(qty, S.fsav_verts(idx), S.hemis(idx), hemis{q}, 'cmap', 'lightblue-to-yellow1', ...
        'range', lim, 'radmm', radmm, 'figh', figh);
    save_panel(figh, [fd '/circle-map-int_win_' hemis{q}], 'clean', false, 'vector', false); close(figh);
end
colorbar_panel([fd '/keys/colorbar_int_win'], 'lightblue-to-yellow1', lim, @(x) 1000*exp(x), 'ms');
T = [elec_table(P, idx, 'integration window defined'), coord_table(P, idx)];
T.marker_radius_mm = radmm; T.bootstrap_SD_of_IC_CC = P.invar_boot_sd(idx);
sd_add('Supp Fig 8', 'Supp Fig 8a', sprintf(['integration window per electrode (colour = log window; scale %.0f-%.0f ms); ' ...
    'marker radius scales with 1/variance of the bootstrapped IC/CC ratio, clipped at 5th/95th percentiles'], 1000*exp(lim)), T);
tests = bin_panel(P, 'int_win', iw, [40 70 120 500]/1000, 1000, 'ms', ~isnan(iw), 'Supp Fig 8b', fd, 'Supp Fig 8');   % asterisks 23 pt as Fig 3 (Supp 8 is scaled like the main figures)
stats_save('supp8', tests);
fprintf('supp8_integration_window: done.\n');
end

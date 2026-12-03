function fig3_hierarchy(P)
% fig3_hierarchy - Figure 3: maps of distance to TE1.1 (A) and response
% latency (B), invariance binned by distance and by latency (C, D), and
% posterior distributions of the LME fixed effects (E).
%   - C, D: group IC/CC ratio per bin (grey levels 0.9/0.6/0.3) with central
%     68% bootstrap intervals, per-participant dots, and a bin-3-vs-bin-1
%     bracket; tests use 10,000 bootstrap samples.
%   - E: violins drawn with plot_violin (whiskers = 2.5-97.5th percentiles,
%     matching the figure legend).
%   - posterior medians (not means) reported.
% Supp. Fig. 8B (integration-window bins) shares the bin plot via bin_panel().

setup_paths();
figure_directory = [pkg_dirs().figures '/fig3'];
sd_reset('Fig 3');
tests = {};
S = P.S; n_elec = P.n_elec;
hemis = {'rh', 'lh'};

%% Panel A: distance map (all electrodes, fixed radius)
idx = (1:n_elec)';
qty = S.te11_dist(:);
lim = cmap_limits(qty(idx));
for q = 1:2
    figh = figure('Visible', 'off');
    plot_circle_map_from_coord(qty(idx), S.fsav_verts(idx), S.hemis(idx), hemis{q}, ...
        'cmap', 'lightblue-to-yellow1', 'range', lim, 'radmm', 2*ones(numel(idx),1), 'figh', figh);
    save_panel(figh, [figure_directory '/circle-map-distance_' hemis{q}], 'clean', false, 'vector', false); close(figh);
end
colorbar_panel([figure_directory '/keys/colorbar_distance'], 'lightblue-to-yellow1', lim, @(x) x, 'mm');
T = [elec_table(P, idx, 'all'), coord_table(P, idx)];
T.plotted_value = qty(idx); T.marker_radius_mm = 2*ones(numel(idx),1);
sd_add('Fig 3', 'Fig 3a', sprintf('distance to TE1.1 (mm) per electrode; colour scale %.1f-%.1f mm', lim), T);

%% Panel B: latency map (delay-reliable electrodes; radius ~ latency reliability)
idx = find(P.delay_reliable);
qty_log = log(P.delay_all(:));
rel = 1 ./ P.log_delay_se(idx);
rel_norm = min(max((rel - prctile(rel,5)) / (prctile(rel,95) - prctile(rel,5)), 0), 1);
radmm = 1.5 + rel_norm * (3.5 - 1.5);
lim = cmap_limits(qty_log(idx));
for q = 1:2
    figh = figure('Visible', 'off');
    plot_circle_map_from_coord(qty_log(idx), S.fsav_verts(idx), S.hemis(idx), hemis{q}, ...
        'cmap', 'lightblue-to-yellow1', 'range', lim, 'radmm', radmm, 'figh', figh);
    save_panel(figh, [figure_directory '/circle-map-delay_' hemis{q}], 'clean', false, 'vector', false); close(figh);
end
colorbar_panel([figure_directory '/keys/colorbar_delay'], 'lightblue-to-yellow1', lim, @(x) 1000*exp(x), 'ms');
T = [elec_table(P, idx, 'delay-reliable'), coord_table(P, idx)];
T.latency_log2_SE = P.log_delay_se(idx); T.marker_radius_mm = radmm;
sd_add('Fig 3', 'Fig 3b', sprintf(['response latency per electrode (colour = log latency; scale %.0f-%.0f ms); ' ...
    'marker radius scales with latency reliability, 1/SE[log2 latency], clipped at 5th/95th percentiles'], 1000*exp(lim)), T);

%% Panels C-D: binned invariance
specs = {'distance', S.te11_dist(:), [0 10 20 30], 1, 'mm', true(n_elec,1), 'Fig 3c'; ...
         'delay', P.delay_all(:), [20 50 80 Inf]/1000, 1000, 'ms', P.delay_reliable(:), 'Fig 3d'};
for k = 1:size(specs,1)
    tests = [tests, bin_panel(P, specs{k,:}, figure_directory, 'Fig 3')]; %#ok<AGROW>
end

%% Panel E: LME posteriors
lme_dir = [P.project_directory '/LME/dist_lat'];
names = {'alpha_s', 'alpha_h_dist', 'alpha_h_lat'};
labels = {'speech selectivity', 'distance from PAC', 'response latency'};
vals = cell(1,3);
for i = 1:3, L = load(fullfile(lme_dir, [names{i} '.mat'])); vals{i} = L.values(:); end
figh = figure('Position', [100 100 400 300], 'Visible', 'off');
plot_violin([vals{:}], 'colors', repmat([0.8 0.8 0.8],3,1));
hold on; yline(0, '--k', 'LineWidth', 2); ylim([-0.05 0.15]);
set(gca, 'xticklabel', {'sel','dist','lat'}); ylabel('coefficient');
save_panel(figh, [figure_directory '/lme_posterior-distributions']); close(figh);
[Tpost, lme] = posterior_table(vals, labels, names);
sd_add('Fig 3', 'Fig 3e', ['posterior summaries of the fixed effects (regression coefficients in the units of the fitted LME; see Methods); ' ...
    'plotted boxes = 25th-75th, whiskers = 2.5th-97.5th percentiles, white line = median'], Tpost);
tests = [tests, lme];

stats_save('fig3', tests);
fprintf('fig3_hierarchy: done.\n');
end

% ---------------------------------------------------------------------
function lim = cmap_limits(x)
% colour scale centred on the median, spanning the central 95%
c = median(x, 'omitnan');
h = max(c - prctile(x, 2.5), prctile(x, 97.5) - c);
lim = [c - h, c + h];
end

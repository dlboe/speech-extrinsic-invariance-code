function fig1_example_electrodes(P)
% fig1_example_electrodes - Figure 1F panels (example electrodes E1-E4):
% CC and IC timecourses and electrode locations. Output files are named by
% participant-electrode ID (e.g. UR16-e64).
% Single electrodes: no error bands (nothing to bootstrap across).
setup_paths();
figure_directory = [pkg_dirs().figures '/fig1'];
sd_reset('Fig 1');
S = P.S; t = P.t;
linecols = cmap_from_name('line-colors');
tc_opts = {'linewidth', 5, 'xlim', [-0.2 1], 'xlines_black', 0, 'ylines_black', 0, 'ylines', 0.2:0.2:1, ...
    'ylines_color', [0.8 0.8 0.8], 'ylines_style', {'--'}, 'color', linecols([1,2],:)};
ids = {'UR16-e64', 'UR11-e43', 'UR15-e100', 'UR6-e89'};   % manuscript order E1-E4

for k = 1:numel(ids)
    i = find(strcmp(S.elec_names, ids{k}));
    assert(~isempty(i), 'example electrode %s not found', ids{k});
    figh = figure('Visible', 'off');
    plot_timecourses([P.CC(:,i), P.IC(:,i)], 't', t, 'linenames', {'CC','IC'}, 'figh', figh, tc_opts{:});
    save_panel(figh, [figure_directory '/timecourses/' ids{k}]); close(figh);
    figh = figure('Visible', 'off');
    plot_circle_map_from_coord(1, S.fsav_verts(i), S.hemis(i), S.hemis{i}, 'cmap', 'parula', 'radmm', 5, 'figh', figh);
    save_panel(figh, [figure_directory '/circle-maps/' ids{k}], 'clean', false, 'vector', false); close(figh);
    sd_add('Fig 1', 'Fig 1f', sprintf('example electrode E%d (%s): CC and IC timecourses, all variation types', k, ids{k}), ...
        tc_table(t, {'CC','IC'}, [P.CC(:,i), P.IC(:,i)]));
end
sd_add('Fig 1', 'Fig 1f', 'example electrode locations (E1-E4 in manuscript order)', ...
    [elec_table(P, cellfun(@(x) find(strcmp(S.elec_names, x)), ids)', 'example'), ...
     coord_table(P, cellfun(@(x) find(strcmp(S.elec_names, x)), ids)')]);

% per-variation-type breakdown for E4 (right column of Fig 1F)
i4 = find(strcmp(S.elec_names, ids{4}));
vts = {'background', 'reverb', 'filter'};
for j = 1:3
    CC_v = ccc_pair_wrapper(S.SLR, {'normal','fast','slow'}, S.stim_names, 'experiment', S.experiment_names{2}, 'vartype', vts(j));
    IC_v = ccc_pair_wrapper(S.SLR, {'normal-variation','fast-variation','slow-variation'}, S.stim_names, 'experiment', S.experiment_names{2}, 'vartype', vts(j));
    figh = figure('Visible', 'off');
    plot_timecourses([CC_v(:,i4), IC_v(:,i4)], 't', t, 'linenames', {'CC','IC'}, 'figh', figh, tc_opts{:});
    save_panel(figh, [figure_directory '/timecourses/' ids{4} '_' vts{j}]); close(figh);
    sd_add('Fig 1', 'Fig 1f', sprintf('example electrode E4 (%s): CC and IC timecourses, %s only', ids{4}, vts{j}), ...
        tc_table(t, {'CC','IC'}, [CC_v(:,i4), IC_v(:,i4)]));
end
fprintf('fig1_example_electrodes: done.\n');
end

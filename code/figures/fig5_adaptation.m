function fig5_adaptation(P)
% fig5_adaptation - Figure 5B: invariance (IC/CC) of speech-selective and
% non-selective electrodes as a function of time since the most recent
% change in acoustic variation (500-ms bins).
%   - shaded band = central 68% interval of the 1,000 bootstrap samples;
%     line = mean of the bootstrap samples
%   - early (0-1 s) vs plateau (2-4 s) tests use 10,000 bootstrap samples
%   - PNG + vector PDF; Source Data registered
setup_paths();
Q = figure_params();
figure_directory = [pkg_dirs().figures '/fig5'];
sd_reset('Fig 5');
S = P.S; t = P.t; CC = P.CC; t_lim = P.t_lim; n_elec = P.n_elec;
tw = t > 0 & t < t_lim;

bin_dur = 0.5;
onset_bins = [0, bin_dur] + (0:bin_dur:4-bin_dur)';
nb = size(onset_bins, 1);
IC_ons = nan([size(CC,1), n_elec, nb]);
for i = 1:nb
    for j = 1:numel(S.experiment_names)
        xi = S.exp_index == j;
        if any(xi)
            IC_ons(:,xi,i) = ccc_pair_wrapper(S.SLR(:,:,:,:,xi), {'normal-variation','fast-variation','slow-variation'}, ...
                S.stim_names, 'experiment', S.experiment_names{j}, 'varons', onset_bins(i,:), ...
                'vartype', {'background','reverb','filter'});
        end
    end
end

grp = {P.speech_sel_elec(:), 'speech-selective'; P.non_sel_elec(:), 'non-selective'};
early = 1:2; plateau = 5:8;
tests = {}; curves = struct();
x = mean(onset_bins, 2)';
for g = 1:2
    e = grp{g,1};
    for nboot = [Q.nboot_plot, Q.nboot_test]
        ccb = hierarch_bstrap(CC(:,e)', S.subj_index(e), 'mean', nboot, 'randseed', Q.randseed);
        y = mean(ccb(:,tw), 2);
        B = nan(nboot, nb);
        for i = 1:nb
            icb = hierarch_bstrap(IC_ons(:,e,i)', S.subj_index(e), 'mean', nboot, 'randseed', Q.randseed);
            B(:,i) = mean(icb(:,tw), 2) ./ y;
        end
        if nboot == Q.nboot_plot, Bplot = B; end
        % observed (full-data) difference: same ratio computed without resampling
        obs = mean(mean(IC_ons(tw,e,:),2),1); obs = squeeze(obs)' / mean(mean(CC(tw,e)));
        d = mean(B(:,early),2) - mean(B(:,plateau),2);
        T = boot_test(d, mean(obs(early)) - mean(obs(plateau)), ['Fig 5b early vs plateau, ' grp{g,2}], ...
            'where', 'Results; Fig. 5B', 'comparison', sprintf(['%s electrodes: IC/CC ratio 0-1 s after a variation ' ...
            'change minus 2-4 s after'], grp{g,2}), 'n', sprintf('n = %d %s electrodes from %d participants', ...
            numel(e), grp{g,2}, numel(unique(S.subj_index(e)))));
        T.boot_mean_reported_in_text = mean(d);
        tests{end+1} = T; %#ok<AGROW>
    end
    curves(g).name = grp{g,2}; curves(g).mean = mean(Bplot); curves(g).ci = ci68(Bplot); curves(g).obs = obs;
end

figh = figure('Visible', 'off');
sty = {{'LineWidth', 5, 'Color', 'k'}, {'LineWidth', 5, 'LineStyle', ':', 'Color', [0.8 0.8 0.8]}};
for g = 1:2
    m = curves(g).mean; c = curves(g).ci;
    shadedErrorBar(x, m, [c(2,:) - m; m - c(1,:)], sty{g}, 1); hold on;   % rows: upper, lower
end
ylim([0 1]); xlim([0 4]); set(gca, 'xtick', 0:4);
xlabel('time from variation change (s)'); ylabel('invariance (IC/CC)');
save_panel(figh, [figure_directory '/varons_speech-selective_non-selective_500ms-bins_bounds-1-1']); close(figh);

for g = 1:2
    sd_add('Fig 5', 'Fig 5b', sprintf(['%s electrodes: IC/CC ratio per 500-ms bin of time since the most recent ' ...
        'variation change. Line = mean of 1,000 hierarchical bootstrap samples; bounds = central 68%% interval'], curves(g).name), ...
        table(onset_bins(:,1), onset_bins(:,2), x', curves(g).mean', curves(g).ci(1,:)', curves(g).ci(2,:)', curves(g).obs', ...
        'VariableNames', {'bin_start_s','bin_end_s','bin_centre_s','IC_CC_ratio_bootstrap_mean','CI68_lower','CI68_upper','IC_CC_ratio_full_data'}));
    e = grp{g,1};
    E = elec_table(P, e, grp{g,2});
    for i = 1:nb
        E.(sprintf('mean_IC_0_500ms_varons_%04d_%04dms', 1000*onset_bins(i,1), 1000*onset_bins(i,2))) = mean(IC_ons(tw, e, i), 1)';
    end
    sd_add('Fig 5', 'Fig 5b', sprintf('per-electrode mean CC and mean IC per time-since-variation-change bin, %s', grp{g,2}), E);
end
stats_save('fig5', tests);
fprintf('fig5_adaptation: done.\n');
end

function naturalsound_plots(P)
% naturalsound_plots - Fig 2a: responses of the speech-selective and
% non-selective electrode groups to 240 natural sounds (a separate
% experiment in the same participants). Draws, for each group:
%   raster     response timecourse to each sound (rows), relative to silence
%   timeavg    time-averaged (0-2 s) response to each sound (bars right of raster)
%   catavg     average timecourse for speech vs. other sounds (below raster)
% The group-average responses are read from
% data/derived/naturalsounds/group-average-responses.mat (see
% code/derive/make_naturalsound_averages.m).

setup_paths();
figure_directory = [pkg_dirs().figures '/fig2'];
L = load([config().derived_directory '/naturalsounds/group-average-responses.mat']);
X = {L.X_speech, L.X_nonsel};
t2 = L.t; stim_order = L.stim_order;
stim_dur = 2; % sec
plot_win = [-0.250, 0.250];
sr = 100;
groups = {'speech-selective','non-selective'};
cats_pos_idx = [6 7]; cats_neg_idx = [1:4 8:15];

%% raster (same colour scale for both groups, set by the speech-selective group)
figh = figure;
cmap = cmap_from_name('cbrewer-blue-red');
set(figh, 'Position', [100, 100, 600, 350]);
n_tps2 = numel(t2);
for i = 1:2
    clf(figh);
    Y = X{i}(:,stim_order);
    if i==1
        bounds = quantile(Y(:),0.99)*[-1,1];
    end
    imagesc(Y', bounds);
    yL = ylim;
    hold on;
    tt = ((1:n_tps2)-1)/sr+plot_win(1);
    plot(find(tt==0)*[1,1], yL, 'k-', 'LineWidth', 2);   % sound onset
    plot(find(tt==2)*[1,1], yL, 'k-', 'LineWidth', 2);   % sound offset
    colormap(cmap);
    set(gca, 'XTick', 1:sr:length(tt), 'XTickLabel', tt(1:sr:length(tt)));
    ylabel('Stimuli'); xlabel('Time (sec)');
    set(figh,'color','w')
    fig_file = [figure_directory '/naturalsounds/raster_' groups{i}];
    exportgraphics(figh, mkpdir([fig_file '.png']), 'Resolution', 150);   % version with axes
    cleanaxes(gca, 'ticklength', 0.01);
    legend off;
    print_png(figh, [fig_file '_clean.png'], 200, [1667 972]);
end

%% time-averaged response to each sound, in the raster's row order
set(figh, 'Position', [0 0 600 1000]);
n_pos_plot = sum(ismember(L.category_idx(stim_order), cats_pos_idx));
for i = 1:2
    clf(figh);
    Y = nanmean(X{i}(t2>0 & t2<2,:));
    Y = Y(stim_order);
    barh(1:n_pos_plot, Y(1:n_pos_plot), 1, 'FaceColor', [0 0 0], 'EdgeColor', 'none');
    hold on;
    barh(n_pos_plot+1:length(stim_order), Y(n_pos_plot+1:end), 1, 'FaceColor', [0.8 0.8 0.8], 'EdgeColor', 'none');
    set(gca, 'YDir', 'reverse')
    xlabel('% Signal Change');
    ylabel('Stimuli')
    legend(L.category_labels([cats_pos_idx cats_neg_idx]),'location','southeast')
    fig_file = [figure_directory '/naturalsounds/timeavg_' groups{i}];
    exportgraphics(figh, mkpdir([fig_file '.png']), 'Resolution', 150);   % version with axes
    cleanaxes(gca, 'ticklength', 0.01);
    legend off;
    print_png(figh, [fig_file '_clean.png'], 200, [1667 2403]);   % published size (the screen had limited the requested 1000-px figure height)
end
close(figh);

%% category-average timecourses, and Source Data for all three panels
keep = find(ismember(L.category_idx, [cats_pos_idx cats_neg_idx]));
nan_by_stim = squeeze(mean(isnan(X{1}), 1));
keep = keep(nan_by_stim(keep) < 0.5);   % sounds heard by at least half of the speech-selective electrodes
is_speech = ismember(L.category_idx(keep), cats_pos_idx);
fprintf('Fig 2a: %d stimuli plotted (%d speech)\n', numel(keep), sum(is_speech));
for i = 1:2
    Y = X{i}(:, keep);
    catavg = [nanmean(Y(:, is_speech), 2), nanmean(Y(:, ~is_speech), 2)];
    figh = figure('Position', [100, 100, 600, 250], 'Visible', 'off'); hold on;
    plot(t2, catavg(:,1), 'Color', [0 0 0], 'LineWidth', 8);
    plot(t2, catavg(:,2), 'Color', [0.8 0.8 0.8], 'LineWidth', 8);
    plot([0 0], [-0.2 1.2], 'k-', 'LineWidth', 2); plot([2 2], [-0.2 1.2], 'k-', 'LineWidth', 2);
    xlim([plot_win(1) stim_dur+plot_win(2)]); xlabel('Time (s)'); ylabel('Response (fractional change)');
    legend({'Speech','NonSpeech'}, 'location', 'southeast');
    save_panel(figh, [figure_directory '/naturalsounds/catavg-timecourses_' groups{i}]); close(figh);
    sd_add('Fig 2', 'Fig 2a', sprintf(['%s electrodes: category-average response timecourse (bottom), relative to ' ...
        'silence (fractional change from each electrode''s pre-stimulus baseline; the colour scale is labelled in %%)'], groups{i}), ...
        table(t2(:), catavg(:,1), catavg(:,2), 'VariableNames', {'time_s','speech','non_speech'}));
    ta = nanmean(Y(t2>0 & t2<2, :), 1)';
    sd_add('Fig 2', 'Fig 2a', sprintf('%s electrodes: time-averaged response (0-2 s) per stimulus (bars right of raster)', groups{i}), ...
        table(reshape(L.stim_names(keep),[],1), reshape(L.category_assignments(keep),[],1), is_speech(:), ta, ...
        'VariableNames', {'stimulus','category','is_speech','mean_response_0_2s'}));
    R = array2table(Y', 'VariableNames', arrayfun(@(x) sprintf('t_%s%dms', ifelse(x < 0, 'minus', ''), abs(round(1000*x))), t2, 'uni', 0));
    R = [table(reshape(L.stim_names(keep),[],1), reshape(L.category_assignments(keep),[],1), 'VariableNames', {'stimulus','category'}), R];
    sd_add('Fig 2', 'Fig 2a', sprintf(['%s electrodes: raster values (rows = stimuli, columns = time from sound onset, t_<ms> / t_minus<ms>; ' ...
        'raster row order in the figure: speech first, non-speech shuffled)'], groups{i}), R);
end
fprintf('naturalsound_plots: done.\n');
end

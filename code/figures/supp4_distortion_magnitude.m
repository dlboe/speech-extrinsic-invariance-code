function supp4_distortion_magnitude(P)
% supp4_distortion_magnitude - Supp. Fig. 4: invariance ratio (IC/CC) for
% the words most heavily altered by the acoustic manipulations vs. the least
% altered words, showing that strong invariance is preserved even for
% heavily distorted segments. Central 68% intervals, per-participant dots,
% PNG + PDF, Source Data.
%
% "Distortion" is the mean squared error between the clean and
% acoustically-varied cochleagram of each word, computed separately per
% rate, then median-split into least/most-distorted halves within each
% variation type and rate.
%
% Usage:
%   P = run_precompute(); supp4_distortion_magnitude(P);

setup_paths();
C = config();
figure_directory = [pkg_dirs().figures '/supp4'];
sd_reset('Supp Fig 4'); Q = figure_params();

S = P.S; t = P.t; speech_sel_elec = P.speech_sel_elec; non_sel_elec = P.non_sel_elec;
nboot = P.nboot; t_lim = 0.5;
stim_directory = [C.stimuli_directory '/v2'];
linecols = cmap_from_name('line-colors');

n_words = 338;
env_sr = 100;
rates = {'normal','fast','slow'};

%% Compute per-word distortion (clean vs. varied cochleagram MSE)

distortion = nan(n_words, 3);
for r = 1:3
    word_info = load([stim_directory '/metadata/word-info/natural-' rates{r} '.mat']);
    clean = load([stim_directory '/cochleagrams/natural-' rates{r} '.mat'], 'coch');
    var_ = load([stim_directory '/cochleagrams/natural-' rates{r} '-async-variation.mat'], 'coch');
    for i = 1:n_words
        ons = floor(word_info.word_onset_in_seq(i) * env_sr);
        if ons == 0, ons = 1; end
        offs = ceil(ons + word_info.W.dur(i) * env_sr);
        coch_clean = clean.coch(ons:offs, :);
        coch_var = var_.coch(ons:offs, :);
        distortion(i, r) = mean(mean((coch_clean - coch_var).^2));
    end
end

%% Bin by more vs. less distorted within each variation type, average across rates and types

pct_thresh = 0.5;
vartypes = {'background', 'reverb', 'filter'};
n_elec = P.n_elec;

CC_least_allvar_allelec = nan(size(P.CC,1), n_elec, length(vartypes));
IC_least_allvar_allelec = nan(size(P.CC,1), n_elec, length(vartypes));
CC_most_allvar_allelec  = nan(size(P.CC,1), n_elec, length(vartypes));
IC_most_allvar_allelec  = nan(size(P.CC,1), n_elec, length(vartypes));

for i = 1:length(vartypes)
    CC_least = nan(size(P.CC,1), n_elec, 3); IC_least = nan(size(P.CC,1), n_elec, 3);
    CC_most  = nan(size(P.CC,1), n_elec, 3); IC_most  = nan(size(P.CC,1), n_elec, 3);
    for j = 1:3
        vw = load([stim_directory '/metadata/variation-word-info/natural-' rates{j} '-async-variation.mat']);
        by_type_idx = find(~cellfun(@isempty, strfind(vw.variation_type, vartypes{i})));
        distortion_by_type = distortion(by_type_idx, j);

        [~, xi] = sort(distortion_by_type, 'ascend');
        n = round(pct_thresh * length(distortion_by_type));
        least_idx = by_type_idx(xi(1:n));
        most_idx = by_type_idx(xi(end-n+1:end));

        least_logical = false(n_words,1); least_logical(least_idx) = true;
        most_logical = false(n_words,1); most_logical(most_idx) = true;

        CC_least(:,:,j) = ccc_pair_wrapper(S.SLR, rates(j), S.stim_names, 'segidx', least_logical, 'vartype', vartypes(i));
        IC_least(:,:,j) = ccc_pair_wrapper(S.SLR, {[rates{j} '-variation']}, S.stim_names, 'segidx', least_logical, 'vartype', vartypes(i));
        CC_most(:,:,j)  = ccc_pair_wrapper(S.SLR, rates(j), S.stim_names, 'segidx', most_logical, 'vartype', vartypes(i));
        IC_most(:,:,j)  = ccc_pair_wrapper(S.SLR, {[rates{j} '-variation']}, S.stim_names, 'segidx', most_logical, 'vartype', vartypes(i));
    end
    CC_least_allvar_allelec(:,:,i) = mean(CC_least, 3);
    IC_least_allvar_allelec(:,:,i) = mean(IC_least, 3);
    CC_most_allvar_allelec(:,:,i)  = mean(CC_most, 3);
    IC_most_allvar_allelec(:,:,i)  = mean(IC_most, 3);
end

%% Average across variation types; compute invariance ratios per electrode group

CC_least_allelec = mean(CC_least_allvar_allelec, 3); IC_least_allelec = mean(IC_least_allvar_allelec, 3);
CC_most_allelec  = mean(CC_most_allvar_allelec, 3);  IC_most_allelec  = mean(IC_most_allvar_allelec, 3);
groups = struct('name', {'all electrodes','speech-selective','non-selective'}, 'elec', {(1:n_elec)', speech_sel_elec(:), non_sel_elec(:)});
cond = {CC_least_allelec, IC_least_allelec, 'least distorted'; CC_most_allelec, IC_most_allelec, 'most distorted'};
cols = [linecols(5,:); linecols(7,:)];          % band colours: green = least, red = most distorted
gdot = {Q.gray_all, Q.gray_speech, Q.gray_nonsel}; % dot greys by electrode group
figure('Visible', 'off'); ax = gca; hold on;
allv = []; BT = table(); PT = table(); ET = table(); tw = t > 0 & t < t_lim;
for g = 1:3
    xi = groups(g).elec;
    for c = 1:2
        h = compute_invariance_metric(mean(cond{c,1}(:,xi),2), mean(cond{c,2}(:,xi),2), t, t_lim);
        b = boot_invar(cond{c,1}, cond{c,2}, S.subj_index, xi, t, t_lim, Q.nboot_plot);
        ci = ci68(b);
        [r, s, n, ic, cc] = participant_invar(cond{c,1}, cond{c,2}, S, xi, t, t_lim);
        plot_estimate_dots(ax, g + (c-1.5)*0.3, h, ci, r, n .* cc, 'dotcolor', gdot{g}, 'bandcolor', cols(c,:), 'halfwidth', 0.13, 'cap', Q.cap_shared, 'fontsize', 10);   % shared 0-1.2 axis as the other group panels
        allv = [allv; r; ci]; %#ok<AGROW>
        BT = [BT; table({groups(g).name}, cond(c,3), h, ci(1), ci(2), numel(xi), numel(unique(S.subj_index(xi))), ...
            'VariableNames', {'group','segments','IC_CC_ratio','CI68_lower','CI68_upper','n_electrodes','n_participants'})]; %#ok<AGROW>
        PT = [PT; table(s, repmat({groups(g).name}, numel(s), 1), repmat(cond(c,3), numel(s), 1), n, cc, ic, r, n.*cc, n.*cc/sum(n.*cc), 'VariableNames', ...
            {'participant','group','segments','n_electrodes','mean_CC_0_500ms','mean_IC_0_500ms','IC_CC_ratio','weight_summed_CC','weight_share'})]; %#ok<AGROW>
        if g == 1
            % every electrode belongs to the all-electrodes group; selectivity_group
            % is its speech-selectivity class (which defines the other two groups)
            E = elec_table(P, xi, 'x');
            E.selectivity_group = repmat({'neither (intermediate or unreliable SI)'}, height(E), 1);
            E.selectivity_group(isnan(P.selectivity(xi))) = {'no SI (no natural-sounds data)'};
            E.selectivity_group(ismember(xi, speech_sel_elec)) = {'speech-selective'};
            E.selectivity_group(ismember(xi, non_sel_elec)) = {'non-selective'};
            E.segments = repmat(cond(c,3), height(E), 1);
            E.mean_CC_0_500ms = mean(cond{c,1}(tw, xi), 1)'; E.mean_IC_0_500ms = mean(cond{c,2}(tw, xi), 1)';
            E.IC_CC_ratio = E.mean_IC_0_500ms ./ E.mean_CC_0_500ms; E.IC_CC_ratio(E.mean_CC_0_500ms <= Q.cc_floor) = NaN;
            ET = [ET; E(:, {'participant','electrode','selectivity_group','segments','mean_CC_0_500ms','mean_IC_0_500ms','IC_CC_ratio'})]; %#ok<AGROW>
        end
    end
end
estimate_axes(ax, allv, Q.cap_shared); xlim([0.4 3.6]);
set(ax, 'xtick', 1:3, 'xticklabel', {'All electrodes','Speech-sel.','Non-sel.'}, 'FontSize', 12, 'LabelFontSizeMultiplier', 1);   % 12 pt is ~7 pt in the final figure
ylabel('Invariance ratio (IC/CC)');
set(gcf, 'color', 'w');   % no legend box -- band colours (green = least, red = most distorted) are named in the figure legend text
save_panel(gcf, [figure_directory '/avg-vartypes_avg-rates_invariance-ratios'], 'clean', false); close(gcf);
sd_add('Supp Fig 4', 'Supp Fig 4', 'bars: group IC/CC ratio for least- and most-distorted segments (median split of cochleagram MSE within each variation type and rate), central 68% bootstrap interval', BT);
sd_add('Supp Fig 4', 'Supp Fig 4', 'per-participant IC/CC ratios (dots)', PT);
sd_add('Supp Fig 4', 'Supp Fig 4', sprintf(['per-electrode values: all %d electrodes, which together form the "all electrodes" group; ' ...
    'selectivity_group = speech-selectivity class (the speech-selective and non-selective classes are the other two groups)'], n_elec), ET);
D = table((1:n_words)', distortion(:,1), distortion(:,2), distortion(:,3), 'VariableNames', ...
    {'segment','distortion_MSE_normal_rate','distortion_MSE_fast_rate','distortion_MSE_slow_rate'});
sd_add('Supp Fig 4', 'Supp Fig 4', 'per-segment distortion (mean squared difference between clean and varied cochleagrams, arbitrary cochleagram units)', D);
fprintf('supp4_distortion_magnitude: done.\n');
end

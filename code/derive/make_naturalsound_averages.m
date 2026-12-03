function make_naturalsound_averages(P, naturalsound_projects_dir)
% make_naturalsound_averages - build the file that Fig 2a is drawn from:
%   data/derived/naturalsounds/group-average-responses.mat
%
% Fig 2a shows responses of the speech-selective and non-selective electrode
% groups to 240 natural sounds, measured in a separate natural-sounds
% experiment run in the same participants. That experiment's data are not
% part of this release. This script averages each electrode's response
% across repetitions and then across the electrodes of each group, and saves
% only those group averages (the values plotted in Fig 2a, which are also in
% the Source Data file). It is included for transparency; it is not run by
% run_all.m and needs the natural-sounds data to run.
%
% Inputs:
%   P - output of run_precompute (electrode list and group membership)
%   naturalsound_projects_dir - folder containing the natural-sounds
%       experiment folders (naturalsound-iEEG-localizer,
%       naturalsound-iEEG-sanitized, naturalsound-iEEG-sanitized-mixtures)
%
% Saved variables:
%   t                    time from sound onset (s), -0.25 to 2.25 s
%   X_speech, X_nonsel   [time x 240] group-average response to each sound
%                        (fractional change from each electrode's
%                        pre-stimulus baseline; NaN where no participant heard
%                        the sound)
%   stim_names, category_labels, category_assignments, category_idx
%                        the 240 sounds and their categories
%   stim_order           rows of the Fig 2a raster, top to bottom (speech
%                        sounds first, then the other sounds)

setup_paths();
S = P.S;
nat_code = [naturalsound_projects_dir '/naturalsound-iEEG-sanitized-mixtures'];
addpath([nat_code '/code'], '-end');   % exp_from_subjid
stim_dur = 2; % sec
sr = 100;
data_win = [-1 1];
plot_win = [-0.250, 0.250];

X_allsubjs = [];
for s = 1:length(S.all_subjid)

    subjid = S.all_subjid{s};
    natsound_experiment = exp_from_subjid(subjid);

    if ~isempty(natsound_experiment)

        % stimuli this participant heard, located in the full list of 240
        load([nat_code '/stimuli/metadata/category_labels240.mat'], 'C');
        load([naturalsound_projects_dir '/' natsound_experiment '/stimuli/stim_names.mat'], 'stim_names');
        [~, xii] = ismember(stim_names, C.stim_names);
        valid = xii > 0;
        stim_names = stim_names(valid);
        xii = xii(valid);
        n_stim = length(stim_names);

        % broadband gamma for all stimuli: D{i} is [time x rep x electrode]
        D = cell(1, n_stim);
        for i = 1:n_stim
            X = load([naturalsound_projects_dir '/' natsound_experiment '/data/broadband_gamma/' subjid '/' stim_names{i} '.mat'], 'D');
            D{i} = X.D;
            if strcmp(subjid,'UR20') && i==52
                D{i}(:,2,:) = NaN;   % artifact in this repetition
            end
        end

        % fractional change from a single median pre-stimulus baseline per electrode
        [~, n_rep, n_elec2] = size(D{1});
        baseline_all = [];
        for i = 1:n_stim
            n_tps2 = size(D{i}, 1);
            t = (0:n_tps2-1)/sr + data_win(1);
            baseline_all = cat(1, baseline_all, D{i}(t > -0.5 & t < 0, :, :));
        end
        baseline = nanmedian(baseline_all, 1);
        for i = 1:n_stim
            D{i} = (D{i} - baseline) ./ (abs(baseline) + eps);
            D{i}(abs(D{i}) > 200) = NaN;   % remove outlying samples
        end

        % [time x 240 stimuli x rep x electrode], then average across repetitions
        tmp = nan(size(D{1},1), 240, n_rep, n_elec2);
        for i = 1:n_stim
            tmp(1:n_tps2,xii(i),:,:) = D{i}(1:n_tps2,:,:);
        end
        X_allsubjs = cat(3,X_allsubjs,squeeze(nanmean(tmp(:,:,:,S.good_elec{s}),3)));

    else
        % participant not in the natural-sounds experiment
        X_allsubjs = cat(3,X_allsubjs,nan(401,240,length(S.good_elec{s})));
    end
end
rmpath([nat_code '/code']);

% category labels for all 240 sounds
load([nat_code '/stimuli/metadata/category_labels240.mat'], 'C');
for i = 1:length(C.stim_names)
    C.category_idx(i) = find(strcmp(C.category_labels, C.category_assignments{i}));
end

% average across the electrodes of each group
t = ((1:size(X_allsubjs,1))-1)/sr + data_win(1);
tsel = t>=plot_win(1) & t<=(stim_dur + plot_win(2));
X_speech = nanmean(X_allsubjs(tsel,:,P.speech_sel_elec),3);
X_nonsel = nanmean(X_allsubjs(tsel,:,P.non_sel_elec),3);
t = t(tsel);

% raster rows: speech categories first, then the other categories; sounds
% heard by fewer than half of the speech-selective electrodes are dropped.
% The non-speech rows are in random order. The published order (from an
% unseeded shuffle) is kept from the existing file if there is one;
% otherwise a new seeded shuffle is drawn.
out = [config().derived_directory '/naturalsounds/group-average-responses.mat'];
cats_pos_idx = [6 7]; cats_neg_idx = [1:4 8:15];
if exist(out, 'file')
    L = load(out, 'stim_order'); stim_order = L.stim_order;
else
    stim_order = [];
    for c = [cats_pos_idx cats_neg_idx]
        stim_order = [stim_order; find(C.category_idx(:) == c)]; %#ok<AGROW>
    end
    n_speech = sum(ismember(C.category_idx, cats_pos_idx));
    rng(1);
    stim_order(n_speech+1:end) = stim_order(n_speech + randperm(numel(stim_order) - n_speech));
    covered = mean(isnan(X_speech), 1) < 0.5;
    stim_order = stim_order(covered(stim_order));
end

stim_names = C.stim_names; category_labels = C.category_labels; %#ok<NASGU>
category_assignments = C.category_assignments; category_idx = C.category_idx; %#ok<NASGU>
save(mkpdir(out), 't', 'X_speech', 'X_nonsel', 'stim_names', 'category_labels', ...
    'category_assignments', 'category_idx', 'stim_order');
fprintf('Saved %s\n', out);
end

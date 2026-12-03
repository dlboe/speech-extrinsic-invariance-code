function [SLR, t_win, word_durs, scrambling_set, target] = get_data_SLR(subjid, experiment, good_elec, stim_names, seg_win, alignment_point, varargin)

raw_directory = my_root_directory;

% initialize default parameters structure
clear I;
I.remove_outliers = false; % whether to remove outliers
[I,~] = parse_optInputs_keyvalue(varargin, I);

% run outlier detection if necessary
if I.remove_outliers
    outlier_directory = [raw_directory '/' experiment '/outliers/sam-central-samples-75-5x/broadband_gamma/' subjid '/values/'];
    if ~exist(outlier_directory)
        outlier_detection_central_samples_per_rep(subjid);
    end
end

% read in data and outliers for all stimuli
% D: {stim}[time, rep, electrode]
n_stim = length(stim_names);
D = cell(1, n_stim);
Omask = cell(1, n_stim);
for i = 1:n_stim

    MAT_file = [raw_directory '/' experiment '/broadband_gamma/' subjid '/' stim_names{i} '.mat'];
    if exist(MAT_file)
	    X = load(MAT_file, 'D');

        % read in outliers for each repetition
        n_reps = size(X.D, 2);
        Om = false(size(X.D));

        for j = 1:n_reps
            outlier_file = [raw_directory '/' experiment '/outliers/sam-central-samples-75-5x/broadband_gamma/' subjid '/values/' stim_names{i} '-rep' num2str(j)];
            load(outlier_file, 'O');
            Om(:,j,:) = O;
        end
    
	    D{i} = X.D;
        Omask{i} = Om;

    else % if that stimulus doesn't exist for that subject (e.g., UR28 doesn't have 'random-normal-order2-async-variation')

        D{i} = NaN(size(X.D));
        Omask{i} = NaN(size(Om));

    end

end
sr = 100; % data sampling rate
resp_win = [-4, 4];

% average odd and even repetitions for good electrodes
% D: {stim}[time, split/rep, electrode]
n_reps = size(D{1},2);
odd_reps = 1:2:n_reps;
even_reps = 2:2:n_reps;
odd_reps = odd_reps(1:length(even_reps));
for i = 1:n_stim
	D{i} = cat(2, mean(D{i}(:,odd_reps,good_elec),2,'omitnan'), mean(D{i}(:,even_reps,good_elec),2,'omitnan'));
    D{i} = reshape(D{i}, size(D{i},1), [], numel(good_elec));
    M{i} = Omask{i};
    M{i} = cat(2, any(M{i}(:,odd_reps,good_elec),2), ...
              any(M{i}(:,even_reps,good_elec),2));
    M{i} = reshape(M{i}, size(M{i},1), [], numel(good_elec));
end
n_reps = 2;
n_elec = size(D{1},3);

% convert to PSC
baseline = nan(n_stim, 2, n_elec);
for i = 1:n_stim
	n_tps = size(D{i},1);
	t = (0:n_tps-1)/sr + resp_win(1);
	baseline(i,:,:) = median(D{i}(t > -0.5 & t < 0,:,:),1,'omitnan');
end
baseline = median(baseline,1,'omitnan');
for i = 1:n_stim
	D{i} = (D{i}-baseline)./baseline;
end

% concatenate repetition and electrode dimension
% -> {stim}[time, channel(rep, elec)]
if n_elec > 1
    for i = 1:n_stim
	    D{i} = unravel(D{i}, 2:3);
        M{i} = unravel(M{i}, 2:3);
    end
end
	
% get SLR matrix
% SLR: [seg, time, stim, channel(rep, elec)]
[SLR, t_win, word_durs, scrambling_set, target] = slr_from_timeseries_wrapper(D, M, sr, resp_win, experiment, stim_names, seg_win, alignment_point, 'remove_outliers', I.remove_outliers);

% separate out repetition and electrode dimension
% -> [seg, time, stim, rep, elec]
[n_seg, n_tps, ~, ~] = size(SLR);
SLR = reshape(SLR, [n_seg, n_tps, n_stim, n_reps, n_elec]);
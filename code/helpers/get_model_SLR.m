function [SLR, t_win, word_durs, scrambling_set, target] = get_model_SLR(model, subjid, experiment, good_elec, stim_names, seg_win, alignment_point)

% read in data for all stimuli
% D: {stim}[time, elec]
n_stim = length(stim_names);
P = cell(1, n_stim);
for i = 1:n_stim
	y_hat = get_model_prediction(model, subjid, stim_names{i});
    P{i} = mean(y_hat,2);
    P{i} = reshape(P{i}, size(P{i},1), [], numel(good_elec));  % force [time x 1 x elec]
end
n_elec = numel(good_elec);
sr = 100; % data sampling rate
resp_win = [-1, 1];

% simulate perfectly reliable predictions on second dimension
% P: {stim}[time, rep, elec]
n_reps = 2;
for i = 1:n_stim
    P{i} = cat(3, P{i}, P{i});
    P{i} = permute(P{i}, [1, 3, 2]);
    P{i} = reshape(P{i}, size(P{i},1), n_reps, n_elec);
end

% concatenate repetition and electrode dimension
% -> {stim}[time, channel(rep, elec)]
for i = 1:n_stim
    if n_elec > 1
        P{i} = unravel(P{i}, 2:3);
    end
end

% create dummy mask to match input arguments for neural data
for i = 1:length(P)
    M{i} = ones(size(P{i}));
end

% get SLR matrix
% SLR: [seg, time, stim, channel(rep, elec)]
[SLR, t_win, word_durs, scrambling_set, target] = slr_from_timeseries_wrapper(P, M, sr, resp_win, experiment, stim_names, seg_win, alignment_point);

% separate out repetition and electrode dimension
% -> [seg, time, stim, rep, elec]
[n_seg, n_tps, ~, ~] = size(SLR);
SLR = reshape(SLR, [n_seg, n_tps, n_stim, n_reps, n_elec]);
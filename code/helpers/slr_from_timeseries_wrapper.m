function [SLR_data, t_seg_win, word_durs, scrambling_set, target] = slr_from_timeseries_wrapper(D, M, sr, data_win, experiment, stim_names, seg_win, alignment_point, varargin)

% -- Input --
% D: {stim}[time, channel]
% M: {stim}[time, channel] outlier mask
% sr: sampling rate of the data
% data_win: e.g., [-4, 4] indicates data is from 4 seconds before stim onset to 4 seconds after offset
% stim_names: cell array of stimulus names
% seg_win: window in seconds around each segment to compute responses
% alignment_point: 'onset' or 'offset' for segment alignment
% 
% -- Output -- 
% SLR_data: [seg, time, stim, channel]
 
[~, ~, ~, stimuli_directory] = my_root_directory;

% initialize default parameters structure
clear I;
I.remove_outliers = false; % whether to remove outliers
[I,~] = parse_optInputs_keyvalue(varargin, I);

% parameters
n_seg = 338;
n_stim = length(stim_names);
n_channels = size(D{1},2);
t_seg_win = (seg_win(1):1/sr:seg_win(2))';
SLR_data = nan(n_seg, length(t_seg_win), n_stim, n_channels);
for i = 1:n_stim

	% load word onset times and durations
	% also load and return scrambling set and target info
	load([stimuli_directory '/' experiment '/metadata/word-info/' stim_names{i} '.mat'], 'W', 'word_onset_in_seq');
	assert(n_seg == length(word_onset_in_seq));
	assert(n_seg == length(W.word));
	word_durs = W.dur;
	if i == 1
		scrambling_set = W.scrambling_subset;
		target = W.target;
	end

	switch alignment_point
		case 'onset'
			word_alignment_time = word_onset_in_seq; % add onset to window
		case 'offset'
			word_alignment_time = word_onset_in_seq + word_durs;
		otherwise
			error('Switch fell through');
	end
	[SLR_temp, outlier_mask] = slr_from_timeseries(D{i}, M{i}, sr, data_win(1), word_alignment_time, seg_win);

    if I.remove_outliers
        SLR_temp(outlier_mask) = NaN;
    end

    SLR_data(:,:,i,:) = SLR_temp;

end
function [SLR, outlier_mask] = slr_from_timeseries(D, M, sr, time_first_sample, seg_alignment_time, seg_win)
% 
% -- Input --
% D: [time, channel/electrode] with timeseries for each channel
% sr: sampling rate in Hz
% time_first_sample: time of the first sample in seconds
% seg_alignment_time: [seg, 1] vector indicating the alignment time for each segment (usually segment onset)
% seg_win: 2-element vector indicating start and end of time window relative to segment onset/offset
% 
% -- Output --
% SLR: [seg, time, channel/electrode]

[n_tps, n_channels] = size(D);
t_data = (0:n_tps-1)'/sr + time_first_sample; % data time stamps in seconds
t_seg_win = (seg_win(1):1/sr:seg_win(2))'; % time stamps for the window, relative to seg onset/offset
n_seg = length(seg_alignment_time); % total number of segments

SLR = nan(n_seg, length(t_seg_win), n_channels);
outlier_mask = false(n_seg, length(t_seg_win), n_channels);
for k = 1:n_seg
	t_seg_win_absolute = seg_alignment_time(k) + t_seg_win; % add segment onset to window
	xi = t_seg_win_absolute > t_data(1) & t_seg_win_absolute < t_data(end); % find valid timepoints
	SLR(k,xi,:) = interp1(t_data, D, t_seg_win_absolute(xi)); % interpolate those timepoints
    m = interp1(t_data, double(M), t_seg_win_absolute(xi), 'nearest'); % interpolate outlier mask, using nearest-neighbor interpolation (to avoid edge artifacts)
    outlier_mask(k,xi,:) = m > 0; % threshold interpolated outlier mask
end

end
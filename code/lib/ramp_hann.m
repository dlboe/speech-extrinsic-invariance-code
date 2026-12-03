function y = ramp_hann(x,ramp_dur,sr,varargin)

% Apply hanning/raised-cosine window to the beginning and end of a signal
% 
% -- Inputs --
% 
% x: signal to be ramped
% 
% ramp_dur: duration of the ramp/window
% 
% sr: sampling rate of the signal
% 
% -- Example: Ramp a ones vector -- 
% 
% sr = 20e3;
% ramp_dur = 0.2;
% signal_dur = 1;
% x = ones(signal_dur*sr,1);
% y = ramp_hann(x, ramp_dur, sr);
% plot((0:sr*signal_dur-1)'/sr,[x,y]);
% xlabel('Time (s)'); ylabel('Waveform Amplitude');
% legend('Original', 'Ramped');
% 
% 2020-09-08: Modified code to prevent down ramp overwriting up ramp, and
% code now throws an error when the length of the signal is less than twice
% the ramp duration.
% 
% 2021-06-17: Made it possible to just apply ramp to left and right side.

clear I;
I.side = 'both';
I = parse_optInputs_keyvalue(varargin, I);

if length(x) < (2*ramp_dur*sr)
    error('Signal x should be twice as long as the ramp duration.')
end

% number of channels
n_channels = size(x,2);

% create window
n_smp_win = ramp_dur*sr;
t = (0:n_smp_win-1)';
period = (n_smp_win-1)*2;
win = 0.5 * (1 - cos(2*pi*t/period));

y = x;
if any(ismember({'both', 'left'}, I.side))
    y(t+1,:) = x(t+1,:) .* repmat(win, 1, n_channels);
end
if any(ismember({'both', 'right'}, I.side))
    y(end-t,:) = y(end-t,:) .* repmat(win, 1, n_channels);
end

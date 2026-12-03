function delay = compute_CC_delay(CC, t, sr, fwhm)

% Compute the delay of the ceiling correlation of each electrode.
% First the data is smoothed, and then the time to half maximum is
% computed.

% pre-allocate
delay = nan(size(CC,2),1);

% smooth
CC_sm = mysmooth(CC, sr, fwhm);

% find maximum
[max_val, max_smp] = max(CC_sm(t>0,:));

% find timepoint of maximum
t_pos = t(t>0);
t_max = t_pos(max_smp);

%  compute time to half maximum
half_max = max_val/2;
for i = 1:length(half_max)
    [~,xi] = min(abs(CC_sm(t>0 & t<t_max(i), i)-half_max(i)));
    if isempty(xi)
        delay(i) = nan;
    else
        delay(i) = t_pos(xi);
    end
end

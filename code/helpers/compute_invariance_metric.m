function [invar, CC_mean, IC_mean] = compute_invariance_metric(CC, IC, t, t_lim, varargin)

% Averages CC and IC for a certain time window post-onset, and then
% computes invariance metric.
%
% CC & IC : dimension [samples x electrodes]
% t : time vector
% t_lim : end of averaging time window

clear I;
I.CC_threshold = [];
I = parse_optInputs_keyvalue(varargin, I);

x = mean(IC(t > 0 & t < t_lim,:));
y = mean(CC(t > 0 & t < t_lim,:));

% optional CC threshold
if I.CC_threshold
    y(y < I.CC_threshold) = NaN;
end

invar = x./y;

if nargout > 1
    CC_mean = y;
end

if nargout > 2
    IC_mean = x;
end
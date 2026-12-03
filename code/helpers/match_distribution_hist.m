function [Y_resampled, selected_indices] = match_distribution_hist(X, Y)
%MATCH_DISTRIBUTION_HIST Resamples Y (with replacement) to match the histogram of X
% Ignores NaNs and ensures output length matches non-NaN X length.
%
%   [Y_resampled, selected_indices] = match_distribution_hist(X, Y)
%
%   Inputs:
%       X - Target vector (distribution to match, may contain NaNs)
%       Y - Source vector (from which to sample, may contain NaNs)
%
%   Outputs:
%       Y_resampled - Resampled version of Y matching histogram of X (same length as non-NaN X)
%       selected_indices - Indices in original Y used for resampling

    % Remove NaNs
    X_clean = X(~isnan(X));
    Y_clean = Y(~isnan(Y));
    Y_orig_indices = find(~isnan(Y));  % Mapping to original indices

    if isempty(X_clean) || isempty(Y_clean)
        error('Input vectors X and Y must each contain at least one non-NaN value.');
    end

    n_samples = length(X_clean);  % Match this many samples

    % Sort for empirical CDF mapping
    X_sorted = sort(X_clean(:));
    quantiles = linspace(0, 1, n_samples);

    % Invert X CDF to get target values
    X_target_vals = interp1(linspace(0, 1, length(X_sorted)), X_sorted, quantiles, 'linear', 'extrap');

    % Match to nearest Y_clean values
    Y_resampled = zeros(size(X_target_vals));
    selected_indices = zeros(size(X_target_vals));

    for i = 1:n_samples
        [~, idx] = min(abs(Y_clean - X_target_vals(i)));
        Y_resampled(i) = Y_clean(idx);
        selected_indices(i) = Y_orig_indices(idx);  % Original index in Y
    end
end

function E = ci68(X)
% ci68 - central 68% interval of bootstrap samples, per column: [2 x ncol]
% (16th/84th percentiles). Same interval definition the timecourse bands use.
Q = figure_params();
E = central_interval_from_samples(X, Q.ci_plot, 'NaN_frac', 1);
end

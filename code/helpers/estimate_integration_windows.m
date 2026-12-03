function int_width = estimate_integration_windows(SLR, S, project_directory, stim_directory, varargin)
% Estimate integration windows from an SLR matrix (neural data or model predictions).
%
%   SLR : [seg, time, stim, rep, elec] response matrix (neural or model)
%   tag : '' for data; a model name to keep each model's cached fit separate
%
%   int_width : [n_elec x 1] best integration period (sec), NaN where logP_gaussfit <= 3
%   xi        : [n_elec x 1] logical, electrodes with logP_gaussfit > 3

clear I;
I.overwrite = true;
I.bin_edges = 0.05:0.05:0.6;
I.logP_thresh = 3;
I.model_name = '';
I = parse_optInputs_keyvalue(varargin, I);

[~, ~, ~, ~, n_channels] = size(SLR);
t = S.t_win;

% --- bin words by duration ---
rates = {'normal', 'fast', 'slow'};
n_rates = numel(rates);

n_words = 338;
durs = nan(n_words, n_rates);
for q = 1:n_rates
    X = load([stim_directory '/metadata/word-info/natural-' rates{q} '.mat']);
    durs(:,q) = X.W.dur;
end

n_bins = numel(I.bin_edges)-1;
bin_string = 'bins';
for j = 1:numel(I.bin_edges)
    bin_string = [bin_string sprintf('_%d', round(1000*I.bin_edges(j)))];
end

n_words_per_bin_and_rate = nan(n_bins, n_rates);
for q = 1:n_rates
    for j = 1:n_bins
        n_words_per_bin_and_rate(j,q) = sum(durs(:,q) >= I.bin_edges(j) & durs(:,q) < I.bin_edges(j+1));
    end
end

mean_segdur = nan(1, n_bins);
for j = 1:n_bins
    xidur = durs >= I.bin_edges(j) & durs < I.bin_edges(j+1);
    mean_segdur(j) = geomean(durs(xidur));
end

% --- CCC and noise ceiling per duration bin ---
CCC_dur = nan(length(t), n_bins, n_channels);
NC_dur  = nan(length(t), n_bins, n_channels);
NC_splits_dur = nan(length(t), n_bins, n_channels, 2);
for j = 1:n_bins
    if isempty(I.model_name), fprintf('CCC for bin %d of %d\n', j, n_bins);
    else,            fprintf('%s: CCC for bin %d of %d\n', I.model_name, j, n_bins); end
    drawnow;
    [CCC, NC, ~, ~, ~, NC_splits] = ccc_pair_wrapper_folds(SLR, rates, S.stim_names, 'dur', I.bin_edges([j,j+1]));
    CCC = mean(CCC,4);
    NC  = mean(NC,4);
    NC_splits = squeeze_dims(mean(NC_splits,4),4:5);
    w = n_words_per_bin_and_rate(j,:); w = w/sum(w);
    CCC_dur(:,j,:)         = CCC(:,:,1)*w(1) + CCC(:,:,2)*w(2) + CCC(:,:,3)*w(3);
    NC_dur(:,j,:)          = NC(:,:,1)*w(1)  + NC(:,:,2)*w(2)  + NC(:,:,3)*w(3);
    NC_splits_dur(:,j,:,:) = NC_splits(:,:,1,:)*w(1) + NC_splits(:,:,2,:)*w(2) + NC_splits(:,:,3,:)*w(3);
end
NC_splitmean_dur = mean(NC_splits_dur,4);
assert(all(abs(NC_splitmean_dur(:)-NC_dur(:))<0.01));
NC_err_dur = (NC_splits_dur(:,:,:,1)/2 - NC_splits_dur(:,:,:,2)/2).^2;

% --- format for model fit ---
clear L;
L.unique_segs = mean_segdur*1000;
L.sr = 100;
L.lag_t = t(:)';
L.same_context = NC_dur;
L.diff_context = CCC_dur;
L.same_context_err = NC_err_dur;
assert(sum(isnan(L.same_context(:)))==0);
assert(sum(isnan(L.diff_context(:)))==0);
assert(sum(isnan(L.same_context_err(:)))==0);
L.n_total_segs = sum(n_words_per_bin_and_rate,2);
L.channels = 1:n_channels;
L.chnames = S.elec_names;
L.rampwin = 'hann';
L.rampdur = 0.0312;

% keep data ('') and each model in separate caches / output dirs
model_ps  = ''; model_dir = '';
if ~isempty(I.model_name), model_ps = ['_' I.model_name]; model_dir = [I.model_name '/']; end
L.param_string     = [S.SLR_param_string '_' bin_string model_ps];
L.figure_directory = [project_directory '/model-windows-figures/' S.SLR_param_string '/' model_dir bin_string];
L.output_directory = [project_directory '/model-windows/' S.SLR_param_string '/' model_dir bin_string];

% --- fit (slow, better version) ---
fit = modelfit_cross_context_corr(L, ...
    'plot_figure', false, 'lossfn', 'sqerr', ...
    'shape', 1:5, 'nintper', 100, 'intper_range', [1/32, 1], ...
    'delay_range', [0, 0], 'boundstrength', [0, 0.25, 0.5, 1, 2], ...
    'nullsmps', 100, 'overwrite', I.overwrite);

% --- outputs: full-length, NaN where fit unreliable ---
xi = fit.logP_gaussfit > I.logP_thresh;
int_width = nan(n_channels, 1);
int_width(xi) = fit.best_intper_sec(xi);


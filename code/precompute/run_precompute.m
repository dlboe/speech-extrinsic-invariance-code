function P = run_precompute(varargin)
% run_precompute - load the SLR data and compute every quantity shared
% across more than one figure/stat script: baseline CC/IC, speech
% selectivity, anatomical ROI labels, bootstrap ceilings, response delay,
% integration windows, individual-electrode invariance, and electrode sets
% for three response-latency bins.
%
% Figure-specific things (matched electrode sets, STRF model predictions,
% permutation-test null distributions, per-vartype CC/IC decomposition)
% are deliberately NOT here -- they're computed once inside the one figure
% script that needs them.
%
% Usage:
%   P = run_precompute();                       % use caches where possible
%   P = run_precompute('overwrite_boot', true);  % force full recompute
%
% Returns a struct P with fields used throughout code/figures/*.m.

setup_paths();
C = config();

clear I;
I.overwrite_SLR         = false;
I.overwrite_selectivity = false;
I.overwrite_boot        = false;   % the expensive CC/IC bootstrap ceilings
I.overwrite_precompute  = false;   % everything else in this function
I.nboot                 = 1000;
I = parse_optInputs_keyvalue(varargin, I);

% ---- key parameters (must match what the manuscript's analyses used) ----
label            = 'hand-audctx';
alignment_point  = 'onset';
logP_thresh      = 5;
abs_thresh       = 0.05;
denoise          = 'none';
version          = 'all';
remove_outliers  = true;

nboot            = I.nboot;
fit_win          = [0 0.5];   % window (s) for invariance-strength ratio
t_lim            = 0.5;       % upper time limit for ROI invariance metric
cc_boot_thresh   = 0.01;      % per-bootstrap CC floor when forming IC/CC ratio
log_se_thresh    = 0.5;       % delay reliability cutoff (octaves)
invar_se_thresh  = 0.15;      % single-electrode invar reliability cutoff

thresh_sel    = 0.4;
thresh_nonsel = 0.1;
thresh_rel    = 0.1;

project_directory = C.derived_directory;

%% Load the SLR data matrix

MAT_file = get_data_SLR_wrapper(logP_thresh, abs_thresh, label, alignment_point, denoise, ...
    I.overwrite_SLR, 'version', version, 'remove_outliers', remove_outliers);
S = load(MAT_file);
% Experiment names must match the stimulus folders (stimuli/v1, stimuli/v2).
% The stored SLR file uses the full names 'syllable-invariances_v1/_v2/_v3';
% 'v3' (participant UR28) used an identical copy of the v2 stimulus set.
S.experiment_names = strrep(regexprep(S.experiment_names, '^syllable-invariances_', ''), 'v3', 'v2');
t = S.t_win;
sr = 1/(t(2)-t(1));
[n_seg, n_tps, n_stim, n_rep, n_elec] = size(S.SLR); %#ok<ASGLU>

% anatomical ROI labels: read from the cached SLR file if present; otherwise
% computed here and appended to that file.
if ~isfield(S, 'roi_idx')
    fprintf('roi_idx not found in SLR cache -- computing anatomical ROI labels...\n');
    label_names = {'cortex','stg','sts','te10-te12','te11','pp','pt'};
    hemis_list  = {'rh', 'lh'};
    label_map   = nan(163842, 2);
    for h = 1:2
        for l = 1:length(label_names)
            label_fname = [C.electrode_localization_directory ...
                '/freesurfer/myfsaverage/label/' hemis_list{h} '.' label_names{l} '.label'];
            lb = read_label(label_fname);
            label_map(lb.vnums+1, h) = l; % zero-indexed label vertices
        end
    end
    roi = nan(n_elec, 1);
    for i = 1:n_elec
        switch S.hemis{i}
            case 'rh', roi(i) = label_map(S.fsav_verts(i), 1);
            case 'lh', roi(i) = label_map(S.fsav_verts(i), 2);
        end
    end
    S.roi_names = label_names;
    S.roi_idx = roi;
    roi_names = label_names; roi_idx = roi; %#ok<NASGU>
    save(MAT_file, 'roi_names', 'roi_idx', '-append');
end

%% Baseline CC & IC across rates (starting point for nearly every figure)
%
% CC ("ceiling correlation") is the cross-context correlation between two
% clean (no acoustic variation) presentations of the same word segment --
% the noise ceiling, i.e. the best invariance could possibly look given the
% electrode's own reliability. IC ("invariant correlation") is the same
% cross-context correlation but between a clean presentation and one with
% acoustic variation added. Invariance strength is then IC/CC: how close a
% site's response to a *varied* stimulus gets to its own noise ceiling.
% Both are averaged across the three variation types (background sounds,
% reverberation, spectral filtering) and the three speech rates.

CC = ccc_pair_wrapper(S.SLR, {'normal', 'fast', 'slow'}, S.stim_names, 'vartype', {'background', 'reverb', 'filter'});
IC = ccc_pair_wrapper(S.SLR, {'normal-variation', 'fast-variation', 'slow-variation'}, S.stim_names, 'vartype', {'background', 'reverb', 'filter'});

%% Speech selectivity
%
% Each electrode's speech-selectivity index (SI) was computed in a separate
% natural-sounds experiment and cached per-subject; here we just pool those
% per-subject bootstrap distributions and threshold on the median SI and its
% bootstrap SD to get two well-separated, reliably-classified groups:
% speech-selective (SI > thresh_sel) and non-selective (SI < thresh_nonsel).

selectivity_file = [project_directory '/speech-selectivity/selectivity_' num2str(n_elec) '-elec.mat'];
elecgroup_file   = [project_directory '/electrode-groups/electrode-groups_speech-sel-' ...
    num2str(thresh_sel) '_non-sel-' num2str(thresh_nonsel) '_' num2str(n_elec) '-elec.mat'];

if ~exist(selectivity_file, 'file') || ~exist(elecgroup_file, 'file') || I.overwrite_selectivity

    contrast_name = 'maxspeech_maxnonspeech';
    selectivity_bstrap = [];
    for s = 1:length(S.all_subjid)
        subjid = S.all_subjid{s};
        subj_MAT_file = [project_directory '/speech-selectivity/' subjid '.mat'];
        if exist(subj_MAT_file, 'file')
            X = load(subj_MAT_file);
            sel_bstrap = X.S.(contrast_name).selectivity_bstrap(:, S.good_elec{s});
        else
            sel_bstrap = nan(nboot, length(S.good_elec{s}));
        end
        selectivity_bstrap = [selectivity_bstrap, sel_bstrap]; %#ok<AGROW>
    end

    selectivity = median(selectivity_bstrap, 1);
    sel_std = std(selectivity_bstrap);

    speech_sel_elec = find(selectivity > thresh_sel & sel_std < thresh_rel);
    non_sel_elec = find(selectivity < thresh_nonsel & sel_std < thresh_rel);

    save(mkpdir(selectivity_file), 'selectivity', 'selectivity_bstrap');
    save(mkpdir(elecgroup_file), 'non_sel_elec', 'speech_sel_elec', 'sel_std');
else
    load(selectivity_file, 'selectivity');
    load(elecgroup_file, 'non_sel_elec', 'speech_sel_elec');
end

%% Heavy bootstrap ceilings (own cache; large, -v7.3)
%
% For every confidence interval and p-value in the paper, CC and IC are
% recomputed on `nboot` (1000) resamples of subjects-then-electrodes
% ("hierarchical" bootstrap, so a whole subject's electrodes are resampled
% together, not electrodes independently -- this respects the fact that
% electrodes within a subject aren't independent observations). This block
% produces the full [time x electrode x nboot] resampled CC/IC arrays that
% every later bootstrap-based statistic in this package draws from, so it
% only has to be computed once and is cached to disk (it's the single
% slowest step in the whole pipeline).

boot_file = [project_directory '/precomputed/CC-IC-boot_' num2str(nboot) 'boot_' num2str(n_elec) '-elec.mat'];
if ~exist(boot_file, 'file') || I.overwrite_boot
    [~, ~, ~, CC_boot_full] = ccc_pair_wrapper(S.SLR, {'normal', 'fast', 'slow'}, S.stim_names, ...
        'vartype', {'background', 'reverb', 'filter'}, 'bootstrap', true, 'nboot', nboot, 'average_scramsets', true);
    [~, ~, ~, IC_boot_full] = ccc_pair_wrapper(S.SLR, {'normal-variation', 'fast-variation', 'slow-variation'}, S.stim_names, ...
        'vartype', {'background', 'reverb', 'filter'}, 'bootstrap', true, 'nboot', nboot, 'average_scramsets', true);
    save(mkpdir(boot_file), 'CC_boot_full', 'IC_boot_full', '-v7.3');
else
    load(boot_file, 'CC_boot_full', 'IC_boot_full');
end

%% Derived quantities (delay, integration window, individual-electrode invariance)

precompute_file = [project_directory '/precomputed/derived-quantities_' num2str(n_elec) '-elec.mat'];
required_fields = {'delay_all', 'log_delay_all', 'delay_boot', 'delay_se', 'log_delay_se', 'delay_reliable', ...
    'int_win', 'invar_indiv', 'invar_boot_sd', 'inv_var', 'invar_boot_n', 'invar_reliable', ...
    'CC_win_mean', 'IC_win_mean', 'invar_indiv_rom', 'cc_thresh_elec', 'has_selectivity', ...
    'cc_thresh_mask', 'elec_sets', 'set_names', 'delay_bin_elec'};
cache_stale = ~exist(precompute_file, 'file') || ~all(ismember(required_fields, who('-file', precompute_file)));

if cache_stale || I.overwrite_precompute

    t_idx = S.t_win >= fit_win(1) & S.t_win <= fit_win(2);

    % Response latency ("delay"): the time for each electrode's CC
    % timecourse to reach half its peak, used throughout the paper as a
    % functional proxy for how high up the cortical hierarchy an electrode
    % sits (higher-order regions respond later). Recomputing delay on each
    % of the 1000 bootstrap resamples (not just once on the real data) is
    % what lets us report a reliability (log2-SE) for every electrode's
    % delay estimate, and exclude electrodes whose delay is too noisy to
    % trust for any analysis that bins or matches on it.
    delay_all     = compute_CC_delay(CC, t, sr, 50);
    log_delay_all = log2(delay_all);
    delay_boot    = nan(n_elec, nboot);
    for b = 1:nboot
        delay_boot(:, b) = compute_CC_delay(CC_boot_full(:,:,b), t, sr, 50);
    end
    delay_se     = std(delay_boot, 0, 2, 'omitnan');
    log_delay_se = std(log2(delay_boot), 0, 2, 'omitnan');
    delay_reliable = log_delay_se < log_se_thresh;
    delay_reliable = delay_reliable(:);
    fprintf('delay reliability (log2-SE < %.2f): %d / %d electrodes kept\n', ...
        log_se_thresh, sum(delay_reliable), n_elec);

    % Temporal integration window: a second, independent proxy for
    % hierarchical position, estimated via the "temporal context
    % invariance" (TCI) method -- how long a stretch of surrounding context
    % a site's response depends on. Longer windows indicate a later,
    % higher-order processing stage. See estimate_integration_windows.m for
    % the model-fitting details.
    stim_directory = [C.stimuli_directory '/v2'];
    int_win = estimate_integration_windows(S.SLR, S, project_directory, stim_directory, 'overwrite', false);

    % Per-electrode invariance strength (IC/CC, averaged 0-500ms post-onset)
    % computed on every bootstrap resample, so each electrode gets both a
    % point estimate (invar_indiv) and its own precision (invar_boot_sd).
    % inv_var (inverse variance) is used downstream to size scatter-plot
    % dots by reliability -- noisier electrodes get smaller, less visually
    % prominent markers. A CC floor (cc_boot_thresh) excludes bootstrap
    % samples where the ceiling itself is too close to zero for the ratio
    % to be meaningful. Each bootstrap value is itself a ratio of window
    % means (mean IC / mean CC), so invar_boot_sd is the bootstrap standard
    % error of the ratio-of-means estimate (invar_indiv_rom below).
    invar_boot_ratio_thresh = nan(n_elec, nboot);
    for b = 1:nboot
        cc_b = mean(CC_boot_full(t_idx, :, b), 1)';
        ic_b = mean(IC_boot_full(t_idx, :, b), 1)';
        valid_b = cc_b > cc_boot_thresh;
        invar_boot_ratio_thresh(valid_b, b) = ic_b(valid_b) ./ cc_b(valid_b);
    end
    invar_indiv   = mean(invar_boot_ratio_thresh, 2, 'omitnan');
    invar_boot_sd = std(invar_boot_ratio_thresh,  0, 2, 'omitnan');
    invar_boot_n  = sum(~isnan(invar_boot_ratio_thresh), 2);
    inv_var       = 1 ./ (invar_boot_sd .^ 2);
    inv_var(~isfinite(inv_var)) = NaN;
    invar_indiv = invar_indiv(:); invar_boot_sd = invar_boot_sd(:); inv_var = inv_var(:);
    invar_reliable = invar_boot_sd(:) < invar_se_thresh;

    % Alternative per-electrode invariance and electrode sets:
    % `invar_indiv_rom` is invariance computed as a ratio of window means
    % (rather than the mean of bootstrap ratios above; the two agree closely),
    % used by the model-comparison scatter plots (model_panels.m).
    % `elec_sets`/`set_names` bundle every electrode with a defined
    % selectivity and invariance, and the subset that is additionally
    % restricted to a minimum CC (so very unreliable electrodes don't
    % dominate a scatter plot).
    CC_win_mean = mean(CC(t_idx, :))';
    IC_win_mean = mean(IC(t_idx, :))';
    invar_indiv_rom = nan(n_elec, 1);
    valid_point = CC_win_mean > cc_boot_thresh;
    invar_indiv_rom(valid_point) = IC_win_mean(valid_point) ./ CC_win_mean(valid_point);
    cc_thresh_elec  = 0.05;
    has_selectivity = ~isnan(selectivity') & ~isnan(invar_indiv);
    cc_thresh_mask  = has_selectivity & (CC_win_mean > cc_thresh_elec);
    elec_sets = {find(has_selectivity), find(cc_thresh_mask)};
    set_names = {'all-elec', ['CC-thresh' num2str(cc_thresh_elec)]};

    % electrode sets for three response-latency bins (delay-reliable
    % electrodes only), with fixed edges at 20/50/80 ms (Fig 3D's bin
    % boundaries).
    n_bins = 3;
    delay_edges = [20 50 80 Inf] / 1000;
    all_elec_v = (1:n_elec)';
    all_elec_v = all_elec_v(delay_reliable(all_elec_v));
    q = delay_all(all_elec_v);
    delay_bin_elec = cell(1, n_bins);
    for i = 1:n_bins
        if i < n_bins
            in_bin = q >= delay_edges(i) & q < delay_edges(i+1);
        else
            in_bin = q >= delay_edges(i) & q <= delay_edges(i+1);
        end
        delay_bin_elec{i} = all_elec_v(in_bin);
    end

    save(mkpdir(precompute_file), ...
        'delay_all', 'log_delay_all', 'delay_boot', 'delay_se', 'log_delay_se', 'delay_reliable', ...
        'int_win', 'invar_indiv', 'invar_boot_sd', 'inv_var', 'invar_boot_n', 'invar_reliable', ...
        'CC_win_mean', 'IC_win_mean', 'invar_indiv_rom', 'cc_thresh_elec', 'has_selectivity', ...
        'cc_thresh_mask', 'elec_sets', 'set_names', 'delay_bin_elec');
else
    load(precompute_file);
end

%% Assemble output struct

P.S = S; P.t = t; P.sr = sr; P.n_elec = n_elec;
P.CC = CC; P.IC = IC;
P.CC_boot_full = CC_boot_full; P.IC_boot_full = IC_boot_full;
P.selectivity = selectivity; P.speech_sel_elec = speech_sel_elec; P.non_sel_elec = non_sel_elec;
P.thresh_sel = thresh_sel; P.thresh_nonsel = thresh_nonsel; P.thresh_rel = thresh_rel;
P.delay_all = delay_all; P.log_delay_all = log_delay_all; P.delay_reliable = delay_reliable;
P.delay_se = delay_se; P.log_delay_se = log_delay_se;
P.int_win = int_win;
P.invar_indiv = invar_indiv; P.invar_boot_sd = invar_boot_sd; P.inv_var = inv_var;
P.invar_boot_n = invar_boot_n; P.invar_reliable = invar_reliable;
P.CC_win_mean = CC_win_mean; P.IC_win_mean = IC_win_mean; P.invar_indiv_rom = invar_indiv_rom;
P.cc_thresh_elec = cc_thresh_elec; P.has_selectivity = has_selectivity; P.cc_thresh_mask = cc_thresh_mask;
P.elec_sets = elec_sets; P.set_names = set_names; P.delay_bin_elec = delay_bin_elec;
P.nboot = nboot; P.fit_win = fit_win; P.t_lim = t_lim; P.cc_boot_thresh = cc_boot_thresh;
P.log_se_thresh = log_se_thresh; P.invar_se_thresh = invar_se_thresh;
P.project_directory = project_directory;

end

% OUTLIER_DETECTION_CENTRAL_SAMPLES_PER_REP - Detect outliers using central samples z-scoring
%
% This function identifies outliers in iEEG/ECoG data using a robust z-scoring
% method based on central samples. For each stimulus and repetition, it:
%   1. Z-scores data using only central samples (to avoid outlier effects on SD estimation)
%   2. Identifies timepoints where |z-score| exceeds threshold
%   3. Saves binary outlier matrices (sparse format)
%   4. Generates visualization plots:
%      - Time x electrode heatmap of outliers
%      - Bar plot of outlier fraction per electrode
%
% The central samples method is robust to outliers because it estimates the
% standard deviation using only values near the median, rather than all values.
% This prevents outliers from inflating the SD estimate and making detection less sensitive.
%
% -- Inputs --
% subjid: Subject ID string (e.g., 'UR24', 'HBRL714')
%
% Optional key-value pairs (varargin):
%   'datatype': Data type to process (default: 'broadband_gamma')
%   'figh': Figure handle to reuse (default: creates new figure)
%   'central_interval': Fraction of central samples to use for SD estimation (default: 0.75)
%                      Uses values between (0.5 - central_interval/2) and (0.5 + central_interval/2) quantiles
%   'threshold': Z-score threshold for outlier detection (default: 5)
%                Outliers are identified as |z-score| > threshold
%
% -- Outputs --
% Saves sparse binary outlier matrices to:
%   [raw_directory]/[experiment]/outliers/sam-central-samples-[central_interval*100]-[threshold]x/[datatype]/[subjid]/values/[stim_name]-rep[rep_num].mat
%   (raw_directory is set in config.m)
%   Contains sparse binary matrix 'O' where O=1 indicates outliers
%
% Saves plots to:
%   [outlier_directory]/plots/time-by-electrode/[stim_name]-rep[rep_num].png
%   [outlier_directory]/plots/frac-outliers-per-electrode/[stim_name]-rep[rep_num].png
%
% -- Usage Examples --
% % Basic usage with defaults
% outlier_detection_central_samples_per_rep('UR24');
%
% % Custom central interval and threshold
% outlier_detection_central_samples_per_rep('UR24', 'central_interval', 0.8, 'threshold', 3);
%
% % Process different data type
% outlier_detection_central_samples_per_rep('UR24', 'datatype', 'lfp_0p5_150Hz');
%
% -- Processing Method --
% For each repetition:
%   1. Extract data: [n_timepoints x n_electrodes]
%   2. Z-score using central samples: Z = zscore_using_central_samples(D_rep, central_interval)
%      - Subtracts median from each electrode
%      - Estimates SD using central interval (e.g., 75% of values near median)
%      - Divides by estimated SD to get z-scores
%   3. Identify outliers: O = |Z| > threshold
%   4. Save sparse binary matrix O
%   5. Generate visualization plots
%
% -- Data Format --
% Input data files: [raw_directory]/[experiment]/[datatype]/[subjid]/[stim_name].mat
%   Contains variable 'D' with dimensions [n_timepoints x n_repetitions x n_electrodes]
%
% -- Notes --
% - Experiment version is automatically determined: UR6/UR7 use 'v1', everyone else (including UR28) uses 'v2'
% - Central samples method is more robust than standard z-scoring when outliers are present
% - The central_interval parameter controls how much of the distribution is used for SD estimation
%   (0.75 means using the central 75% of values, excluding the outer 12.5% on each side)
% - Outlier matrices are saved in sparse format for efficient storage
% - Plots use inverted grayscale colormap: white=outlier, black=normal


function outlier_detection_central_samples_per_rep(subjid, varargin)
% OUTLIER_DETECTION_CENTRAL_SAMPLES_PER_REP - Detect outliers using robust z-scoring method
%
% See header documentation above for detailed usage and parameter descriptions.

% Initialize root directory
[raw_directory, ~, ~, stimuli_directory] = my_root_directory;

% Initialize default parameters structure
clear I;
I.datatype = 'broadband_gamma';  % Data type to process
I.figh = matlab.ui.Figure.empty;  % Figure handle (empty = create new)
I.central_interval = 0.75;         % Fraction of central samples for SD estimation (default: 0.75 = 75%)
I.threshold = 5;                  % Z-score threshold: outliers = |z-score| > threshold
[I,~] = parse_optInputs_keyvalue(varargin, I);

% Determine experiment name based on subject ID
[all_subjid, experiment_names, experiment_subject_indices]  = read_subjid('all');
xi = find(contains(all_subjid,subjid));
experiment_index = experiment_subject_indices(xi);
experiment = experiment_names{experiment_index};

% Construct output directory path
% Format: .../outliers/sam-central-samples-[central_interval*100]-[threshold]x/[datatype]/[subjid]
% Example: sam-central-samples-75-5x (75% central interval, threshold=5)
outlier_directory = [raw_directory '/' experiment '/outliers/sam-central-samples-' num2str(round(I.central_interval*100)) '-' num2str(I.threshold) 'x/' I.datatype '/' subjid];

% Load the one shared list of stimulus names (the superset across both
% experiment versions) rather than a per-experiment one -- v1 subjects and
% UR28 are simply missing a couple of stimuli from this list (e.g. UR28
% has no 'random-normal-order2-async-variation'), which the loop below
% skips rather than erroring on.
load([stimuli_directory '/stim_names.mat'], 'stim_names');
n_stim = length(stim_names);

% Initialize or reuse figure handle
figh = I.figh;
if isempty(I.figh);
    figh = figure;
end

% Process each stimulus
for i = 1:n_stim

    % Load data for the current stimulus, skipping any stimulus this
    % subject's experiment version doesn't have (see note above)
    % Data format: D is [n_timepoints x n_repetitions x n_electrodes]
    data_MAT_file = [raw_directory '/' experiment '/' I.datatype '/' subjid '/' stim_names{i} '.mat'];
    if ~exist(data_MAT_file, 'file')
        continue;
    end
    load(data_MAT_file, 'D');
    data_win = [-4, 4];  % Time window of the stored data (s); not used below
    [n_tps, n_rep, n_elec] = size(D);
    
    % Process each repetition separately
    for k = 1:n_rep

        % Extract data for current repetition: [n_timepoints x n_electrodes]
        D_rep = reshape(D(:,k,:), [n_tps, n_elec]);

        % Z-score data using central samples method
        % This method is robust to outliers because it estimates SD using only
        % values near the median (central_interval fraction of the distribution)
        % For each electrode, it:
        %   1. Subtracts the median
        %   2. Estimates SD from central samples (e.g., 75% of values near median)
        %   3. Divides by estimated SD to get z-scores
        Z = zscore_using_central_samples(D_rep, I.central_interval);
        
        % Identify outliers: absolute z-score exceeds threshold
        % O is binary matrix: 1 = outlier, 0 = normal
        O = abs(Z) > I.threshold;

        % Convert to sparse format for efficient storage (most values are 0)
        % Save binary outlier matrix
        O = sparse(O);
        save(mkpdir([outlier_directory '/values/' stim_names{i} '-rep' num2str(k)]), 'O');

        %% Plot time x electrode heatmap of outliers

        % Convert sparse matrix back to full for visualization
        O = full(O);
        bounds = [0,1];  % Binary colormap bounds (0=normal, 1=outlier)
        cmap = flipud(colormap('gray'));  % Inverted grayscale: white=outlier, black=normal

        % Create heatmap: time (x-axis) vs electrodes (y-axis)
        % Each pixel shows whether that timepoint-electrode pair is an outlier
        clf(figh);
        set(figh, 'Position', [100, 100, 1400, 500]);
        imagesc(O', bounds);  % Transpose so electrodes are on y-axis
        colormap(cmap);
        colorbar;
        title(sprintf('%s, rep %d', stim_names{i}, k));
        xlabel('Time');
        ylabel('Electrodes');
        fname = [outlier_directory '/plots/time-by-electrode/' stim_names{i} '-rep' num2str(k)];
        exportgraphics(figh, mkpdir([fname '.png']), 'Resolution', 150, 'Padding', 'figure');   % whole figure, no cropping

        %% Bar plot of fraction of outliers per electrode

        % Calculate fraction of outliers per electrode
        % Mean across time dimension: [1 x n_electrodes]
        % Each value represents the proportion of timepoints that are outliers for that electrode
        % This helps identify electrodes with consistently high outlier rates
        frac_outliers_per_electrode = mean(O, 1);

        % Create bar plot showing outlier percentage per electrode
        clf(figh);
        set(figh, 'Position', [100, 100, 1400, 300]);
        bar(frac_outliers_per_electrode*100);  % Convert fraction to percentage
        xlabel('Electrodes');
        ylabel('Percentage of outliers');
        set(gca, 'XTick', 1:n_elec, 'XTickLabel', 1:n_elec);
        set(gca, 'FontSize', 5);
        fname = [outlier_directory '/plots/frac-outliers-per-electrode/' stim_names{i} '-rep' num2str(k)];
        exportgraphics(figh, mkpdir([fname '.png']), 'Resolution', 150, 'Padding', 'figure');   % whole figure, no cropping
    end
end
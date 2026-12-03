% run_all - regenerate every figure panel and statistic in the manuscript.
%
% Requires data/ and stimuli/ to be present alongside config.m (see
% README.md); nothing in config.m needs editing.
%
% Output (inside this package):
%   figures/fig1 ... figures/fig5, figures/supp1 ... figures/supp9
%       each panel as name.png / name.pdf, plus an axis-free name_clean.png /
%       name_clean.pdf used when assembling the figures
%   stats/tests_*.mat, stats/bars_*.mat  statistics behind each panel
%   stats/Source Data.xlsx               plotted values, one sheet per figure

setup_paths();

fprintf('=== Precompute (shared across all figures) ===\n');
P = run_precompute();

% Each step below saves its panels to disk before returning, so all figures
% are closed in between to keep the number of open figure windows small.
steps = {
    'fig1_hypothesis_schematics'
    'fig1_example_electrodes'
    'fig2_speech_selectivity'
    'naturalsound_plots'            % Fig 2a; adds to the Fig 2 Source Data sheet, so runs after fig2
    'fig3_hierarchy'
    'fig4_acoustic_models'
    'fig5_adaptation'
    'supp1_permutation_tests'
    'supp2_vartype_barplot'
    'supp3_word_duration'
    'supp4_distortion_magnitude'
    'supp5_lexical_features'
    'supp6_lateralization'
    'supp7_lme_anatomical_roi'
    'supp8_integration_window'
    'supp9_enhanced_model'
    'stats_extra'                   % statistics quoted in the text but not shown in a figure
    'build_source_data'             % collects the plotted values into stats/Source Data.xlsx
    };
for k = 1:numel(steps)
    fprintf('\n=== %s ===\n', steps{k}); tic;
    feval(steps{k}, P);
    close all;
    fprintf('(%.0f s)\n', toc);
end

fprintf('\n=== Done. See figures/ and stats/ ===\n');

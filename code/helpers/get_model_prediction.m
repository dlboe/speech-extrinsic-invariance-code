function y_hat = get_model_prediction(model, subjid, stim_name)
% get_model_prediction - loads the pooled encoding-model predictions
% (data/derived/acoustic-model/predictions/combined_preds.mat) and slices
% out the [time x rep x elec] prediction for one subject/stimulus.
%
% Only two models are used anywhere in this package: 'cochleagram' (the
% linear STRF, Fig 4) and 'combined' (the enhanced model, Supp 9).
% Predictions for both are stored in the same pooled file, as variables
% 'preds_cochleagram'/'preds_combined'. The figure scripts name the models
% 'snh-cochleagram'/'snh-combined' (also the names of the cached model SLR
% files), so the 'snh-' prefix is dropped when looking up the predictions.

[~, derived_directory, ~, ~] = my_root_directory;

fname = [derived_directory '/acoustic-model/predictions/combined_preds.mat'];
vname = ['preds_' regexprep(model, '^snh-', '')];
S = load(fname, vname, 'stim_names');
load([derived_directory '/SLR_matrices/logP5-rel0.05-hand-audctx-onset-none-remove-outliers.mat'], 'all_subjid', 'subj_index');
stim_idx = find(strcmp(S.stim_names, stim_name));
subj_idx = find(~cellfun(@isempty, strfind(all_subjid, subjid)));
elec_idx = find(subj_index==subj_idx);
y_hat = S.(vname){stim_idx}(:,:,elec_idx);

end

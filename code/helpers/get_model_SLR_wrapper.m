function MAT_file = get_model_SLR_wrapper(model, S, overwrite, varargin)

[~, derived_directory, ~, ~] = my_root_directory;

MAT_file = [derived_directory '/model_SLR_matrices/' S.SLR_param_string '/' model '.mat'];
if exist(MAT_file, 'file') && ~overwrite;
	return;
end

% get data SLR matrices
% SLR_data: {subj}[seg, time, stim, rep, elec]
n_subj = length(S.all_subjid);
SLR = cell(n_subj, 1);
for q = 1:n_subj
	subjid = S.all_subjid{q};
	experiment = S.experiment_names{S.experiment_subject_indices(q)};
	fprintf('SLR matrix for %s\n', subjid); drawnow;
	if ~isempty(S.good_elec{q}) 
		[SLR{q}, t_win, segdurs, scrambling_set, target] = get_model_SLR(model, subjid, experiment, S.good_elec{q}, S.stim_names, S.seg_win, S.alignment_point);
        n_elec(q) = size(SLR{q},5);
    end
end

% concatenate SLR across subjects
% [seg, time, stim, rep, elec]
SLR = cat(5, SLR{:});

save(mkpdir(MAT_file), 'SLR', '-v7.3');

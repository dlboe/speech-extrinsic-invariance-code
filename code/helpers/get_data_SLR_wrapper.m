function MAT_file = get_data_SLR_wrapper(logP_thresh, abs_thresh, label, alignment_point, denoise, overwrite, varargin)

clear I;
I.version = 'all';
I.remove_outliers = true; % whether to remove outliers
[I,~] = parse_optInputs_keyvalue(varargin, I);

if ~strcmp(denoise,'none')
	assert(strcmp(I.version, 'v2'));
end

[~, derived_directory, ~, stimuli_directory] = my_root_directory;

% read in subjects
[all_subjid, experiment_names, experiment_subject_indices] = read_subjid(I.version);
n_subj = length(all_subjid);

% read in stimuli
load([stimuli_directory '/stim_names.mat'], 'stim_names');
stim_names = setdiff(stim_names, {'random-durmatched-order1'});

% create parameter string filename
SLR_param_string = ['logP' num2str(logP_thresh) '-rel' num2str(abs_thresh) '-' label '-' alignment_point '-' denoise ifelse(I.remove_outliers,'-remove-outliers','')];
if ~strcmp(I.version, 'all')
	SLR_param_string = [SLR_param_string '-' I.version];
end
MAT_file = [derived_directory '/SLR_matrices/' SLR_param_string '.mat'];
if exist(MAT_file, 'file') && ~overwrite;
	return;
end

seg_win = read_seg_win(alignment_point);

% get data SLR matrices
% SLR_data: {subj}[seg, time, stim, rep, elec]
good_elec = cell(n_subj, 1);
te11_dist = cell(n_subj, 1);
fsav_verts = cell(n_subj, 1);
hemis = cell(n_subj, 1);
SLR = cell(n_subj, 1);
for q = 1:n_subj
	subjid = all_subjid{q};
	experiment = experiment_names{experiment_subject_indices(q)};

	fprintf('SLR matrix for %s\n', subjid); drawnow;
	[good_elec{q}, te11_dist{q}, fsav_verts{q}, hemis{q}] = select_good_elec(subjid, experiment, logP_thresh, abs_thresh, label);
	if ~isempty(good_elec{q})
	    [SLR{q}, t_win, segdurs, scrambling_set, target] = get_data_SLR(subjid, experiment, good_elec{q}, stim_names, seg_win, alignment_point, 'remove_outliers', I.remove_outliers);
    end
end

% concatenate SLR across subjects
% [seg, time, stim, rep, elec]
SLR = cat(5, SLR{:});

% concatenate distance
% [elec, 1]
for q = 1:n_subj
    if size(te11_dist{q},2) ~= 1
        te11_dist{q} = te11_dist{q}';
    end
end
te11_dist = cat(1, te11_dist{:});

% concatenate fsaverage vertices
% [elec, 1]
for q = 1:n_subj
    if size(fsav_verts{q},2) ~= 1
        fsav_verts{q} = fsav_verts{q}';
    end
end
fsav_verts = cat(1, fsav_verts{:});

% concatenate hemisphere labels
for q = 1:n_subj
    if size(hemis{q},2) ~= 1
        hemis{q} = hemis{q}';
    end
end
hemis = cat(1, hemis{:});

% electrode indices
for q = 1:n_subj
    if size(good_elec{q},2) ~= 1
        good_elec{q} = good_elec{q}';
    end
end
elec_index = cat(1, good_elec{:});

% create a subject index
subj_index = [];
for i = 1:n_subj;
	subj_index = cat(1, subj_index, i*ones(size(good_elec{i})));
end

% experiment index
exp_index = [];
for i = 1:n_subj
	exp_index = cat(1, exp_index, experiment_subject_indices(i)*ones(size(good_elec{i})));
end

% names for each electrode
elec_names = cell(1, length(elec_index));
for i = 1:length(elec_index)
	elec_names{i} = [all_subjid{subj_index(i)} '-e' num2str(elec_index(i))];
end

% apply denoising
switch denoise
	case 'cross-subj-proj'		
		SLR = cross_subj_projection_SLR(SLR, subj_index);
	case 'repav-dss-K10'		
		SLR = repdss_SLR_crossval_scramset(SLR, scrambling_set, stim_names, subj_index, t_win, 10, 'version', version);
	case 'repav-dss-K15'		
		SLR = repdss_SLR_crossval_scramset(SLR, scrambling_set, stim_names, subj_index, t_win, 15, 'version', version);
	case 'repav-dss-K20'		
		SLR = repdss_SLR_crossval_scramset(SLR, scrambling_set, stim_names, subj_index, t_win, 20, 'version', version);
	case 'repav-dss-K20-whiten-allrep'		
		SLR = repdss_SLR_crossval_scramset(SLR, scrambling_set, stim_names, subj_index, t_win, 20, 'version', version, 'whiten', 'allrep');
	case 'repav-dss-K30'		
		SLR = repdss_SLR_crossval_scramset(SLR, scrambling_set, stim_names, subj_index, t_win, 30, 'version', version);
	case 'repav-dss-K50'		
		SLR = repdss_SLR_crossval_scramset(SLR, scrambling_set, stim_names, subj_index, t_win, 50, 'version', version);
	case 'none'
		% do nothing
	otherwise
		error('Switch fell through');
end

save(mkpdir(MAT_file),'-v7.3');

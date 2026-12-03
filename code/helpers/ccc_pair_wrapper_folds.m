function [CCC,NC,folds,W,NC_err,NC_splits] = ccc_pair_wrapper_folds(SLR, pair_names, stim_names, varargin)
% ccc_pair_wrapper_folds - CC/IC computation used only by
% estimate_integration_windows.m (the TCI method), which needs a fold-based
% cross-validation split (with 'words'/'speakers' reordering) rather than
% ccc_pair_wrapper's scrambling-set/bootstrap design. The two are not
% interchangeable.
%
% -- Input --
%
% SLR: segment-aligned response matrix, [seg, time, stim, rep, elec]
%
% pair_names: name corresponding to name (see lookup names)
%
% stim_names: cell array of stimulus names (matching SLR matrix)
%
% -- Output --
%
% CCC: [time, electrode, pair, folds, reorderings]

clear I;
I.excludetargets = true;
I.experiment = 'v2';
I.varons = [];
I.vartype = {};
I.dur = [];
I.reorder = 'none';
I.n_orders = 1;
I.n_folds = 2;
I = parse_optInputs_keyvalue(varargin, I);

[~, derived_directory, ~, stimuli_directory] = my_root_directory;

n_pairs = length(pair_names);

pair_lookup_table = {...
	'normal', {'natural-normal', 'random-normal-order1'}; ...
	'fast', {'natural-fast', 'random-fast-order1'}; ... 
	'slow', {'natural-slow', 'random-slow-order1'}; ...
	'normal-variation', {'natural-normal-async-variation', 'random-normal-order1'}; ...
	'fast-variation', {'natural-fast-async-variation', 'random-fast-order1'}; ...
	'slow-variation', {'natural-slow-async-variation', 'random-slow-order1'}; ...
	'normal-variation-random-paired', {'random-normal-order2-async-variation', 'natural-normal'}; ...
	'normal-variation-ceiling', {'natural-normal-async-variation', 'natural-normal'}; ...
	'fast-variation-ceiling', {'natural-fast-async-variation', 'natural-fast'}; ...
	'slow-variation-ceiling', {'natural-slow-async-variation', 'natural-slow'}; ...
	};

[n_seg, n_tps, n_stim, n_rep, n_elec] = size(SLR);

% read in info on scrambling sets and targets
fname = [stimuli_directory '/' I.experiment '/metadata/word-info/natural-fast.mat'];
load(fname, 'W');
targets = W.target;	

switch I.reorder
	case 'none'
		folds = W.scrambling_subset;
		n_folds = 2;
		orders = (1:n_seg)';
		n_orders = 1;
	case 'words'
		load([derived_directory '/same-word-diff-speaker-pairings'], ...
			'orders', 'segment_folds', 'n_folds');
		assert(any(ismember(n_folds, I.n_folds)));
		folds = segment_folds(:, n_folds==I.n_folds);
		n_folds = I.n_folds;
		orders = orders(:, 1:I.n_orders);
		n_orders = I.n_orders;
	case 'speakers'
		load([derived_directory '/same-speaker-diff-word-pairings'], ...
			'orders', 'segment_folds', 'n_folds');
		assert(any(ismember(n_folds, I.n_folds)));
		folds = segment_folds(:, n_folds==I.n_folds);
		n_folds = I.n_folds;
		orders = orders(:, 1:I.n_orders);
		n_orders = I.n_orders;
	otherwise
		error('No matching reorder type');
end

CCC = nan(n_tps, n_elec, n_pairs, n_folds, n_orders);
NC = nan(n_tps, n_elec, n_pairs, n_folds, n_orders);
NC_err = nan(n_tps, n_elec, n_pairs, n_folds, n_orders);
NC_splits = nan(n_tps, n_elec, n_pairs, n_folds, n_orders, 2);
for i = 1:n_pairs

	% select out the stimulus pair
	xi = ismember(pair_lookup_table(:,1), pair_names{i});
	assert(sum(xi)==1);
	stim_pair = pair_lookup_table{xi,2};

	% select out SLR entries for those two stimuli
	stim_pair_indices = ismember(stim_names, stim_pair);
	assert(sum(stim_pair_indices)==2);
	SLR_pair = SLR(:,:,stim_pair_indices,:,:);

	% optionally exclude targets
	segs_to_include = true(n_seg, 1);
	if I.excludetargets
		segs_to_include = segs_to_include & ~targets;
	end

	% optionally only include segments within a particular time from variation onset
	if ~isempty(I.varons)
		for j = 1:2
			if ~isempty(strfind(stim_pair{j},'-variation'))
				assert(strcmp(I.reorder,'none')); % reordering will screw this up
				fname = [stimuli_directory '/' I.experiment '/metadata/variation-word-info/' stim_pair{j} '.mat'];
				load(fname, 'time_from_variation_onset');
				segs_within_varonset_period = time_from_variation_onset>=I.varons(1) & time_from_variation_onset<=I.varons(2);
				segs_to_include = segs_to_include & segs_within_varonset_period;
			end
		end
	end

	% optionally include segments with a particular type of variation
	if ~isempty(I.vartype)
		for j = 1:2
			if ~isempty(strfind(stim_pair{j},'-variation'))
				assert(strcmp(I.reorder,'none')); % reordering will screw this up
				fname = [stimuli_directory '/' I.experiment '/metadata/variation-word-info/' stim_pair{j} '.mat'];
				load(fname, 'variation_type');
				segs_with_vartype = ismember(variation_type, I.vartype);
				segs_to_include = segs_to_include & segs_with_vartype;
			end
		end
    end

    % optionally only include segments within a particular duration range
	if ~isempty(I.dur)
        assert(strcmp(I.reorder, 'none')); % reordering will screw this up
        for j = 1:2 % loop over stimuli
            % get durations
		    fname = [stimuli_directory '/' I.experiment '/metadata/word-info/' stim_pair{j} '.mat'];
		    X = load(fname, 'W');
            word_durs = X.W.dur;
            
            % select valid durations
            valid_durs = word_durs >= I.dur(1) & word_durs <= I.dur(2);
		    segs_to_include = segs_to_include & valid_durs;

            % check that the word durations of the two stimuli match
            if j == 1
                first_word_durs = word_durs;
            elseif j == 2
                assert(isequal(word_durs, first_word_durs));
            else
                error('loop exceeds range');
            end

        end
	end

	% reorder and correlate within folds
	for k = 1:n_orders
		SLR_reorder = SLR_pair;
		SLR_reorder(:,:,2,:,:) = SLR_pair(orders(:,k),:,2,:,:); % re-order segments for second stim/context
		for j = 1:n_folds
			[CCC(:,:,i,j,k), NC(:,:,i,j,k), NC_err(:,:,i,j,k), NC_splits(:,:,i,j,k,:)] = ccc_pair(SLR_reorder(segs_to_include & (folds==j),:,:,:,:));
		end
	end
end

function [CCC,NC,segs_to_include_all_pairs,varargout] = ccc_pair_wrapper(SLR, pair_names, stim_names, varargin)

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
% CCC: [time, electrode, pair, scrambling set]

clear I;
I.excludetargets = true;
I.experiment = 'v2';
I.segidx = false;
I.varons = [];
I.vartype = {};
I.segdur = [];
I.spkinv = false;
I.spkord = 1;
I.wordinv = false;
I.wordord = 1;
I.bootstrap = false;
I.nboot = 1000;
I.seg_bootidx = {};
I.permtest = false;
I.nperm = 1000;
I.average_pairs = true;
I.average_scramsets = true;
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
    'normal-natural-context', {'natural-normal', 'natural-normal-async-variation'}; ...
    'fast-natural-context', {'natural-fast', 'natural-fast-async-variation'}; ...
    'slow-natural-context', {'natural-slow', 'natural-slow-async-variation'}; ...
    'normal-both-variation', {'natural-normal-async-variation', 'random-normal-order2-async-variation'}; ...
	};

% read in info on scrambling sets and targets
fname = [stimuli_directory '/' I.experiment '/metadata/word-info/natural-fast.mat'];
load(fname, 'W');
targets = W.target;
if I.spkinv
	scrambling_set = ones(size(W.scrambling_subset));
else
	scrambling_set = W.scrambling_subset;
end	
n_scrambling_sets = max(scrambling_set);

[n_seg, n_tps, n_stim, n_rep, n_elec] = size(SLR);
CCC = nan(n_tps, n_elec, n_pairs, n_scrambling_sets);
if n_rep > 1
	NC = nan(n_tps, n_elec, n_pairs, n_scrambling_sets);
end

% pre-allocate for optional bootstrapping
if I.bootstrap
    CCC_boot = nan(n_tps, n_elec, n_pairs, n_scrambling_sets, I.nboot);
    NC_boot = nan(n_tps, n_elec, n_pairs, n_scrambling_sets, I.nboot);
    ResetRandStream2(1);
end

% pre-allocate for optional permutation test
if I.permtest
    CCC_perm = nan(n_tps, n_elec, n_pairs, n_scrambling_sets, I.nperm);
    NC_perm = nan(n_tps, n_elec, n_pairs, n_scrambling_sets, I.nperm);
    ResetRandStream2(1);
end

segs_to_include_all_pairs = false(n_seg, n_pairs);
for i = 1:n_pairs

	segs_to_include = true(n_seg, 1);

	% select out the stimulus pair
	xi = ismember(pair_lookup_table(:,1), pair_names{i});
	assert(sum(xi)==1);
	stim_pair = pair_lookup_table{xi,2};

	% select out those two stimuli
	stim_pair_indices = ismember(stim_names, stim_pair);
	assert(sum(stim_pair_indices)==2);
	SLR_pair = SLR(:,:,stim_pair_indices,:,:);

	% optionally rearrange segments to impose speaker invariance for the same word
	% (not used in this package: no caller sets I.spkinv or I.wordinv to true)
	if I.spkinv
		assert(~I.wordinv);
		word_orders = load([derived_directory '/same-word-diff-speaker-pairings'], 'orders');
		SLR_pair(:,:,2,:,:) = SLR_pair(word_orders.orders(:,I.spkord),:,2,:,:); % re-order segments for second stim/context
	end

	% or impose invariance to words for the same speaker
	if I.wordinv
		assert(~I.spkinv);
		word_orders = load([derived_directory '/same-speaker-diff-word-pairings'], 'orders');
		SLR_pair(:,:,2,:,:) = SLR_pair(word_orders.orders(:,I.wordord),:,2,:,:); % re-order segments for second stim/context
	end

	% optionally exclude targets
	if ~I.excludetargets
		segs_to_include = segs_to_include & ~targets;
	end

	% optionally only include segments within a particular time from variation onset
	if ~isempty(I.varons)
		for j = 1:2
			if ~isempty(strfind(stim_pair{j},'-variation'))
				assert(~I.spkinv); % this will screw things up because of the reordering
				fname = [stimuli_directory '/' I.experiment '/metadata/variation-word-info/' stim_pair{j} '.mat'];
				load(fname, 'time_from_variation_onset');
				segs_within_varonset_period = time_from_variation_onset>=I.varons(1) & time_from_variation_onset<=I.varons(2);
				segs_to_include = segs_to_include & segs_within_varonset_period;
			end
        end
        % for pairs without -variation, load time_from_variation_onset from
        % the corresponding -async-variation file (word timings are identical)
        if all(cellfun(@isempty, strfind(stim_pair, '-variation')))
            for j = 1:2
                if ~isempty(strfind(stim_pair{j}, 'natural'))
                    assert(~I.spkinv);
                    fname = [stimuli_directory '/' I.experiment '/metadata/variation-word-info/' stim_pair{j} '-async-variation.mat'];
                    load(fname, 'time_from_variation_onset');
                    segs_within_varonset_period = time_from_variation_onset>=I.varons(1) & time_from_variation_onset<=I.varons(2);
                    segs_to_include = segs_to_include & segs_within_varonset_period;
                end
            end
        end
    end
    
	% optionally only include segments within a particular duration bin
	if ~isempty(I.segdur)
		for j = 1:2
			assert(~I.spkinv); % this will screw things up because of the reordering
			fname = [stimuli_directory '/' I.experiment '/metadata/word-info/' stim_pair{j} '.mat'];
            load(fname, 'W');
			segs_within_segdur_bin = W.dur>=I.segdur(1) & W.dur<=I.segdur(2);
			segs_to_include = segs_to_include & segs_within_segdur_bin;
		end
	end

	% optionally include segments with a particular type of variation
	if ~isempty(I.vartype)
		for j = 1:2
            if ~isempty(strfind(stim_pair{j},'-variation'))
                assert(~I.spkinv); % this will screw things up because of the reordering
                fname = [stimuli_directory '/' I.experiment '/metadata/variation-word-info/' stim_pair{j} '.mat'];
                load(fname, 'variation_type');
                segs_with_vartype = ismember(variation_type, I.vartype);
                segs_to_include = segs_to_include & segs_with_vartype;
            end
        end

        % for stimulus pairs without any variation, use the same segments
        % as the corresponding pair with variation
        if all(cellfun(@isempty,strfind(stim_pair,'-variation')))
            for j = 1:2
                if ~isempty(strfind(stim_pair{j},'natural'))
                    assert(~I.spkinv); % this will screw things up because of the reordering
                    fname = [stimuli_directory '/' I.experiment '/metadata/variation-word-info/' stim_pair{j} '-async-variation.mat'];
                    load(fname, 'variation_type');
                    segs_with_vartype = ismember(variation_type, I.vartype);
                    segs_to_include = segs_to_include & segs_with_vartype;
                end
            end
        end
    end

    % optionally explicitly specify segments to use
    if any(I.segidx)
        if size(I.segidx,2) ~= 1
            I.segidx = I.segidx';
        end
        segs_to_include = segs_to_include & I.segidx;
    end

	for j = 1:n_scrambling_sets

        if ~isempty(I.seg_bootidx)
            boot_idx = I.seg_bootidx{i};        % per-pair indices
            segs_j = boot_idx(scrambling_set(boot_idx) == j);
        else
            segs_j = find(segs_to_include & (scrambling_set == j));
        end

		[CCC(:,:,i,j), NC(:,:,i,j)] = ccc_pair(SLR_pair(segs_j,:,:,:,:));

        % optional bootstrapping across words
       if I.bootstrap
            for k = 1:I.nboot

                if mod(k,100) == 0
                    fprintf('... bootstrap sample %d of %d, stim pair %d of %d\n', k, I.nboot, i, n_pairs);
                end

                segs_to_include_idx = find(segs_to_include);
                bootsmps = datasample(segs_to_include_idx,sum(segs_to_include));
                SLR_pair_boot = SLR_pair(bootsmps(ismember(bootsmps,find(scrambling_set==j))),:,:,:,:);
        		[CCC_boot(:,:,i,j,k), NC_boot(:,:,i,j,k)] = ccc_pair(SLR_pair_boot);
            end
        end

        % optional permutation test
        if I.permtest
            for k = 1:I.nperm
                segs_to_include_perm = find(segs_to_include & scrambling_set==j);
                SLR_pair_perm = NaN(length(segs_to_include_perm),n_tps,2,n_rep,n_elec);
                SLR_pair_perm(:,:,1,:,:) = SLR_pair(segs_to_include_perm,:,1,:,:);
                SLR_pair_perm(:,:,2,:,:) = SLR_pair(segs_to_include_perm(randperm(length(segs_to_include_perm))),:,2,:,:);
        		[CCC_perm(:,:,i,j,k), NC_perm(:,:,i,j,k)] = ccc_pair(SLR_pair_perm);
            end
        end

    end

    segs_to_include_all_pairs(:, i) = segs_to_include;
end

% whether or not to average across scrambling sets
if I.average_scramsets
	CCC = mean(CCC, 4);
	if n_rep > 1
		NC = mean(NC, 4);
    end
    if I.bootstrap
        CCC_boot = squeeze_dims(mean(CCC_boot, 4),4);
        if n_rep > 1
    		NC_boot = squeeze_dims(mean(NC_boot, 4),4);
        end
    end
    if I.permtest
        CCC_perm = squeeze_dims(mean(CCC_perm, 4),4);
        if n_rep > 1
    		NC_perm = squeeze_dims(mean(NC_perm, 4),4);
        end
    end
end

% whether or not to average across stimulus pairs
if I.average_pairs
	CCC = squeeze_dims(mean(CCC, 3),3);
	if n_rep > 1
		NC = squeeze_dims(mean(NC, 3), 3);
    end
    if I.bootstrap
        CCC_boot = squeeze_dims(mean(CCC_boot, 3),3);
        if n_rep > 1
    		NC_boot = squeeze_dims(mean(NC_boot, 3),3);
        end
    end
    if I.permtest
        CCC_perm = squeeze_dims(mean(CCC_perm, 3),3);
        if n_rep > 1
    		NC_perm = squeeze_dims(mean(NC_perm, 3),3);
        end
    end

    if nargout >= 4
        if I.bootstrap
            varargout{1} = CCC_boot;
        else
            varargout{1} = [];
        end
    end

    if nargout >= 5
        if I.bootstrap
            varargout{2} = NC_boot;
        else
            varargout{2} = [];
        end
    end

    if nargout >= 6
        varargout{3} = CCC_perm;
    end

    if nargout >= 7
        varargout{4} = NC_perm;
    end

end

function repdss_SLR = repdss_SLR_crossval_scramset(SLR, scrambling_set, stim_names, subj_index, t, nPC, varargin)

clear I;
I.whiten = 'eachrep';
I.version = 'all';
I.win = [0, 0.5];
I = parse_optInputs_keyvalue(varargin, I);

% SLR: [seg, time, stim, rep, elec]
[n_seg, n_tps, n_stim, n_rep, n_elec] = size(SLR);

% project onto components
repdss_SLR = nan(size(SLR));
for i = 1:2 % scrambling set

	train_scramset = i;
	test_scramset = mod(i,2)+1;

	% train data, concat response dims, leaving out reps
	% [response(seg,time,stim), rep, elec]
	if strcmp(I.version, 'all')
		shared_stims = {'natural-fast', 'natural-normal', 'natural-slow', 'random-fast-order1', 'random-normal-order1', 'random-slow-order1'};
	else
		shared_stims = stim_names;
	end
	X_train = SLR(scrambling_set==train_scramset, (t>I.win(1) & t<I.win(2)), ismember(stim_names, shared_stims), :, :);
	X_train = unravel(X_train,1:3);

	% get weights for reliable components
	[~,W,W_recon] = dss_repav_v2(X_train, 'subject_indices', subj_index, 'whiten', I.whiten);
	clear X_train;

	% get test data and concate all response dimensions
	% [response(seg,time,stim,rep), elec]
	X_test = SLR(scrambling_set==test_scramset, :, :, :, :);
	dims = size(X_test);
	X_test = unravel(X_test, 1:4); % [time, elec]

	% project onto components and reconstruct
	X_test = (X_test * W_recon(:,1:nPC)) * W(1:nPC,:);

	% reshape back
	X_test = reshape(X_test, dims);
	clear dims;

	% save
	repdss_SLR(scrambling_set==test_scramset,:,:,:,:) = X_test;
	clear X_test;

end
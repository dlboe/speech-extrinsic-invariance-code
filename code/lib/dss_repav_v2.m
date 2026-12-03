function [R,W,W_recon,avfn,D_white] = dss_repav_v2(D, varargin)

% D: [sample (e.g., time, stim), repetition, channel]

clear I;

% whether to limit the number of PCs in the initial whitening step
I.nPC = NaN; 

% whether to separately whiten channels from different subjects
% subject_indices is a vector of indices specifying the subject label for a given channel
I.subject_indices = NaN;

% the averaging function using to assess reliability across repetitions
% options: 'mean' (or 'nanmean'), 'median' (or 'nanmean'), 'exavN'
I.average_function = 'mean';

% whether to whiten each repetition ('eachrep')
% or all repetitions collectively ('allrep')
% can also specify ('none') which yields
% a result equivalent to PCA on averaged data
I.whiten = 'eachrep';

I = parse_optInputs_keyvalue(varargin, I);

% function handle for averaging function
avfn = my_str2func(I.average_function);

% data dimensions
% [time(all stimuli), repetition, channel]
[n_samples, n_reps, n_channels] = size(D);

% if not specified, all channels from the same subject
if isnan(I.subject_indices)
	I.subject_indices = ones(n_channels,1);
end
unique_subj_ids = unique(I.subject_indices);
n_subj = length(unique_subj_ids);

% loop through and whiten each subject
D_white = nan([n_samples, n_reps, n_channels]);
for j = 1:n_subj
	xi = unique_subj_ids(j)==I.subject_indices; % channels from this subject
	switch I.whiten
		case 'eachrep'
			for k = 1:n_reps
				D_white(:,k,xi) = whiten(squeeze_dims(D(:,k,xi), 2), 'nPC', I.nPC);
			end
		case 'allrep'
			D_white(:,:,xi) = reshape(whiten(unravel(D(:,:,xi),1:2), 'nPC', I.nPC), [n_samples, n_reps, sum(xi)]);
		case 'none'
			D_white(:,:,xi) = D(:,:,xi);
		otherwise
			error('No matching case for whitening parameter');
	end
end

% average across repetitions
D_whiteav = squeeze_dims(avfn(D_white,2),2);

% PCA on reliability enhanced data
% overall DSS components in U
[R,~,~] = svd(D_whiteav, 'econ');

% component weights to reconstruct data
X = squeeze_dims(avfn(D, 2), 2);
W = pinv(R) * X; 

% data weights to reconstruct R
W_recon = pinv(X) * R; % optimal data weights to reconstruct R

clear X;

% % enhance reliability
% % concatenate time/reps, whiten, separate reps out, average across reps
% % done separately for every subject if relevant
% % -> [time, channel]
% if isnan(I.subject_indices) % no subject divisions
% 	switch I.whiten
% 		case 'eachrep'
% 			D_white = nan(dims);
% 			for k = 1:n_reps
% 				D_white(:,k,:) = whiten(squeeze_dims(D(:,k,:), 2), 'nPC', I.nPC);
% 			end
% 		case 'allrep'
% 			D_white = reshape(whiten(unravel(D,1:2), 'nPC', I.nPC), dims);
% 		case 'none'
% 			D_white = D;
% 		otherwise
% 			error('No matching case for whitening parameter');
% 	end
% 	D_whiteav = squeeze_dims(avfn(D_white,2),2);
% else % subject divisions
% 	unique_ids = unique(I.subject_indices);
% 	D_white = nan(dims);
% 	for j = 1:length(unique_ids)
% 		xi = unique_ids(j)==I.subject_indices;
% 		switch I.whiten
% 			case 'eachrep'
% 				D_white(:,k,xi) = whiten(squeeze_dims(D(:,k,xi), 2), 'nPC', I.nPC);
% 			case 'allrep'
% 				D_white(:,:,xi) = reshape(whiten(unravel(D(:,:,xi),1:2), 'nPC', I.nPC), dims);
% 			case 'none'
% 				D_white(:,:,xi) = D(:,:,xi);
% 			otherwise
% 				error('No matching case for whitening parameter');
% 		end
% 	end
% 	D_whiteav = squeeze_dims(avfn(D_white,2),2);

% 	% [U,S,V] = svd(unravel(D(:,:,xi),1:2), 'econ');
% 	% if isnan(I.nPC)
% 	% 	X = U*V';
% 	% else
% 	% 	X = U(:,1:I.nPC)*V(:,1:I.nPC)';
% 	% end
% 	% % keyboard;
% 	% D_whiteav(:,xi) = squeeze_dims(avfn(reshape(X, [dims(1:2), sum(xi)]),2),2);
% 	end
% 	clear X;
% end

% switch I.average_function
% 	case 'mean'
% 		avfn = @(x,dim)mean(x,dim);
% 	case 'nanmean'
% 		avfn = @(x,dim)nanmean(x,dim);
% 	case 'median'
% 		avfn = @(x,dim)median(x,dim);
% 	case 'nanmedian'
% 		avfn = @(x,dim)nanmedian(x,dim);
% 	case 'exav1'
% 		avfn = @(x,dim)exav(x,1,dim);
% 	case 'exav2'
% 		avfn = @(x,dim)exav(x,2,dim);
% 	case 'exav3'
% 		avfn = @(x,dim)exav(x,3,dim);
% 	otherwise
% 		error('No matching averaging function');
% end

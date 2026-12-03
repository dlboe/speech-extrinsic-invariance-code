function [CCC, NC, NC_err, NC_splits] = ccc_pair(SLR)

% Computes cross-context correlation and noise ceiling from an SLR matrix
% for a single pair of sequences/contexts
% 
% Also calculates the noise ceiling if there are multiple reps
% 
% -- Input --
% SLR: [seg, time, context, rep, elec]
% 
% -- Output --
% ccc: [time, elec, scramset]
% nc: [time, elec, scramset]

[n_seg, n_tps, n_stim, n_reps, n_elec] = size(SLR);
assert(n_stim==2);

% select segments
CCC = zeros(n_tps, n_elec);
rep_pairs = combvec(1:n_reps,1:n_reps); % all combinations of reps
n_rep_pairs = size(rep_pairs,2);
for i = 1:n_rep_pairs
	X1 = SLR(:,:,1,rep_pairs(1,i),:); % [seg, time, context, rep, elec]
	X2 = SLR(:,:,2,rep_pairs(2,i),:);
	r = nanfastcorr(X1, X2); % [1, time, 1, 1, elec]
	if n_elec > 1
		r = squeeze_dims(r,[1,3,4]);
	else
		r = squeeze_dims(r,1);
	end
	CCC = CCC + (1/n_rep_pairs) * r;
end

% calculate noise-ceiling
if n_reps > 1
	NC_splits = zeros(n_tps, n_elec, 2);
	rep_pairs = nchoosek(1:n_reps,2)'; % all combs without permutation, i.e. [1 2], [2 1] not both allowed
	n_rep_pairs = size(rep_pairs,2);
	for i = 1:n_rep_pairs
		for j = 1:2 % contexts
			X1 = SLR(:,:,j,rep_pairs(1,i),:); % [seg, time, context, rep, elec]
			X2 = SLR(:,:,j,rep_pairs(2,i),:); 
			r = nanfastcorr(X1, X2);
			if n_elec > 1
				r = squeeze_dims(r,[1,3,4]);
			else
				r = squeeze_dims(r,1);
			end
			NC_splits(:,:,j) = NC_splits(:,:,j) + (1/(n_rep_pairs)) * r;
		end
	end
	NC = NC_splits(:,:,1)/2 + NC_splits(:,:,2)/2;
	NC_err = (NC_splits(:,:,1)/2 - NC_splits(:,:,2)/2).^2;
else
	NC = [];
	NC_err = [];
end

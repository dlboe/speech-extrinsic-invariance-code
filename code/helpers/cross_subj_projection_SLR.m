function SLR = cross_subj_projection_SLR(SLR, subj_index)

% SLR: [seg, time, stim, rep, elec]
[n_seg, n_tps, n_stim, n_rep, n_elec] = size(SLR);

% re-arrange dimensions
% -> [seg, time, stim, elec, rep]
SLR = permute(SLR, [1, 2, 3, 5, 4]);

% concatenate segment, time, stim dimensions
SLR = reshape(SLR, [n_seg*n_tps*n_stim, n_elec, n_rep]);

% project onto other subjects
unique_subj_index = unique(subj_index);
for i = 1:length(unique_subj_index)
	fprintf('Projecting subject %d onto others\n', i);
	drawnow;
	xi_test = subj_index == unique_subj_index(i);
	xi_train = ~xi_test;
	for j = 1:n_rep
		SLR(:,xi_test,j) = SLR(:,xi_train,j) * (pinv(SLR(:,xi_train,j)) * SLR(:,xi_test,j));
	end
end

% reshape/re-arrange back
SLR = reshape(SLR, [n_seg, n_tps, n_stim, n_elec, n_rep]);
SLR = ipermute(SLR, [1, 2, 3, 5, 4]);


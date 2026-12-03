function [all_subjid, experiment_names, experiment_subject_indices]  = read_subjid(version)

% v2 includes UR28, which is simply missing two stimuli that no subject
% was ever analyzed on (see get_data_SLR.m).
v1_subjid = {'UR6', 'UR7'};
v2_subjid = {'HBRL714', 'HBRL717', 'HBRL721', 'HBRL728', 'HBRL741', 'UR9', 'UR10', ...
    'UR11', 'UR12', 'UR13', 'UR14', 'UR15', 'UR16', 'UR17', 'UR18', 'HBRL789', ...
    'HBRL820', 'HBRL841', 'HBRL846', 'UR19', 'UR20', 'UR21', 'UR22', 'UR23', 'UR24', ...
    'HBRL855', 'HBRL857', 'HBRL868', 'HBRL910', 'UR25', 'UR26', 'UR28'};
experiment_names = {'v1', 'v2'};
if strcmp(version, 'v2')
	all_subjid = v2_subjid;
	experiment_subject_indices = 2*ones(1, length(v2_subjid));
elseif strcmp(version, 'v1')
	all_subjid = v1_subjid;
	experiment_subject_indices = 2*ones(1, length(v1_subjid));
elseif strcmp(version, 'v1v2') || strcmp(version, 'all')
	all_subjid = [v1_subjid, v2_subjid];
	experiment_subject_indices = [ones(1, length(v1_subjid)), 2*ones(1, length(v2_subjid))];
else
	error('Conditional fell through');
end
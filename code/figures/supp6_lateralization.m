function supp6_lateralization(P)
% supp6_lateralization - Supp. Fig. 6 (left vs right hemisphere): CC and IC
% timecourses of all, speech-selective and non-selective electrodes in each
% hemisphere; PNG + PDF + Source Data.
setup_paths();
fd = [pkg_dirs().figures '/supp6']; sd_reset('Supp Fig 6');
S = P.S; ss = P.speech_sel_elec(:); ns = P.non_sel_elec(:);
rh = find(strcmp(S.hemis, 'rh')); lh = find(strcmp(S.hemis, 'lh'));
G = {'rh', rh, 'all electrodes, right hemisphere'; 'lh', lh, 'all electrodes, left hemisphere'; ...
     'rh_speech-selective', intersect(rh, ss), 'speech-selective, right hemisphere'; ...
     'lh_speech-selective', intersect(lh, ss), 'speech-selective, left hemisphere'; ...
     'rh_non-selective', intersect(rh, ns), 'non-selective, right hemisphere'; ...
     'lh_non-selective', intersect(lh, ns), 'non-selective, left hemisphere'};
for g = 1:size(G,1)
    supp_timecourse_grid(P, P.CC, P.IC, G{g,2}, '', [fd '/timecourses_' G{g,1}], 'Supp Fig 6', 'Supp Fig 6', ['CC and IC, ' G{g,3}]);
end
fprintf('supp6_lateralization: done.\n');
end

function supp3_word_duration(P)
% supp3_word_duration - Supp. Fig. 3 (short vs long segments): CC and IC
% timecourses of speech-selective and non-selective electrodes for segments
% 50-250 ms and 250-1000 ms long; PNG + PDF + Source Data.
setup_paths();
fd = [pkg_dirs().figures '/supp3']; sd_reset('Supp Fig 3');
S = P.S; dur_bins = [.050 .250; .250 1];
grp = {P.speech_sel_elec(:), 'speech-selective'; P.non_sel_elec(:), 'non-selective'};
for i = 1:2
    CCd = ccc_pair_wrapper(S.SLR, {'normal','fast','slow'}, S.stim_names, 'segdur', dur_bins(i,:), 'vartype', {'background','reverb','filter'});
    ICd = ccc_pair_wrapper(S.SLR, {'normal-variation','fast-variation','slow-variation'}, S.stim_names, 'segdur', dur_bins(i,:), 'vartype', {'background','reverb','filter'});
    lab = sprintf('%d-%d', 1000*dur_bins(i,1), 1000*dur_bins(i,2));
    for g = 1:2
        supp_timecourse_grid(P, CCd, ICd, grp{g,1}, '', [fd '/timecourses/word-dur_' grp{g,2} '_' lab], 'Supp Fig 3', 'Supp Fig 3', ...
            sprintf('CC and IC, %s electrodes, segments %s ms long', grp{g,2}, lab));
    end
end
fprintf('supp3_word_duration: done.\n');
end

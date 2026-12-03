function supp5_lexical_features(P)
% supp5_lexical_features - Supp. Fig. 5: CC and IC timecourses of
% speech-selective electrodes for words split by word frequency,
% phonological density and semantic density. Each timecourse is drawn with
% a central 68% bootstrap band.
setup_paths();
fd = [pkg_dirs().figures '/supp5']; sd_reset('Supp Fig 5');
S = P.S; ss = P.speech_sel_elec(:);
features = {'wordfreq', 'phonological-density', 'semantic-density'};
glab = struct('wordfreq', {{'rare (< 10^3.44)', 'common (>= 10^3.44)'}}, ...
    'phonological_density', {{'sparse (< median)', 'dense (>= median)'}}, 'semantic_density', {{'sparse (< median)', 'dense (>= median)'}});
for f = 1:3
    fv = get_word_features(features{f}, 'overwrite', false);
    if f == 1, idx = {fv < 10^3.44, fv >= 10^3.44};
    else, m = median(fv, 'omitnan'); idx = {fv < m, fv >= m}; end
    gl = glab.(strrep(features{f}, '-', '_'));
    for i = 1:2
        CCf = ccc_pair_wrapper(S.SLR, {'normal','fast','slow'}, S.stim_names, 'segidx', idx{i}, 'vartype', {'background','reverb','filter'});
        ICf = ccc_pair_wrapper(S.SLR, {'normal-variation','fast-variation','slow-variation'}, S.stim_names, 'segidx', idx{i}, 'vartype', {'background','reverb','filter'});
        supp_timecourse_grid(P, CCf, ICf, ss, '', [fd '/timecourses_' features{f} '_group' num2str(i) '_speech-selective'], ...
            'Supp Fig 5', 'Supp Fig 5', sprintf('CC and IC, speech-selective electrodes, %s: %s words (n = %d words)', ...
            features{f}, gl{i}, sum(idx{i})));
    end
end
fprintf('supp5_lexical_features: done.\n');
end

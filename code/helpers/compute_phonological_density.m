function density = compute_phonological_density(target_word, cmu_dict)
 
    target_word = upper(target_word);
    
    if ~isKey(cmu_dict, target_word)
        error('Word not found in CMU dictionary.');
    end
    
    target_phonemes = cmu_dict(target_word);
    density = 0;

    all_words = keys(cmu_dict);
    for i = 1:length(all_words)
        other_word = all_words{i};
        if strcmp(other_word, target_word)
            continue;
        end
        d = phoneme_edit_distance(target_phonemes, cmu_dict(other_word));
        if d == 1
            density = density + 1;
        end
    end
end
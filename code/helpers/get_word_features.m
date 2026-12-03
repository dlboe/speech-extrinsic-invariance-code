function feature_val = get_word_features(feature_name, varargin)

clear I;
I.overwrite = false;
I = parse_optInputs_keyvalue(varargin, I);

%% Directories
[~, ~, ~, stimuli_directory] = my_root_directory;
word_features_dir = [stimuli_directory '/word-features'];

%% Word info -- v2's word list; every experiment version shares the same
% segment structure, so this is the one canonical source of word content

load([stimuli_directory '/v2/metadata/word-info/natural-normal.mat'])


%% Word feature -- these are properties of the words themselves, not tied
% to any one experiment version

MAT_file = [word_features_dir '/' feature_name '/feature-data.mat'];

if ~exist(MAT_file) || I.overwrite

    switch feature_name

        case 'wordfreq'

            load([word_features_dir '/SUBTLEXwfd.mat'])
            
            feature_val = NaN(length(W.word),1);
            for i = 1:length(W.word)

                xi = find(~cellfun(@isempty,regexpi(wfData{:,1},['^' W.word{i} '$'])));
                if ~isempty(xi)
                    feature_val(i) = wfData{xi,6};
                else
                    continue
                end
            end

        case 'semantic-density' 

            load([word_features_dir '/glove/discrete/natural-normal.mat']);
            embeddings = data.feature;
            words = data.identity';

            % normalize
            norms = sqrt(sum(embeddings.^2, 2));
            normalized_embeddings = embeddings ./ norms;

            % compute cosine similarity matrix
            similarity_matrix = normalized_embeddings * normalized_embeddings';

            % count neighbors above a specified threshold, omitting other instances of
            % the same word
            N = numel(words);
            same_word_matrix = false(N, N);
            for i = 1:N
                % Compare word i with all other words
                same_word_matrix(i, :) = strcmp(words{i}, words);
            end
            thresh = 0.5;
            above_threshold = similarity_matrix > thresh;
            neighbor_counts = sum(above_threshold, 2) - sum(same_word_matrix, 2);

            % reorder values into same order as W structure
            [~, xii] = sort(word_onset_in_seq);
            [~, xi] = sort(xii);
            feature_val = neighbor_counts(xi)';

        case 'phonological-density'

            % Load the dictionary
            cmu_dict = load_cmu_dict('cmudict.txt');

            % Compute phonological neighborhood density using Levenshtein distance
            for i = 1:length(W.word)
                phon_density(i) = compute_phonological_density(W.word{i}, cmu_dict);
            end

            feature_val = phon_density;

        case 'glove'

            

        case {'ADD'}

            load([word_features_dir '/' feature_name '/discrete/natural-normal.mat']);

            % reorder values into same order as W structure
            [~, xii] = sort(word_onset_in_seq);
            [~, xi] = sort(xii);
            feature_val = data.feature(xi)';


        otherwise

            error('Feature not defined.')
    end

    %% Save
    save(mkpdir(MAT_file), 'feature_val')

else
    load(MAT_file, 'feature_val')

end











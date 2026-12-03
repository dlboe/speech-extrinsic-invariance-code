function cmu_dict = load_cmu_dict(filename)

% Load CMU dictionary into a containers.Map
    fid = fopen(filename, 'r');
    cmu_dict = containers.Map();
    
    while ~feof(fid)
        line = fgetl(fid);
        if isempty(line) || line(1) == ';'  % Skip comments
            continue;
        end
        
        parts = strsplit(strtrim(line));
        word = upper(parts{1});
        phonemes = regexprep(parts(2:end), '\d', '');  % Remove stress digits
        cmu_dict(word) = phonemes;
    end
    
    fclose(fid);
end
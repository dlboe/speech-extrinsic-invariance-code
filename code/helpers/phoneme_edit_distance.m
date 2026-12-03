function d = phoneme_edit_distance(a, b)

% a and b are cell arrays of phoneme strings
    m = length(a);
    n = length(b);
    D = zeros(m+1, n+1);
    
    for i = 1:m+1
        D(i,1) = i - 1;
    end
    for j = 1:n+1
        D(1,j) = j - 1;
    end

    for i = 2:m+1
        for j = 2:n+1
            cost = ~strcmp(a{i-1}, b{j-1});
            D(i,j) = min([ ...
                D(i-1,j) + 1, ...     % deletion
                D(i,j-1) + 1, ...     % insertion
                D(i-1,j-1) + cost ... % substitution
            ]);
        end
    end
    
    d = D(m+1, n+1);
end
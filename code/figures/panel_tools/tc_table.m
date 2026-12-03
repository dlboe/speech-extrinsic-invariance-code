function T = tc_table(t, names, X, E)
% tc_table - timecourse Source Data block: time (s), then for each series
% the plotted value and the plotted lower/upper bounds (if given).
T = table(t(:), 'VariableNames', {'time_s'});
for i = 1:numel(names)
    T.(names{i}) = X(:,i);
    if nargin > 3 && ~isempty(E)
        T.([names{i} '_lower']) = reshape(E(1,:,i), [], 1);
        T.([names{i} '_upper']) = reshape(E(2,:,i), [], 1);
    end
end
end

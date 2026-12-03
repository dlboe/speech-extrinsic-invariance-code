function s = sig_label(p, is_bound)
% sig_label - asterisk code for a p-value: * <.05, ** <.01, *** <.001
if nargin < 2, is_bound = false; end
if p < 0.001 || (is_bound && p <= 0.001), s = '***';
elseif p < 0.01, s = '**';
elseif p < 0.05, s = '*';
else, s = 'n.s.';
end
end

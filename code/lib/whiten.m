function X = whiten(D, varargin)

I.nPC = NaN; 
I = parse_optInputs_keyvalue(varargin, I);

[U,S,V] = svd(D, 'econ');
if isnan(I.nPC)
	X = U*V';
else
	X = U(:,1:I.nPC)*V(:,1:I.nPC)';
end
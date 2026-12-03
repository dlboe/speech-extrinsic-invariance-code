function M = exav(Y, N, dim)

% exclude N most smallest and larges samples and then average

% move desired dimention to the first dimension if not already
if dim ~= 1
    permute_order = [dim, setdiff(1:ndims(Y), dim)];
    Y = permute(Y, permute_order);
end

% unwrap to row by column matrix
dims = size(Y);
Y = reshape(Y, dims(1), prod(dims(2:end)));

% sort
Y = sort(Y);

% exclude N values at beginning and end
Y = Y(1+N:end-N,:);

% average
M = mean(Y,1);
clear Y;

% reshape back to original dimension
M = reshape(M, [1, dims(2:end)]);

% move dimension back to its original position
if dim ~= 1    
    M = ipermute(M, permute_order);
end
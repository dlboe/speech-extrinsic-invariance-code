function sz = dot_sizes(P)
% dot_sizes - scatter marker areas from IC/CC reliability (1/bootstrap
% variance), clipped at 5th/95th percentiles
iv = P.inv_var(:);
n = min(max((iv - prctile(iv,5)) / (prctile(iv,95) - prctile(iv,5)), 0), 1);
r = 1.5 + n * (3 - 1.5);
sz = pi * (r * 5).^2;
end

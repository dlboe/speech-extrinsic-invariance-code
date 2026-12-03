function fn = my_str2func(str)

if length(str)>=4 && strcmp(str(1:4), 'exav')
	N = str2double(str(5:end));
	fn = @(x, dim)exav(x, N, dim);
else
	fn = str2func(str);
end
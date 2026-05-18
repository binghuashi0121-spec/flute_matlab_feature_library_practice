function y = dct_local(x)
x = x(:);
n = numel(x);
k = 0:n-1;
m = 0:n-1;
basis = cos(pi / n * (m' + 0.5) * k);
y = (basis' * x)';
y = y(:);
end

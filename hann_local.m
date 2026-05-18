function w = hann_local(n)
if n <= 1
    w = ones(max(n, 1), 1);
    return;
end
w = 0.5 - 0.5 * cos(2 * pi * (0:n-1)' / (n - 1));
end

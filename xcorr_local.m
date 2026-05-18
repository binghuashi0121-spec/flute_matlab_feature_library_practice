function r = xcorr_local(x, maxLag)
x = x(:);
r = zeros(maxLag, 1);
energy = sum(x.^2);
if energy < eps
    return;
end
for lag = 1:maxLag
    a = x(1:end-lag);
    b = x(1+lag:end);
    denom = sqrt(sum(a.^2) * sum(b.^2));
    if denom > eps
        r(lag) = sum(a .* b) / denom;
    end
end
end

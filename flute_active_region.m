function y = flute_active_region(x, fs)
x = x(:);
if numel(x) < fs * 0.20
    y = x;
    return;
end
win = max(64, round(0.030 * fs));
env = movmean(x.^2, win);
threshold = max(max(env) * 0.15, median(env) * 2);
idx = find(env >= threshold);
if isempty(idx)
    y = x;
    return;
end
y = x(idx(1):idx(end));
end

function y = flute_trim_silence(x, fs)
x = x(:);
if isempty(x)
    y = x;
    return;
end
win = max(16, round(0.015 * fs));
env = sqrt(movmean(x.^2, win));
threshold = max(max(env) * 0.08, median(env) * 3);
idx = find(env > threshold);
if isempty(idx)
    y = x;
    return;
end
pad = round(0.040 * fs);
first = max(1, idx(1) - pad);
last = min(numel(x), idx(end) + pad);
y = x(first:last);
end

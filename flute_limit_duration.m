function y = flute_limit_duration(x, fs, minSeconds, maxSeconds)
x = x(:);
minSamples = round(minSeconds * fs);
maxSamples = round(maxSeconds * fs);

if numel(x) > maxSamples
    win = max(64, round(0.050 * fs));
    env = movmean(x.^2, win);
    segmentScore = movsum(env, maxSamples);
    [~, center] = max(segmentScore);
    startIdx = max(1, min(numel(x) - maxSamples + 1, center - floor(maxSamples / 2)));
    y = x(startIdx:startIdx + maxSamples - 1);
elseif numel(x) < minSamples
    repeats = ceil(minSamples / max(numel(x), 1));
    y = repmat(x, repeats, 1);
    y = y(1:minSamples);
else
    y = x;
end
end

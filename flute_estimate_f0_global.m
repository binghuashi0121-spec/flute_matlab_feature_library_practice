function f0 = flute_estimate_f0_global(x, fs, rangeHz)
x = flute_active_region(x(:), fs);
x = x - mean(x, "omitnan");
if nargin < 3 || isempty(rangeHz)
    rangeHz = [180 1600];
end

if numel(x) > round(0.80 * fs)
    mid = round(numel(x) / 2);
    half = round(0.40 * fs);
    x = x(max(1, mid-half):min(numel(x), mid+half));
end

nfft = 2^nextpow2(max(8192, numel(x) * 4));
mag = abs(fft(x .* hann_local(numel(x)), nfft));
mag = mag(1:floor(nfft/2)+1);
freq = linspace(0, fs/2, numel(mag))';
mag = mag / max(max(mag), eps);

candidates = linspace(rangeHz(1), min(rangeHz(2), fs/2 - 1), 1600);
scores = zeros(size(candidates));
for c = 1:numel(candidates)
    f = candidates(c);
    maxH = min(10, floor((fs/2) / f));
    for h = 1:maxH
        center = h * f;
        width = max(5, center * 0.010);
        idx = abs(freq - center) <= width;
        if any(idx)
            scores(c) = scores(c) + max(mag(idx)) / sqrt(h);
        end
    end
    % Prefer fundamentals that explain strong upper harmonics over isolated
    % peaks, but avoid forcing subharmonics too aggressively.
    fundamentalIdx = abs(freq - f) <= max(5, f * 0.012);
    if any(fundamentalIdx)
        scores(c) = scores(c) + 0.45 * max(mag(fundamentalIdx));
    end
end

[~, bestIdx] = max(scores);
f0 = candidates(bestIdx);
end

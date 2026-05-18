function f0 = flute_estimate_f0(x, fs, expectedHz)
x = x(:);
x = x - mean(x, "omitnan");
if numel(x) > round(0.70 * fs)
    mid = round(numel(x) / 2);
    half = round(0.35 * fs);
    x = x(max(1, mid-half):min(numel(x), mid+half));
end

% The note label already gives the intended musical pitch. Search near that
% target and score candidates by harmonic energy to avoid octave mistakes.
searchCents = 420;
minHz = max(70, expectedHz * 2^(-searchCents / 1200));
maxHz = min(fs / 2 - 1, expectedHz * 2^(searchCents / 1200));
candidateCount = 500;
candidates = linspace(minHz, maxHz, candidateCount);

nfft = 2^nextpow2(max(4096, numel(x) * 4));
windowed = x(:) .* hann_local(numel(x));
mag = abs(fft(windowed, nfft));
mag = mag(1:floor(nfft/2)+1);
freq = linspace(0, fs/2, numel(mag))';
mag = mag / max(max(mag), eps);

scores = zeros(size(candidates));
for c = 1:numel(candidates)
    f = candidates(c);
    harmonicScore = 0;
    harmonicWeight = 0;
    maxH = min(10, floor((fs/2) / f));
    for h = 1:maxH
        center = h * f;
        width = max(5, center * 0.012);
        idx = abs(freq - center) <= width;
        if any(idx)
            w = 1 / sqrt(h);
            harmonicScore = harmonicScore + w * max(mag(idx));
            harmonicWeight = harmonicWeight + w;
        end
    end
    targetPenalty = abs(1200 * log2(f / expectedHz)) / searchCents;
    scores(c) = harmonicScore / max(harmonicWeight, eps) - 0.08 * targetPenalty;
end

[~, bestIdx] = max(scores);
f0 = candidates(bestIdx);

% Refine with a smaller local grid around the best candidate.
localMin = max(minHz, f0 * 2^(-35 / 1200));
localMax = min(maxHz, f0 * 2^(35 / 1200));
localCandidates = linspace(localMin, localMax, 200);
localScores = zeros(size(localCandidates));
for c = 1:numel(localCandidates)
    f = localCandidates(c);
    maxH = min(10, floor((fs/2) / f));
    for h = 1:maxH
        center = h * f;
        width = max(4, center * 0.010);
        idx = abs(freq - center) <= width;
        if any(idx)
            localScores(c) = localScores(c) + max(mag(idx)) / sqrt(h);
        end
    end
end
[~, bestLocalIdx] = max(localScores);
f0 = localCandidates(bestLocalIdx);
end

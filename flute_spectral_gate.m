function y = flute_spectral_gate(x, fs, cfg)
x = x(:);
n = numel(x);
frame = max(128, round(cfg.frameSeconds * fs));
hop = max(32, round(cfg.hopSeconds * fs));
window = hann_local(frame);

if n < frame
    y = x;
    return;
end

frameStarts = 1:hop:(n - frame + 1);
spectra = zeros(frame, numel(frameStarts));
for i = 1:numel(frameStarts)
    seg = x(frameStarts(i):frameStarts(i)+frame-1) .* window;
    spectra(:, i) = abs(fft(seg));
end
frameEnergy = sum(spectra.^2, 1);
[~, order] = sort(frameEnergy, "ascend");
noiseCount = max(1, round(numel(order) * 0.15));
noiseProfile = median(spectra(:, order(1:noiseCount)), 2);

y = zeros(n, 1);
weight = zeros(n, 1);
for i = 1:numel(frameStarts)
    idx = frameStarts(i):frameStarts(i)+frame-1;
    X = fft(x(idx) .* window);
    mag = abs(X);
    phase = exp(1i * angle(X));
    cleanMag = max(mag - 0.35 * noiseProfile, 0.65 * mag);
    frameOut = real(ifft(cleanMag .* phase)) .* window;
    y(idx) = y(idx) + frameOut;
    weight(idx) = weight(idx) + window.^2;
end

valid = weight > eps;
y(valid) = y(valid) ./ weight(valid);
y(~valid) = x(~valid);
y = y(:);
end

function coeffs = flute_mfcc(x, fs, coeffCount, melBandCount)
x = x(:);
frame = min(numel(x), max(256, round(0.050 * fs)));
if frame < 32
    coeffs = zeros(1, coeffCount);
    return;
end
hop = max(16, floor(frame / 2));
starts = 1:hop:(numel(x) - frame + 1);
if isempty(starts)
    starts = 1;
    x = [x; zeros(frame - numel(x), 1)];
end

nfft = 2^nextpow2(frame);
filters = mel_filterbank(melBandCount, nfft, fs, 80, min(6000, fs/2 - 1));
allCoeff = zeros(numel(starts), coeffCount);
window = hann_local(frame);
for i = 1:numel(starts)
    idx = starts(i):starts(i)+frame-1;
    seg = x(idx) .* window;
    powerSpec = abs(fft(seg, nfft)).^2;
    powerSpec = powerSpec(1:nfft/2+1);
    melEnergy = filters * powerSpec;
    logMel = log(max(melEnergy, eps));
    cep = dct_local(logMel);
    allCoeff(i, :) = cep(1:coeffCount);
end
coeffs = mean(allCoeff, 1);
end

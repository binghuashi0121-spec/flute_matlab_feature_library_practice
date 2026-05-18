function ratio = flute_harmonic_ratio(x, fs, f0)
if isnan(f0) || f0 <= 0
    ratio = NaN;
    return;
end
x = x(:) .* hann_local(numel(x));
nfft = 2^nextpow2(max(1024, numel(x)));
mag = abs(fft(x, nfft)).^2;
mag = mag(1:nfft/2+1);
freq = linspace(0, fs/2, numel(mag))';
total = sum(mag);
harmonicEnergy = 0;
bandHz = max(8, f0 * 0.035);
for h = 1:floor((fs/2) / f0)
    center = h * f0;
    idx = abs(freq - center) <= bandHz;
    harmonicEnergy = harmonicEnergy + sum(mag(idx));
end
ratio = harmonicEnergy / max(total, eps);
end

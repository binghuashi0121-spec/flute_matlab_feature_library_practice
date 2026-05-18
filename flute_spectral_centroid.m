function centroid = flute_spectral_centroid(x, fs)
x = x(:) .* hann_local(numel(x));
nfft = 2^nextpow2(max(256, numel(x)));
mag = abs(fft(x, nfft));
mag = mag(1:floor(nfft/2)+1);
freq = linspace(0, fs/2, numel(mag))';
centroid = sum(freq .* mag) / max(sum(mag), eps);
end

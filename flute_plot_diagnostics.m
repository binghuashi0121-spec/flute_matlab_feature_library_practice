function flute_plot_diagnostics(x, fs, noteLabel, targetHz, features, outputPng)
fig = figure("Visible", "off", "Position", [100 100 1000 700]);
t = (0:numel(x)-1) / fs;

subplot(3,1,1);
plot(t, x);
grid on;
xlabel("Time (s)");
ylabel("Amplitude");
title(sprintf("%s waveform", noteLabel), "Interpreter", "none");

subplot(3,1,2);
nfft = 2^nextpow2(max(1024, numel(x)));
mag = abs(fft(x .* hann_local(numel(x)), nfft));
freq = linspace(0, fs/2, floor(nfft/2)+1);
plot(freq, 20*log10(mag(1:numel(freq)) + eps));
xlim([0 min(5000, fs/2)]);
grid on;
xlabel("Frequency (Hz)");
ylabel("Magnitude (dB)");
title(sprintf("target %.2f Hz, estimated %.2f Hz, error %.1f cents", targetHz, features.f0Hz, features.pitchErrorCents));

subplot(3,1,3);
win = max(64, round(0.020 * fs));
env = sqrt(movmean(x.^2, win));
plot(t, env);
grid on;
xlabel("Time (s)");
ylabel("RMS envelope");
title(sprintf("SNR %.1f dB, centroid %.1f Hz", features.snrDb, features.spectralCentroidHz));

exportgraphics(fig, outputPng, "Resolution", 150);
close(fig);
end

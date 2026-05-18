function y = flute_preprocess(x, fs, targetHz, cfg)
x = x(:);
x = x - mean(x, "omitnan");
x = flute_trim_silence(x, fs);
xRaw = x;
xFiltered = flute_bandpass(xRaw, fs, cfg.lowCutHz, max(cfg.highCutHz, min(fs/2 - 100, targetHz * 8)));
x = 0.85 * xRaw + 0.15 * xFiltered;
yGate = flute_spectral_gate(x, fs, cfg);
y = 0.95 * x + 0.05 * yGate;
y = flute_trim_silence(y, fs);
y = flute_limit_duration(y, fs, cfg.minDurationSeconds, cfg.maxDurationSeconds);
y = flute_normalize(y, cfg.peakLevel);
y = flute_fade(y, fs, cfg.fadeSeconds);
end

function cfg = flute_default_config(fs)
cfg.targetFs = fs;
cfg.minDurationSeconds = 0.80;
cfg.maxDurationSeconds = 2.50;
cfg.fadeSeconds = 0.025;
cfg.peakLevel = 0.92;
cfg.lowCutHz = 120;
cfg.highCutHz = min(5000, fs / 2 - 100);
cfg.frameSeconds = 0.040;
cfg.hopSeconds = 0.010;
cfg.mfccCount = 13;
cfg.melBandCount = 26;
cfg.pitchToleranceCents = 30;
end

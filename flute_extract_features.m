function features = flute_extract_features(x, fs, targetHz, cfg)
x = x(:);
active = flute_active_region(x, fs);
f0 = flute_estimate_f0(active, fs, targetHz);
centroid = flute_spectral_centroid(active, fs);
mfccVector = flute_mfcc(active, fs, cfg.mfccCount, cfg.melBandCount);
harmonicRatio = flute_harmonic_ratio(active, fs, f0);
rmsValue = sqrt(mean(active.^2));
snrDb = flute_estimate_snr(x, fs);

features = struct();
features.f0Hz = f0;
features.targetHz = targetHz;
features.pitchErrorCents = 1200 * log2(max(f0, eps) / targetHz);
features.spectralCentroidHz = centroid;
features.mfccMean = mfccVector(:)';
features.harmonicRatio = harmonicRatio;
features.rms = rmsValue;
features.snrDb = snrDb;
features.durationSeconds = numel(x) / fs;
features.featureVector = [features.pitchErrorCents / 100, centroid / 1000, harmonicRatio, rmsValue, snrDb / 20, mfccVector(:)' / 50];
end

function result = recognize_flute_note(audioFile, libraryMat)
%RECOGNIZE_FLUTE_NOTE Recognize a bamboo flute note using the generated template library.
if nargin < 2 || strlength(string(libraryMat)) == 0
    libraryMat = fullfile("output", "flute_feature_library.mat");
end

data = load(libraryMat, "templates", "metadata");
templates = data.templates;
cfg = flute_default_config(data.metadata.targetFs);
[x, fs] = flute_read_audio(audioFile, data.metadata.targetFs);
processed = flute_preprocess(x, fs, 700, cfg);

observed = struct();
observed.f0Hz = flute_estimate_f0_global(processed, fs, [220 1500]);
observed.spectralCentroidHz = flute_spectral_centroid(flute_active_region(processed, fs), fs);
observed.mfccMean = flute_mfcc(flute_active_region(processed, fs), fs, cfg.mfccCount, cfg.melBandCount);
observed.harmonicRatio = flute_harmonic_ratio(flute_active_region(processed, fs), fs, observed.f0Hz);

scores = zeros(numel(templates), 1);
for k = 1:numel(templates)
    pitchCents = abs(1200 * log2(max(observed.f0Hz, eps) / templates(k).features.f0Hz));
    pitchScore = min(pitchCents / 150, 4);
    mfccScore = norm(observed.mfccMean - templates(k).features.mfccMean) / 50;
    centroidScore = abs(observed.spectralCentroidHz - templates(k).features.spectralCentroidHz) / 1500;
    harmonicScore = abs(observed.harmonicRatio - templates(k).features.harmonicRatio);
    scores(k) = 0.12 * pitchScore + 0.58 * mfccScore + 0.22 * centroidScore + 0.08 * harmonicScore;
end

[bestScore, bestIdx] = min(scores);
best = templates(bestIdx);
pitchErrorCents = 1200 * log2(max(observed.f0Hz, eps) / best.targetHz);

result = table(string(best.noteLabel), best.targetHz, observed.f0Hz, pitchErrorCents, bestScore, ...
    'VariableNames', ["note_label","target_hz","estimated_f0_hz","pitch_error_cents","score"]);
end

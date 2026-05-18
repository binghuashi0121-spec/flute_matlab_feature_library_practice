function build_flute_library(inputDir, noteMapCsv, outputDir)
%BUILD_FLUTE_LIBRARY Build standard flute WAV files and a template feature library.

if nargin < 1 || strlength(string(inputDir)) == 0
    inputDir = "input";
end
if nargin < 2 || strlength(string(noteMapCsv)) == 0
    noteMapCsv = "note_map_ascii.csv";
end
if nargin < 3 || strlength(string(outputDir)) == 0
    outputDir = "output";
end

targetFs = 44100;
cfg = flute_default_config(targetFs);

if ~exist(outputDir, "dir")
    mkdir(outputDir);
end
standardDir = fullfile(outputDir, "standard_wav");
plotDir = fullfile(outputDir, "plots");
if ~exist(standardDir, "dir")
    mkdir(standardDir);
end
if ~exist(plotDir, "dir")
    mkdir(plotDir);
end

noteMap = readtable(noteMapCsv, "TextType", "string");
n = height(noteMap);

templates = repmat(struct(), n, 1);
report = table('Size', [n 12], ...
    'VariableTypes', ["string","string","double","double","double","double","double","double","double","string","string","string"], ...
    'VariableNames', ["source_name","note_label","target_hz","estimated_f0_hz","pitch_error_cents","duration_seconds","snr_db","rms","spectral_centroid_hz","status","recommendation","output_name"]);

for k = 1:n
    row = noteMap(k, :);
    sourceFile = fullfile(inputDir, row.source_name);
    fprintf("Processing %s\n", sourceFile);

    report.source_name(k) = row.source_name;
    report.note_label(k) = row.note_label;
    report.target_hz(k) = row.target_hz;
    report.output_name(k) = row.output_name;

    try
        [x, fs] = flute_read_audio(sourceFile, targetFs);
        processed = flute_preprocess(x, fs, row.target_hz, cfg);
        features = flute_extract_features(processed, fs, row.target_hz, cfg);

        outputFile = fullfile(standardDir, row.output_name);
        audiowrite(outputFile, processed, fs, "BitsPerSample", 16);

        templates(k).noteLabel = char(row.note_label);
        templates(k).sourceName = char(row.source_name);
        templates(k).outputName = char(row.output_name);
        templates(k).targetHz = row.target_hz;
        templates(k).midi = row.midi;
        templates(k).features = features;

        report.estimated_f0_hz(k) = features.f0Hz;
        report.pitch_error_cents(k) = features.pitchErrorCents;
        report.duration_seconds(k) = numel(processed) / fs;
        report.snr_db(k) = features.snrDb;
        report.rms(k) = features.rms;
        report.spectral_centroid_hz(k) = features.spectralCentroidHz;
        [status, recommendation] = flute_quality_status(features, numel(processed) / fs);
        report.status(k) = status;
        report.recommendation(k) = recommendation;

        flute_plot_diagnostics(processed, fs, row.note_label, row.target_hz, features, fullfile(plotDir, erase(row.output_name, ".wav") + ".png"));
    catch ME
        warning("Failed to process %s: %s", sourceFile, ME.message);
        report.status(k) = "ERROR";
        report.recommendation(k) = string(ME.message);
    end
end

metadata = struct();
metadata.createdAt = char(datetime("now"));
metadata.targetFs = targetFs;
metadata.tuning = "F diao, tong yin zuo 5, A4=440Hz";
metadata.method = "silence trim, normalization, bandpass, spectral gate, template features";
metadata.noteMap = noteMap;

save(fullfile(outputDir, "flute_feature_library.mat"), "templates", "metadata");
writetable(report, fullfile(outputDir, "quality_report.csv"), "Encoding", "UTF-8");

fprintf("Finished. Standard WAV: %s\n", standardDir);
fprintf("Feature library: %s\n", fullfile(outputDir, "flute_feature_library.mat"));
fprintf("Quality report: %s\n", fullfile(outputDir, "quality_report.csv"));
end

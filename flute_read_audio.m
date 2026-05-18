function [x, fs] = flute_read_audio(filePath, targetFs)
if ~isfile(filePath)
    error("Audio file not found: %s", filePath);
end

[x, fs] = audioread(filePath);
if isempty(x)
    error("Audio file is empty: %s", filePath);
end

if size(x, 2) > 1
    x = mean(x, 2);
end
x = double(x(:));
x = x - mean(x, "omitnan");

if fs ~= targetFs
    x = flute_resample(x, fs, targetFs);
    fs = targetFs;
end
end

function filters = mel_filterbank(bandCount, nfft, fs, lowHz, highHz)
lowMel = hz_to_mel(lowHz);
highMel = hz_to_mel(highHz);
melPoints = linspace(lowMel, highMel, bandCount + 2);
hzPoints = mel_to_hz(melPoints);
bins = floor((nfft + 1) * hzPoints / fs) + 1;
maxBin = nfft / 2 + 1;
bins = max(1, min(maxBin, bins));

filters = zeros(bandCount, maxBin);
for m = 2:bandCount+1
    left = bins(m-1);
    center = bins(m);
    right = bins(m+1);
    if center > left
        filters(m-1, left:center) = (0:(center-left)) / (center-left);
    end
    if right > center
        filters(m-1, center:right) = (right-center:-1:0) / (right-center);
    end
end
end

function mel = hz_to_mel(hz)
mel = 2595 * log10(1 + hz / 700);
end

function hz = mel_to_hz(mel)
hz = 700 * (10.^(mel / 2595) - 1);
end

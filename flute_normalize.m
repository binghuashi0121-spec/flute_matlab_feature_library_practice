function y = flute_normalize(x, peakLevel)
x = x(:);
fullRms = sqrt(mean(x.^2));
targetRms = 0.18;
if fullRms < eps
    y = x;
    return;
end

gain = targetRms / fullRms;
y = x * gain;
y = max(min(y, peakLevel), -peakLevel);
end

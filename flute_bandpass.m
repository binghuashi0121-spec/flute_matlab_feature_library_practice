function y = flute_bandpass(x, fs, lowHz, highHz)
x = x(:);
highHz = min(highHz, fs / 2 - 1);
lowHz = max(20, lowHz);

if exist("butter", "file") == 2 && exist("filtfilt", "file") == 2
    [b, a] = butter(4, [lowHz highHz] / (fs / 2), "bandpass");
    y = filtfilt(b, a, x);
    y = y(:);
    return;
end

n = numel(x);
X = fft(x);
freq = (0:n-1)' * fs / n;
mask = (freq >= lowHz & freq <= highHz) | (freq >= fs - highHz & freq <= fs - lowHz);
X(~mask) = 0;
y = real(ifft(X));
y = y(:);
end

function y = flute_fade(x, fs, fadeSeconds)
y = x(:);
n = numel(y);
fadeN = min(floor(n / 2), round(fadeSeconds * fs));
if fadeN <= 1
    return;
end
fadeIn = linspace(0, 1, fadeN)';
fadeOut = flipud(fadeIn);
y(1:fadeN) = y(1:fadeN) .* fadeIn;
y(end-fadeN+1:end) = y(end-fadeN+1:end) .* fadeOut;
end

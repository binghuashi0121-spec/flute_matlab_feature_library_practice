function snrDb = flute_estimate_snr(x, fs)
x = x(:);
win = max(64, round(0.020 * fs));
env = movmean(x.^2, win);
if isempty(env) || max(env) < eps
    snrDb = -Inf;
    return;
end
active = env > max(env) * 0.20;
noise = env < max(env) * 0.05;
if ~any(noise)
    sorted = sort(env, "ascend");
    noisePower = median(sorted(1:max(1, round(0.15 * numel(sorted)))));
else
    noisePower = median(env(noise));
end
signalPower = median(env(active));
snrDb = 10 * log10(max(signalPower, eps) / max(noisePower, eps));
end

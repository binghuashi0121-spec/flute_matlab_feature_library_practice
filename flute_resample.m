function y = flute_resample(x, oldFs, newFs)
if exist("resample", "file") == 2
    y = resample(x, newFs, oldFs);
    y = y(:);
    return;
end

oldT = (0:numel(x)-1)' / oldFs;
newCount = max(1, round(numel(x) * newFs / oldFs));
newT = (0:newCount-1)' / newFs;
y = interp1(oldT, x, newT, "linear", 0);
y = y(:);
end

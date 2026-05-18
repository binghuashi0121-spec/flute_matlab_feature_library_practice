function [status, recommendation] = flute_quality_status(features, durationSeconds)
flags = strings(0);
if isnan(features.f0Hz)
    flags(end+1) = "无法估计基频";
elseif abs(features.pitchErrorCents) > 30
    flags(end+1) = "音准偏差超过30 cents";
end
if durationSeconds < 0.80
    flags(end+1) = "有效时长不足0.8秒";
end
if features.snrDb < 12
    flags(end+1) = "信噪比较低";
end

if isempty(flags)
    status = "OK";
    recommendation = "可作为原型标准音";
else
    status = "CHECK";
    recommendation = strjoin(flags, "; ");
end
end

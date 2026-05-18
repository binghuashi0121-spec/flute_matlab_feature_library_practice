# Matlab 竹笛标准音库与识别特征库

这个目录用于把 `F调筒音作5` 中的录音处理成两类输出：

- `standard_wav/`: 去噪、裁剪、归一化后的标准 WAV 音库。
- `flute_feature_library.mat`: 用于识别/校准的模板特征库。
- `quality_report.csv`: 每个音的时长、估计基频、目标频率偏差和补录建议。

## 一键运行

在 PowerShell 中进入本目录运行：

```powershell
.\run_pipeline.ps1
```

如果 `matlab` 不在 PATH 中，可以指定可执行文件：

```powershell
.\run_pipeline.ps1 -MatlabExe D:\bin\matlab.exe
```

脚本会把音频和 Matlab 代码复制到英文临时目录 `Desktop\flute_matlab_work\run` 中执行，避免 Matlab 在中文路径下启动失败。处理完成后，结果会复制回 `matlab_audio_library\output`。

## 识别单个新录音

处理完成后，在 Matlab 中运行：

```matlab
addpath('matlab_audio_library')
result = recognize_flute_note('some_audio.wav', 'matlab_audio_library/output/flute_feature_library.mat')
```

当前每个音只有一条样本，识别库适合做原型验证和音高校准，不适合作为最终鲁棒模型。后续建议每个音补录 5-10 条、每条 2-4 秒。

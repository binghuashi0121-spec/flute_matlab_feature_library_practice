param(
    [string]$SourceDir = "",
    [string]$WorkRoot = "$env:USERPROFILE\Desktop\flute_matlab_work",
    [string]$MatlabExe = "matlab"
)

$ErrorActionPreference = "Stop"

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$noteMapPath = Join-Path $projectDir "note_map.csv"
$noteMap = Import-Csv -Encoding UTF8 $noteMapPath

if ([string]::IsNullOrWhiteSpace($SourceDir)) {
    $parentDir = Split-Path -Parent $projectDir
    $candidate = Get-ChildItem -LiteralPath $parentDir -Directory | Where-Object {
        $dir = $_.FullName
        $found = 0
        foreach ($row in $noteMap) {
            if (Test-Path -LiteralPath (Join-Path $dir $row.source_name)) {
                $found++
            }
        }
        $found -eq $noteMap.Count
    } | Select-Object -First 1
    if ($null -eq $candidate) {
        throw "Cannot find the source audio directory. Pass -SourceDir with the folder that contains the note recordings."
    }
    $sourcePath = $candidate.FullName
}
else {
    $sourcePath = Resolve-Path (Join-Path $projectDir $SourceDir)
}

$workPath = Join-Path $WorkRoot "run"
$inputPath = Join-Path $workPath "input"
$scriptPath = Join-Path $workPath "scripts"
$outputPath = Join-Path $workPath "output"
$projectOutput = Join-Path $projectDir "output"

if (Test-Path $workPath) {
    Remove-Item -LiteralPath $workPath -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $inputPath, $scriptPath, $outputPath, $projectOutput | Out-Null
Copy-Item -LiteralPath $noteMapPath -Destination (Join-Path $workPath "note_map.csv") -Force
Copy-Item -Path (Join-Path $projectDir "*.m") -Destination $scriptPath -Force

foreach ($row in $noteMap) {
    $src = Join-Path $sourcePath $row.source_name
    if (-not (Test-Path -LiteralPath $src)) {
        throw "Missing source audio: $src"
    }
    $ext = [System.IO.Path]::GetExtension($row.source_name)
    $dst = Join-Path $inputPath ($row.note_label + $ext)
    Copy-Item -LiteralPath $src -Destination $dst -Force
}

$asciiMap = foreach ($row in $noteMap) {
    $ext = [System.IO.Path]::GetExtension($row.source_name)
    [pscustomobject]@{
        source_name  = $row.note_label + $ext
        note_label   = $row.note_label
        solfege      = $row.solfege
        octave_group = $row.octave_group
        scale_degree = $row.scale_degree
        midi         = $row.midi
        target_hz    = $row.target_hz
        output_name  = $row.output_name
    }
}
$asciiMap | Export-Csv -NoTypeInformation -Encoding UTF8 (Join-Path $workPath "note_map_ascii.csv")

Push-Location $workPath
try {
    & $MatlabExe -batch "addpath('scripts'); build_flute_library('input','note_map_ascii.csv','output');"
    if ($LASTEXITCODE -ne 0) {
        throw "Matlab exited with code $LASTEXITCODE"
    }
}
finally {
    Pop-Location
}

Copy-Item -Path (Join-Path $outputPath "*") -Destination $projectOutput -Recurse -Force
Write-Host "Done. Output copied to: $projectOutput"

<#
.SYNOPSIS
  Verifies an animated GIF by decoding EVERY frame with System.Drawing,
  checking corner(0,0) transparency (A=0), verifying NETSCAPE2.0 infinite loop,
  and optionally extracting sample frames as PNGs for visual inspection.
#>
param(
    [Parameter(Mandatory = $true)][string]$GifPath,
    [Parameter(Mandatory = $false)][string]$ExtractDir,
    [Parameter(Mandatory = $false)][string]$SampleFrames = "0,10,20,30"
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$resolved = (Resolve-Path $GifPath).Path
$rawBytes = [System.IO.File]::ReadAllBytes($resolved)
$ascii = [System.Text.Encoding]::ASCII.GetString($rawBytes)
$hasNetscape = $ascii.Contains("NETSCAPE2.0")

$sampleSet = @()
if ($ExtractDir) {
    if (-not (Test-Path $ExtractDir)) {
        New-Item -ItemType Directory -Path $ExtractDir -Force | Out-Null
    }
    $sampleSet = $SampleFrames.Split(",") | ForEach-Object { [int]($_.Trim()) }
}

$img = [System.Drawing.Image]::FromFile($resolved)
try {
    $dim = New-Object System.Drawing.Imaging.FrameDimension($img.FrameDimensionsList[0])
    $count = $img.GetFrameCount($dim)
    $badAlpha = 0
    $base = [System.IO.Path]::GetFileNameWithoutExtension($resolved)

    for ($i = 0; $i -lt $count; $i++) {
        $img.SelectActiveFrame($dim, $i) | Out-Null
        $bmp = New-Object System.Drawing.Bitmap($img)
        $c0 = $bmp.GetPixel(0, 0)
        if ($c0.A -ne 0) { $badAlpha++ }
        if ($ExtractDir -and ($sampleSet -contains $i)) {
            $outPng = Join-Path $ExtractDir ("{0}_f{1:D2}.png" -f $base, $i)
            $bmp.Save($outPng, [System.Drawing.Imaging.ImageFormat]::Png)
        }
        $bmp.Dispose()
    }

    Write-Output ("VERIFIED {0}: {1}x{2}, {3} frames decoded OK, corner(0,0) non-zero alpha={4}, NETSCAPE2.0={5}, bytes={6}" -f (Split-Path $resolved -Leaf), $img.Width, $img.Height, $count, $badAlpha, $hasNetscape, $rawBytes.Length)
    if ($badAlpha -gt 0) {
        Write-Warning "Detected $badAlpha frame(s) with non-transparent corner(0,0)!"
    }
    if (-not $hasNetscape) {
        Write-Warning "NETSCAPE2.0 infinite loop signature not found!"
    }
}
finally {
    $img.Dispose()
}

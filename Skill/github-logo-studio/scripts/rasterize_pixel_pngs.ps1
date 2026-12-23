<#
.SYNOPSIS
  Rasterizes pixel-art <rect> SVGs to crisp transparent PNGs using pure System.Drawing.
  Avoids headless Chrome height/transparency quirks on short pixel logos.
#>
param(
    [Parameter(Mandatory = $true)][string]$InputPath,
    [Parameter(Mandatory = $false)][string]$OutputDir,
    [Parameter(Mandatory = $false)][string]$Pattern = ".*\.svg$"
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

if (Test-Path $InputPath -PathType Leaf) {
    $svgs = @(Get-Item $InputPath)
    if (-not $OutputDir) { $OutputDir = $svgs[0].DirectoryName }
} else {
    $svgs = Get-ChildItem -Path $InputPath -Filter "*.svg" | Where-Object { $_.Name -match $Pattern } | Sort-Object Name
    if (-not $OutputDir) { $OutputDir = $InputPath }
}

if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

function Draw-SvgNode {
    param($Node, [int]$OffX, [int]$OffY, $Graphics, $BrushCache)
    $tx = $OffX; $ty = $OffY
    if ($Node.transform) {
        $tm = [regex]::Match([string]$Node.transform, 'translate\(\s*(-?\d+)\s*[,\s]\s*(-?\d+)\s*\)')
        if ($tm.Success) {
            $tx += [int]$tm.Groups[1].Value
            $ty += [int]$tm.Groups[2].Value
        }
    }
    foreach ($child in $Node.ChildNodes) {
        if ($child.LocalName -eq "rect") {
            $colHex = $child.fill
            if (-not $colHex -or $colHex -eq "none") { continue }
            if (-not $BrushCache.ContainsKey($colHex)) {
                $c = [System.Drawing.ColorTranslator]::FromHtml($colHex)
                $BrushCache[$colHex] = New-Object System.Drawing.SolidBrush($c)
            }
            $rx = [int]$child.x + $tx
            $ry = [int]$child.y + $ty
            $rw = [int]$child.width
            $rh = [int]$child.height
            $Graphics.FillRectangle($BrushCache[$colHex], $rx, $ry, $rw, $rh)
        } elseif ($child.LocalName -eq "g") {
            Draw-SvgNode -Node $child -OffX $tx -OffY $ty -Graphics $Graphics -BrushCache $BrushCache
        }
    }
}

foreach ($svg in $svgs) {
    $xml = [xml](Get-Content -Path $svg.FullName -Raw -Encoding UTF8)
    $w = [int]$xml.svg.width
    $h = [int]$xml.svg.height

    $bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::None

    $brushCache = @{}
    Draw-SvgNode -Node $xml.svg -OffX 0 -OffY 0 -Graphics $g -BrushCache $brushCache
    foreach ($b in $brushCache.Values) { $b.Dispose() }
    $g.Dispose()

    $outPng = Join-Path $OutputDir ($svg.BaseName + ".png")
    $bmp.Save($outPng, [System.Drawing.Imaging.ImageFormat]::Png)
    $p0 = $bmp.GetPixel(0, 0)
    $bmp.Dispose()
    Write-Output ("Rasterized {0}: {1}x{2} px, {3} B, corner(0,0) A={4}" -f ($svg.BaseName + ".png"), $w, $h, (Get-Item $outPng).Length, $p0.A)
}

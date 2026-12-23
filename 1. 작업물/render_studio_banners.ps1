$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$workDir = Join-Path $root "1. 작업물"
$tmpDir = Join-Path $workDir "tmp_studio_frames"
if (Test-Path $tmpDir) { Remove-Item $tmpDir -Recurse -Force }
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

function New-RoundedRectPath {
    param([float]$x, [float]$y, [float]$w, [float]$h, [float]$r)
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $path.AddArc($x, $y, $d, $d, 180, 90)
    $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function Save-RawBgra {
    param([System.Drawing.Bitmap]$Bmp, [string]$OutPath)
    $rect = New-Object System.Drawing.Rectangle(0, 0, $Bmp.Width, $Bmp.Height)
    $data = $Bmp.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $byteCount = $data.Stride * $Bmp.Height
    $buf = New-Object byte[] $byteCount
    [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $buf, 0, $byteCount)
    $Bmp.UnlockBits($data)
    [System.IO.File]::WriteAllBytes($OutPath, $buf)
}

function Lerp-Color {
    param($c1, $c2, [float]$t)
    $t = [Math]::Max(0, [Math]::Min(1, $t))
    $r = [int]([Math]::Round($c1.R + ($c2.R - $c1.R) * $t))
    $g = [int]([Math]::Round($c1.G + ($c2.G - $c1.G) * $t))
    $b = [int]([Math]::Round($c1.B + ($c2.B - $c1.B) * $t))
    return [System.Drawing.Color]::FromArgb(255, $r, $g, $b)
}

function Draw-Run {
    param($g, [float]$rx, [float]$ry, $font, $sf, $segs)
    $cx = $rx
    foreach ($s in $segs) {
        $g.DrawString($s.t, $font, $s.b, $cx, $ry, $sf)
        $cx += $g.MeasureString($s.t, $font, 800, $sf).Width
    }
    return $cx
}

$colBgA   = [System.Drawing.ColorTranslator]::FromHtml("#1a1b26")
$colBgB   = [System.Drawing.ColorTranslator]::FromHtml("#16161e")
$colLine  = [System.Drawing.ColorTranslator]::FromHtml("#292e42")
$colMuted = [System.Drawing.ColorTranslator]::FromHtml("#565f89")
$colLav   = [System.Drawing.ColorTranslator]::FromHtml("#c0caf5")
$colBlue  = [System.Drawing.ColorTranslator]::FromHtml("#7aa2f7")
$colCyan  = [System.Drawing.ColorTranslator]::FromHtml("#7dcfff")
$colPurp  = [System.Drawing.ColorTranslator]::FromHtml("#bb9af7")
$colMint  = [System.Drawing.ColorTranslator]::FromHtml("#9ece6a")
$colText  = [System.Drawing.ColorTranslator]::FromHtml("#a9b1d6")
$colCode  = [System.Drawing.ColorTranslator]::FromHtml("#737aa2")
$colKey   = [System.Drawing.ColorTranslator]::FromHtml("#9aa5ce")
$colRed   = [System.Drawing.ColorTranslator]::FromHtml("#f7768e")
$colYel   = [System.Drawing.ColorTranslator]::FromHtml("#e0af68")

$fontTitle    = New-Object System.Drawing.Font("Segoe UI", 42, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Point)
$fontPrompt   = New-Object System.Drawing.Font("Cascadia Mono", 11.5, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
$fontSub      = New-Object System.Drawing.Font("Cascadia Mono", 10.5, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
$fontChrome   = New-Object System.Drawing.Font("Cascadia Mono", 9.5, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
$fontCode     = New-Object System.Drawing.Font("Cascadia Mono", 10.2, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
$fontFoot     = New-Object System.Drawing.Font("Cascadia Mono", 10.2, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)
$fontFootMute = New-Object System.Drawing.Font("Cascadia Mono", 9.0, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Point)

$sfCenter = New-Object System.Drawing.StringFormat
$sfCenter.Alignment = [System.Drawing.StringAlignment]::Center
$sfCenter.LineAlignment = [System.Drawing.StringAlignment]::Center

$sfRight = New-Object System.Drawing.StringFormat
$sfRight.Alignment = [System.Drawing.StringAlignment]::Far
$sfRight.LineAlignment = [System.Drawing.StringAlignment]::Center

$sfLeft = New-Object System.Drawing.StringFormat([System.Drawing.StringFormat]::GenericTypographic)
$sfLeft.FormatFlags = $sfLeft.FormatFlags -bor [System.Drawing.StringFormatFlags]::MeasureTrailingSpaces

$frames = 40

# =====================================================================
# 1. STUDIO HEADER (1200x235)
# =====================================================================
$HW = 1200; $HH = 235
Write-Output "Rendering $frames studio header frames (${HW}x${HH})..."

for ($i = 0; $i -lt $frames; $i++) {
    $t = $i / [float]$frames
    $phase = $t * 2.0 * [Math]::PI

    $bmp = New-Object System.Drawing.Bitmap($HW, $HH, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    $outerPath = New-RoundedRectPath 0.75 0.75 ($HW - 1.5) ($HH - 1.5) 16
    $clipPath  = New-RoundedRectPath 0 0 $HW $HH 16
    $g.SetClip($clipPath)

    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(0, 0)),
        (New-Object System.Drawing.PointF($HW, $HH)),
        $colBgA, $colBgB
    )
    $g.FillRectangle($bgBrush, 0, 0, $HW, $HH)
    $bgBrush.Dispose()

    # Soft breathing violet nebula orb behind right-side skill snippet
    $orbPulse = 0.5 + 0.5 * [Math]::Sin($phase)
    $orbAlpha = [int](28 + 18 * $orbPulse)
    $orbCx = [float](995 + 16 * [Math]::Cos($phase))
    $orbCy = [float](95 + 10 * [Math]::Sin($phase))
    $orbPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $orbPath.AddEllipse($orbCx - 380, $orbCy - 205, 760, 410)
    $orbBrush = New-Object System.Drawing.Drawing2D.PathGradientBrush($orbPath)
    $orbBrush.CenterColor = [System.Drawing.Color]::FromArgb($orbAlpha, 187, 154, 247)
    $orbBrush.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 26, 27, 38))
    $g.FillPath($orbBrush, $orbPath)
    $orbBrush.Dispose(); $orbPath.Dispose()

    # Window top chrome bar
    $penLine = New-Object System.Drawing.Pen($colLine, 1.0)
    $g.DrawLine($penLine, 0, 42, $HW, 42)
    $penLine.Dispose()

    $dotCols = @($colRed, $colYel, $colMint)
    $dotXs = @(28, 48, 68)
    for ($d = 0; $d -lt 3; $d++) {
        $dp = 0.5 + 0.5 * [Math]::Sin($phase * 2.0 - $d * 0.9)
        $haloA = [int](20 + 48 * $dp)
        $hb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($haloA, $dotCols[$d].R, $dotCols[$d].G, $dotCols[$d].B))
        $g.FillEllipse($hb, $dotXs[$d] - 9, 21 - 9, 18, 18)
        $hb.Dispose()
        $db = New-Object System.Drawing.SolidBrush($dotCols[$d])
        $g.FillEllipse($db, $dotXs[$d] - 6, 21 - 6, 12, 12)
        $db.Dispose()
    }

    $cb = New-Object System.Drawing.SolidBrush($colMuted)
    $g.DrawString("github-logo-studio — ~/Skill/github-logo-studio", $fontChrome, $cb, (New-Object System.Drawing.RectangleF(0, 0, $HW, 42)), $sfCenter)
    $cb.Dispose()

    # Cycling active-line highlight on right-side skill object
    $activeProp = [int][Math]::Floor($t * 3) % 3
    $hlY = 103 + $activeProp * 22
    $hlBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(24, 122, 162, 247))
    $hlPath = New-RoundedRectPath 846 $hlY 300 21 5
    $g.FillPath($hlBrush, $hlPath)
    $hlBrush.Dispose(); $hlPath.Dispose()

    $accentBar = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(180, 122, 162, 247))
    $g.FillRectangle($accentBar, 846, $hlY + 3, 2.5, 15)
    $accentBar.Dispose()

    $bCode = New-Object System.Drawing.SolidBrush($colCode)
    $bKey  = New-Object System.Drawing.SolidBrush($colKey)
    $bMint = New-Object System.Drawing.SolidBrush($colMint)
    $bCyan = New-Object System.Drawing.SolidBrush($colCyan)
    $bPurp = New-Object System.Drawing.SolidBrush($colPurp)

    $g.DrawString("const skill = {", $fontCode, $bCode, 858, 81, $sfLeft)
    [void](Draw-Run $g 878 105 $fontCode $sfLeft @(
        @{ t = "pixel"; b = $bKey },
        @{ t = ": "; b = $bCode },
        @{ t = '"8-bit · 3D Bevel"'; b = $bMint },
        @{ t = ","; b = $bCode }
    ))
    [void](Draw-Run $g 878 127 $fontCode $sfLeft @(
        @{ t = "vector"; b = $bKey },
        @{ t = ": "; b = $bCode },
        @{ t = '"SVG · Glass · Term"'; b = $bCyan },
        @{ t = ","; b = $bCode }
    ))
    [void](Draw-Run $g 878 149 $fontCode $sfLeft @(
        @{ t = "gif"; b = $bKey },
        @{ t = ": "; b = $bCode },
        @{ t = '"GIF89a · Alpha=0"'; b = $bPurp }
    ))
    $g.DrawString("};", $fontCode, $bCode, 858, 171, $sfLeft)

    # Tiny floating pixel sparkles cluster to evoke logo studio identity!
    $spAlpha1 = [int](140 + 115 * (0.5 + 0.5 * [Math]::Sin($phase * 2.0)))
    $spAlpha2 = [int](120 + 135 * (0.5 + 0.5 * [Math]::Cos($phase * 2.0)))
    $bSp1 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($spAlpha1, 125, 207, 255))
    $bSp2 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($spAlpha2, 224, 175, 104))
    # Plus sparkle top-center-right
    $g.FillRectangle($bSp1, 780, 62, 5, 15)
    $g.FillRectangle($bSp1, 775, 67, 15, 5)
    # Mini diamond/plus sparkle near title
    $g.FillRectangle($bSp2, 742, 168, 4, 12)
    $g.FillRectangle($bSp2, 738, 172, 12, 4)
    $bSp1.Dispose(); $bSp2.Dispose()

    # Prompt line + blinking mint cursor
    $g.DrawString("$ studio init", $fontPrompt, $bMint, 68, 72, $sfLeft)
    $promptW = $g.MeasureString("$ studio init", $fontPrompt, 350, $sfLeft).Width
    $cursorOn = ([Math]::Floor($t * 4) % 2) -eq 0
    if ($cursorOn) {
        $g.FillRectangle($bMint, 68 + $promptW + 6, 75, 8.5, 16)
    }

    # Main Title "github-logo-studio" with diagonal glossy sweep
    $titlePath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $titlePath.AddString("github-logo-studio", $fontTitle.FontFamily, [int][System.Drawing.FontStyle]::Bold, 58, (New-Object System.Drawing.PointF(63, 99)), $sfLeft)

    $nameGrad = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(63, 0)),
        (New-Object System.Drawing.PointF(630, 0)),
        $colLav, $colCyan
    )
    $cbBlend = New-Object System.Drawing.Drawing2D.ColorBlend(3)
    $cbBlend.Colors = @($colLav, $colBlue, $colCyan)
    $cbBlend.Positions = @(0.0, 0.52, 1.0)
    $nameGrad.InterpolationColors = $cbBlend
    $g.FillPath($nameGrad, $titlePath)
    $nameGrad.Dispose()

    if ($t -ge 0.08 -and $t -le 0.62) {
        $st = ($t - 0.08) / 0.54
        $sx = -80 + $st * 800
        $prevClip = $g.Clip.Clone()
        $g.SetClip($titlePath, [System.Drawing.Drawing2D.CombineMode]::Intersect)
        $p1 = New-Object System.Drawing.PointF([float]$sx, [float]95)
        $p2 = New-Object System.Drawing.PointF([float]($sx + 120), [float]180)
        $shineBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            $p1, $p2,
            [System.Drawing.Color]::FromArgb(0, 255, 255, 255),
            [System.Drawing.Color]::FromArgb(0, 255, 255, 255)
        )
        $sBlend = New-Object System.Drawing.Drawing2D.ColorBlend(3)
        $sBlend.Colors = @(
            [System.Drawing.Color]::FromArgb(0, 255, 255, 255),
            [System.Drawing.Color]::FromArgb(145, 255, 255, 255),
            [System.Drawing.Color]::FromArgb(0, 255, 255, 255)
        )
        $sBlend.Positions = @(0.0, 0.5, 1.0)
        $shineBrush.InterpolationColors = $sBlend
        $g.FillRectangle($shineBrush, $sx, 95, 130, 88)
        $shineBrush.Dispose()
        $g.SetClip($prevClip, [System.Drawing.Drawing2D.CombineMode]::Replace)
        $prevClip.Dispose()
    }
    $titlePath.Dispose()

    # Flowing Tokyonight spectrum accent bar clear of g descender
    $barPath = New-RoundedRectPath 68 183 470 3.5 1.75
    $barBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(68, 183)),
        (New-Object System.Drawing.PointF(538, 183)),
        $colBlue, $colMint
    )
    $c0 = Lerp-Color $colBlue $colPurp (0.5 + 0.5 * [Math]::Sin($phase))
    $c1 = Lerp-Color $colPurp $colMint (0.5 + 0.5 * [Math]::Sin($phase + 2.1))
    $c2 = Lerp-Color $colMint $colCyan (0.5 + 0.5 * [Math]::Sin($phase + 4.2))
    $bBlend = New-Object System.Drawing.Drawing2D.ColorBlend(3)
    $bBlend.Colors = @($c0, $c1, $c2)
    $bBlend.Positions = @(0.0, 0.5, 1.0)
    $barBrush.InterpolationColors = $bBlend
    $g.FillPath($barBrush, $barPath)
    $barBrush.Dispose(); $barPath.Dispose()

    $bText = New-Object System.Drawing.SolidBrush($colText)
    $g.DrawString("Retro Pixel  ·  Modern Vector  ·  Transparent GIF89a", $fontSub, $bText, 68, 198, $sfLeft)
    $bText.Dispose()

    $bCode.Dispose(); $bKey.Dispose(); $bMint.Dispose(); $bCyan.Dispose(); $bPurp.Dispose()

    $g.ResetClip()
    $penBorder = New-Object System.Drawing.Pen($colLine, 1.5)
    $g.DrawPath($penBorder, $outerPath)
    $penBorder.Dispose()
    $outerPath.Dispose(); $clipPath.Dispose()
    $g.Dispose()

    Save-RawBgra -Bmp $bmp -OutPath (Join-Path $tmpDir ("hdr_{0:D2}.rgba" -f $i))
    $bmp.Dispose()
}

# =====================================================================
# 2. STUDIO FOOTER (1200x76)
# =====================================================================
$FW = 1200; $FH = 76
Write-Output "Rendering $frames studio footer frames (${FW}x${FH})..."

for ($i = 0; $i -lt $frames; $i++) {
    $t = $i / [float]$frames
    $phase = $t * 2.0 * [Math]::PI

    $bmp = New-Object System.Drawing.Bitmap($FW, $FH, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    $outerPath = New-RoundedRectPath 0.75 0.75 ($FW - 1.5) ($FH - 1.5) 12
    $clipPath  = New-RoundedRectPath 0 0 $FW $FH 12
    $g.SetClip($clipPath)

    $bBg = New-Object System.Drawing.SolidBrush($colBgA)
    $g.FillRectangle($bBg, 0, 0, $FW, $FH)
    $bBg.Dispose()

    $fBar = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(0, 0)),
        (New-Object System.Drawing.PointF($FW, 0)),
        $colBlue, $colMint
    )
    $fc0 = Lerp-Color $colBlue $colPurp (0.5 + 0.5 * [Math]::Sin($phase))
    $fc1 = Lerp-Color $colPurp $colCyan (0.5 + 0.5 * [Math]::Sin($phase + 2.1))
    $fc2 = Lerp-Color $colMint $colBlue (0.5 + 0.5 * [Math]::Sin($phase + 4.2))
    $fbBlend = New-Object System.Drawing.Drawing2D.ColorBlend(3)
    $fbBlend.Colors = @($fc0, $fc1, $fc2)
    $fbBlend.Positions = @(0.0, 0.5, 1.0)
    $fBar.InterpolationColors = $fbBlend
    $g.FillRectangle($fBar, 0, 0, $FW, 3.5)
    $fBar.Dispose()

    $pulse = 0.5 + 0.5 * [Math]::Sin($phase * 2.0)
    $haloR = 9 + 4 * $pulse
    $haloA = [int](28 + 56 * $pulse)
    $hb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($haloA, 158, 206, 106))
    $g.FillEllipse($hb, 34 - $haloR, 40 - $haloR, $haloR * 2, $haloR * 2)
    $hb.Dispose()

    $bMint = New-Object System.Drawing.SolidBrush($colMint)
    $bText = New-Object System.Drawing.SolidBrush($colText)
    $bBlue = New-Object System.Drawing.SolidBrush($colBlue)
    $bPurp = New-Object System.Drawing.SolidBrush($colPurp)
    $bMute = New-Object System.Drawing.SolidBrush($colMuted)

    $g.FillEllipse($bMint, 29, 35, 10, 10)

    $endX = Draw-Run $g 52 32 $fontFoot $sfLeft @(
        @{ t = "studio"; b = $bMint },
        @{ t = ":";      b = $bText },
        @{ t = "~";      b = $bBlue },
        @{ t = "$ build --alpha --loop "; b = $bText },
        @{ t = '"Ready for your next README!"'; b = $bPurp }
    )

    $cursorOn = ([Math]::Floor($t * 4) % 2) -eq 0
    if ($cursorOn) {
        $g.FillRectangle($bMint, $endX + 8, 32, 8, 16)
    }

    $frRect = New-Object System.Drawing.RectangleF([float]0, [float]0, [float]($FW - 36), [float]($FH + 2))
    $g.DrawString("PIXEL · VECTOR · GIF89a", $fontFootMute, $bMute, $frRect, $sfRight)

    $bMint.Dispose(); $bText.Dispose(); $bBlue.Dispose(); $bPurp.Dispose(); $bMute.Dispose()

    $g.ResetClip()
    $penBorder = New-Object System.Drawing.Pen($colLine, 1.5)
    $g.DrawPath($penBorder, $outerPath)
    $penBorder.Dispose()
    $outerPath.Dispose(); $clipPath.Dispose()
    $g.Dispose()

    Save-RawBgra -Bmp $bmp -OutPath (Join-Path $tmpDir ("ftr_{0:D2}.rgba" -f $i))
    $bmp.Dispose()
}

$fontTitle.Dispose(); $fontPrompt.Dispose(); $fontSub.Dispose()
$fontChrome.Dispose(); $fontCode.Dispose(); $fontFoot.Dispose(); $fontFootMute.Dispose()
$sfCenter.Dispose(); $sfRight.Dispose(); $sfLeft.Dispose()
Write-Output "All studio raw frames exported to $tmpDir"

# Troubleshooting & GitHub README Embedding Guide

## Common Environment & Tooling Pitfalls

### 1. Python / FFmpeg / ImageMagick Unavailable
- On Windows sandboxes, `python` / `py` may resolve to disabled Windows Store aliases.
- `ffmpeg`, `magick`, and `rsvg-convert` are not required — use **Node.js** + **PowerShell `System.Drawing`**.

### 2. Headless Chrome Quirks (Korean Paths & Transparency)
- Non-ASCII `--user-data-dir` paths (e.g., containing `오창현` or `작업물`) can make headless Chrome exit silently without writing a PNG. Always use an ASCII path such as `C:\Users\Public\gg_chrome_tmp` and remove it in a `finally` block.
- `Start-Process -ArgumentList` joins strings without quoting spaces inside arguments. Render `--screenshot=` to an ASCII no-space temp path (e.g. `C:\Users\Public\gg_svg_wrap_tmp\shot.png`), then `Move-Item -Force` to the real destination path containing spaces/Korean characters.
- Headless Chrome can intermittently mis-rasterize individual transparent pixel `<rect>` SVGs at short heights (producing tiny partial PNGs). **Always use `scripts/rasterize_pixel_pngs.ps1` (`System.Drawing`) for pixel SVGs** instead of Chrome.
- Reserve headless Chrome for modern vector SVGs (gradients/filters/paths) and full HTML preview sheets. Running Chrome against `C:\Users\Public` temp directories requires unsandboxed execution if the sandbox blocks that path.

### 3. PowerShell `System.Drawing` & Syntax Traps
- PowerShell 5.1 does not support `&&` or `||`; chain commands with `;` and check exit status.
- Inside `New-Object Type(arg1, arg2)`, inline math like `$sx + 115, 175` can trigger `[System.Object[]] op_Addition` errors. Pre-compute into typed variables first (`$p1 = New-Object System.Drawing.PointF([float]$sx, [float]95)`).
- Always use `TextRenderingHint::AntiAliasGridFit` (not `ClearTypeGridFit`) on dark/transparent surfaces to avoid color fringes.
- Never swap `BGRA → RGBA` in a PowerShell pixel loop for large frames (takes 20–90s). Dump raw `Format32bppArgb` bytes via `Marshal.Copy` + `WriteAllBytes` and pass `--bgra` to `gif89a_encoder.js` (swaps in Node.js in ~10ms).
- Measure multi-colored code/prompt text runs sequentially using `MeasureString` with `GenericTypographic | MeasureTrailingSpaces` so punctuation (`,`, `:`) and blinking cursors never drift.

### 4. GIF89a Encoding & Gradient Banding
- **LZW off-by-one bug**: Bump `codeSize` when `nextCode > (1 << codeSize) && codeSize < 12` (NOT `>=` / `===`). Using `===` causes `System.Drawing` GDI+ decode failures (`A generic error occurred in GDI+`) on `SelectActiveFrame`.
- **Dark gradient banding**: Large radial glows can show contour rings in a 255-color GIF. Pass `--dither` to `gif89a_encoder.js` — it applies subtle 4×4 Bayer ordered dithering *strictly* to dark low-contrast pixels (`lum < 68 && r < 95 && g < 95 && b < 115`) so text and bright accents remain razor crisp.
- **Keep `--dither` OFF for pixel art** so flat pixel blocks remain 100% pure solid colors.

## GitHub README Embedding Best Practices

### Why Not Drag-and-Drop (`user-attachments`)?
- Drag-and-dropping **`.svg`** directly into GitHub's README editor can paste broken raw SVG markup or fail to render animations.
- Drag-and-dropping **`.gif`** wraps it in GitHub's preview card (`--bgColor-muted`, `#151b23` rounded box) even when the GIF itself is `A=0` transparent, and often inserts oversized attributes like `width="1224" height="200"`.

### Recommended Upload Method
1. In the target repository, open `assets/` (or `docs/`) and click **Add file → Upload files**, then commit the GIF.
2. Reference the committed file directly with clean width control (omit hardcoded `height` so aspect ratio stays exact):

```markdown
<!-- Project pixel logo (compact README scale) -->
<div align="center">
  <img src="docs/your_logo_animated.gif" width="460" alt="Project Logo" />
</div>

<!-- Full-width profile header & footer -->
<div align="center">
  <img src="assets/M2_modern_tokyonight_term_header_animated.gif" width="100%" alt="Profile Header" />
</div>

<div align="center">
  <img src="assets/M2_modern_tokyonight_term_footer_animated.gif" width="100%" alt="Profile Footer" />
</div>
```

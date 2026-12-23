---
name: github-logo-studio
description: >-
  Generates crisp, GitHub-ready project logos, profile headers, and footers in both
  retro 8-bit pixel art (raccOOn-style chunky bevel + themed icons/badges) and modern
  vector themes (navy glass wave, Tokyonight terminal, editorial zinc & rose). Produces
  static SVG/PNG drafts for review and encodes approved selections into verified
  transparent-background animated GIF89a files. Use when the user provides a GitHub
  repository or profile URL and asks to design, iterate, or animate a README logo,
  banner, header, or footer.
---

# GitHub Logo Studio

Follow this runbook to design, preview, polish, and animate GitHub README logos, headers, and footers using the established 3-folder workspace convention.

## Folder Contract

Always respect this project workspace structure:

| Folder | Purpose |
| :--- | :--- |
| `1. 작업물/` | All generator scripts, raw frames, HTML/PNG dark-mode preview sheets, verification PNGs, and design notes. |
| `2. 결과물/` | Candidate SVG/PNG drafts for review and copies of finalized animated GIFs. |
| `3. 레퍼런스/` | Approved final animated GIF library (never delete existing files). Read before designing new projects to match tone and quality. |

## Core Standing Rules

1. **Animations are ALWAYS transparent GIF89a** (never SVG animation).
2. **Dark-mode & light-mode legibility**: Pixel logos must use dark outlines (e.g. `#0b1220` or `#1a1b26`) and 2px extruded 3D shadows.
3. **Typography & pixel clarity**: Generate pixel logos at natural README scale (~330–745px wide, `scale=4..6`), not oversized banners.
4. **Never rely on unverified output**: Visually inspect preview sheets and decoded GIF frames before reporting completion.
5. **Respect Windows / PowerShell constraints**: Use Node.js (`node`) and PowerShell `System.Drawing` (avoid Python Store aliases or unavailable `ffmpeg`/`magick`). When rendering modern SVGs with headless Chrome, always pass an ASCII `--user-data-dir` and copy target SVG/output to an ASCII temp folder.

## Workflow

### Step 1: Analyze the Target Repo or Profile
1. Fetch the target `README.md` (and check existing badges, color themes, stats card themes like `tokyonight`, linked portfolio colors, and project purpose).
   - GitHub API endpoint: `https://api.github.com/repos/<owner>/<repo>/readme` (base64 content; note network calls require unsandboxed execution if blocked).
2. List `3. 레퍼런스/` to avoid repeating icons/palettes and to stay cohesive across the user's showcase series. See [style-catalog.md](./references/style-catalog.md) for the catalog of completed styles and palettes.

### Step 2: Design & Generate Static Concepts in `1. 작업물/` → `2. 결과물/`
1. Offer **3–4 distinct concepts** for a project logo, OR **3 pixel + 3 modern paired header/footer sets** when asked for a full profile redesign:
   - **Pixel Art Style (SVG + transparent PNG)**: Chunky 9-row retro bitmap font, `gap=1..2`, 2px extruded 3D shadow, `#0b1220`/`#1a1b26` outline, gradient bevel or highlight/base/bottom shading, floating sparkles, and 1–2 project-themed icons or rounded pill badges (`[AI]`, `[DEV]`, etc.). Leave at least **1 empty pixel column** between text outlines and adjacent badges.
   - **Modern Vector Style (SVG + PNG, 1200px wide)**: Choose palette matching the repo/profile (e.g. Navy Glass Wave, Tokyonight Terminal `#1a1b26`, Editorial Zinc `#09090b` + Rose `#fb7185`). Check text bounds so titles never overlap side code motifs or descenders (`g`, `y`).
2. Write the generator script inside `1. 작업물/`, output SVGs to both `1. 작업물/` and `2. 결과물/`, and build dark-mode preview HTML (`#0d1117` GitHub dark canvas).
3. Rasterize **pixel SVGs** to crisp transparent PNGs using the bundled pure `System.Drawing` helper (avoids headless Chrome height/alpha bugs):
   ```powershell
   powershell -ExecutionPolicy Bypass -File "Skill\github-logo-studio\scripts\rasterize_pixel_pngs.ps1" -InputPath "2. 결과물" -OutputDir "2. 결과물" -Pattern "^P[1-3]_.*\.svg$"
   ```
4. Render **modern SVGs** and dark-mode preview HTML sheets via headless Chrome using ASCII temp paths and `--default-background-color=00000000` (see [troubleshooting.md](./references/troubleshooting.md)).

### Step 3: Visually Inspect Static Drafts
1. Open the preview PNG(s) and key individual PNGs at high resolution.
2. Check for:
   - Badge/letter/icon outline collisions (especially descenders `g`/`y` and trailing dots/sparkles).
   - Low contrast on GitHub Dark Mode (`#0d1117`) for dark icons (e.g. graduation caps, outlines).
   - Exact alignment and spacing of sequential tokens (measure strings rather than hardcoding `x` offsets).
   - `corner(0,0)` alpha is `0` on transparent pixel PNGs.
3. Fix any defect, regenerate, and re-inspect before showing options to the user.

### Step 4: Present Drafts & Wait for Selection
Present clickable `file:///` links (forward slashes) to the preview sheet(s) and each candidate in `2. 결과물/`, summarizing the concept of each option concisely in Korean. Ask which option the user wants to animate.

### Step 5: Animate the Selected Option as Transparent GIF89a
1. **Pixel Logo Animation**:
   - Natural compact scale (~330–615px wide for logos; ~685–960px for profile banners).
   - Classic subtle loop (~1.8–3.2s): diagonal glossy wordmark shine sweep, twinkling sparkles, bouncing/pulsing themed icons (e.g., equalizer bars, heartbeat double-pulse, floating wave/dots).
   - Export each frame as raw `RGBA` (or `BGRA`) into `1. 작업물/tmp_frames/`.
2. **Modern Banner Animation**:
   - Seamless ~4.0s loop (40 frames at `100ms` / delay `10cs`).
   - Tasteful calm motion: blinking terminal cursor (dynamically measured), diagonal shine sweep clipped inside title text, flowing gradient accent bar placed clear of `g`/`y` descenders, subtle cycling active-line highlight on code snippets, breathing soft glow orb.
   - Render frames via PowerShell `System.Drawing` (`Format32bppArgb`, `AntiAliasGridFit`, sequential `MeasureString` for code tokens), dump raw `BGRA` bytes directly for speed.
3. Encode with the bundled zero-dependency encoder [gif89a_encoder.js](./scripts/gif89a_encoder.js):
   ```powershell
   # Pixel art (exact crisp palette, no dithering):
   node "Skill\github-logo-studio\scripts\gif89a_encoder.js" --dir "1. 작업물\tmp_frames" --prefix "logo" --width 545 --height 135 --frames 24 --delay 10 --out "3. 레퍼런스\<name>_animated.gif"

   # Modern gradient banner (BGRA dump + selective dark-gradient Bayer 4x4 debanding):
   node "Skill\github-logo-studio\scripts\gif89a_encoder.js" --dir "1. 작업물\tmp_frames" --prefix "hdr" --width 1200 --height 235 --frames 40 --delay 10 --bgra --dither --out "3. 레퍼런스\<name>_animated.gif"
   ```
4. Copy the finalized GIF into **both** `3. 레퍼런스/` and `2. 결과물/`.

### Step 6: Mandatory GIF Verification
Run [verify_gif.ps1](./scripts/verify_gif.ps1) on every generated GIF:
```powershell
powershell -ExecutionPolicy Bypass -File "Skill\github-logo-studio\scripts\verify_gif.ps1" -GifPath "3. 레퍼런스\<name>_animated.gif" -ExtractDir "1. 작업물\verify" -SampleFrames "0,10,20,30"
```
Confirm:
- Every frame decodes with zero GDI+ errors.
- `corner(0,0)` alpha is `0` on **all** frames.
- `NETSCAPE2.0` infinite-loop extension is present.
- Visually inspect extracted PNG frames at high resolution for banding, overlaps, cursor/comma spacing, or descender clipping. Fix and re-verify if any defect appears.
- Remove heavy raw frame temp folder (`1. 작업물/tmp_frames/`) once verified.

### Step 7: Deliver Final Files & GitHub README Snippet
Provide clickable `file:///` links to the verified GIF(s) in both `2. 결과물/` and `3. 레퍼런스/`, plus the ready-to-paste `README.md` snippet (recommending committing files into `assets/` or `docs/` via **Add file → Upload files** rather than drag-and-drop `user-attachments` — see [troubleshooting.md](./references/troubleshooting.md)).

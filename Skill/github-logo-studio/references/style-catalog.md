# Style Catalog & Approved Reference Library

Approved animated GIFs stored in `3. 레퍼런스/`. Consult this list before designing new logos so every project in the portfolio stays cohesive yet visually distinct.

## Completed Project Logos (10 Pixel Showcase Logos)

| # | Reference File (`3. 레퍼런스/`) | Project | Style Notes |
| :---: | :--- | :--- | :--- |
| 1 | `08_pixel_tier_badge_animated.gif` | GridGuard HVAC (`gridguard-hvac-showcase`) | Chunky bevel wordmark + rounded green `[HVAC]` tier badge + power/temp icons |
| 2 | `04_algopulse_arcade_bevel_animated.gif` | AlgoPulse (`algo-pulse-showcase`) | Violet→cyan arcade bevel + equalizer trend bars + pulsing heart + 7 SNS polling dots |
| 3 | `03_docupilot_word_ppt_ai_animated.gif` | DocuPilot (`docu-pilot-showcase`) | Multi-badge stack theme (Word/PPT/AI orange palette) |
| 4 | `03_privacyguard_arcade_bevel_animated.gif` | Privacy Guard AI (`privacy-guard-ai-showcase`) | Blue arcade bevel + shield/privacy accent motif |
| 5 | `01_codementor_guard_badge_animated.gif` | Code Mentor Guard (`code-mentor-guard-showcase`) | Crimson/dark guard badge + code mentoring motif |
| 6 | `03_visionup_stack_animated.gif` | Vision-UP (`Vision-UP-Physics-Audio-Showcase`) | Stacked layout + lime/electric accents for physics/audio |
| 7 | `03_marketingdr_arcade_animated.gif` | 대전 마케팅 닥터 (`Hacathon_AI-Project-showcase`) | Rose arcade lettering + campaign/doctor motif |
| 8 | `02_agvoht_heatmap_bevel_animated.gif` | AGV/OHT 열화 예지보전 AI (`agv-oht-multimodal-predictive-maintenance-showcase`) | Orange heatmap bevel palette for predictive maintenance |
| 9 | `04_browser_portfolio_cv_animated.gif` | Academic Portfolio (`Personal_Website_Deployment`) | Browser/CV pixel framing + rose-tinted academic vibe |
| 10 | `02_gdgoc_portfolio_4color_animated.gif` | Portfolio Template (`portfolio-template`) | 4-color Google/GDGoC palette blocks |

## Completed Profile Header & Footer Sets (`och7905/och7905`)

| Reference File (`3. 레퍼런스/`) | Size | Duration / Frames | Key Details |
| :--- | :---: | :---: | :--- |
| `M2_modern_tokyonight_term_header_animated.gif` | `1200×235` | 4.0s / 40f (648 KB) | Tokyonight `#1a1b26` terminal chrome, `$ whoami` blinking cursor, diagonal sheen on `Changhyeon Oh`, flowing accent bar clear of `g`/`y`, cycling active-line highlight on `const dev` code snippet, dithered violet glow orb |
| `M2_modern_tokyonight_term_footer_animated.gif` | `1200×76` | 4.0s / 40f (20 KB) | Flowing top gradient hairline, breathing online mint LED, `och7905:~$ echo ...` with blinking cursor |

## Design Standards

### Retro Pixel Art (`P` Series / Showcase Logos)
- **Font**: Chunky 9-row bitmap font (`g`/`y` descend to row 10–11), `gap=1..2`.
- **Outline & Shadow**: Dark outline (`#0b1220` or `#1a1b26`) + 2px bottom-right extruded 3D shadow (`shadow` / `shadowDeep`) so text stays legible on both GitHub Dark and Light Mode.
- **Shading**: Either vertical 9-step bevel ramp (`#ffffff` top highlight down to deep hue) or 3-band highlight/base/bottom shading.
- **Badges & Spacing**:
  - Account for full outline width (`endX + 3` for shadowed text outline, `bx2 + 1` outline / `bx2 + 2` shadow for badges).
  - Always leave **at least 1 empty pixel column** between text outlines, badges, and decorative sparkles.
  - Keep floating hearts/dots separated by **1–2 transparent pixel rows** from bars or descenders.
- **Dark-mode icon contrast**: Lift dark slate icons (e.g. graduation cap top) to `#64748b`/`#71717a` or add bright accent rims so they remain clearly visible against `#0d1117`.
- **Scale**: `pixelSize = 4..6` (~330–615px wide for logos; ~685–960px for profile banners).

### Modern Vector Themes (`M` Series)
1. **Navy Glass Wave**: `#0f172a → #172554 → #0c1528`, translucent layered ocean waves, blueprint dot grid, `#38bdf8` cyan accent, `AI & BACKEND DEVELOPER` pill.
2. **Tokyonight Terminal** (matches `github-profile-summary-cards` `theme=tokyonight`):
   - Background `#1a1b26 → #16161e`, border `#292e42`, muted `#565f89`
   - Accents: Lavender `#c0caf5`, Blue `#7aa2f7`, Cyan `#7dcfff`, Purple `#bb9af7`, Mint `#9ece6a`, Red `#f7768e`, Yellow `#e0af68`
   - Fonts (verified installed on Windows): `Segoe UI` (display title), `Cascadia Mono` / `Consolas` (terminal & code)
3. **Editorial Zinc & Rose** (matches `och7905.github.io`): `#09090b → #18181b`, zinc border `#27272a`, rose accent `#fb7185`, thin corner ticks and diamond divider.

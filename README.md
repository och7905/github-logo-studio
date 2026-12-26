# github-logo-studio

GitHub README용 **레트로 픽셀 로고**, **모던 벡터 헤더·푸터**, **투명 배경 애니메이션 GIF**를 일관된 품질로 제작하기 위한 AI 에이전트 Skill 및 레퍼런스 아카이브입니다.

<img width="480" alt="LogoStudio" src="3.%20레퍼런스/01_logostudio_arcade_gif_badge_animated.gif" />

다른 PC에 이 저장소를 클론한 뒤, 에이전트에게 `Skill` 폴더를 참고하도록 요청하면 동일한 스타일과 검증 절차로 새 프로젝트 로고를 바로 생성할 수 있습니다.

---

## 폴더 구조

```text
.
├── assets/                                   # 이 저장소 README 전용 헤더·푸터 GIF (2종)
├── Skill/
│   └── github-logo-studio/
│       ├── SKILL.md                          # 제작 런북 및 핵심 규칙
│       ├── references/
│       │   ├── style-catalog.md              # 승인된 12종 레퍼런스 카탈로그 및 디자인 규격
│       │   └── troubleshooting.md            # Windows/Chrome/GIF 인코딩 주의사항 및 README 적용법
│       └── scripts/
│           ├── gif89a_encoder.js             # 무의존성 Node.js GIF89a 인코더 (투명/무한루프/디더링)
│           ├── rasterize_pixel_pngs.ps1      # System.Drawing 기반 투명 픽셀 PNG 변환기
│           └── verify_gif.ps1                # 전 프레임 디코딩·투명도·루프 시그니처 검증기
├── 1. 작업물/                                # 생성 스크립트, 미리보기 시트, 검수 프레임, 설계 메모
├── 2. 결과물/                                # 검토용 시안(SVG/PNG) 및 최종 완성본(GIF)
└── 3. 레퍼런스/                              # 확정된 프로젝트 로고·배너 애니메이션 GIF 아카이브 (12종)
```

---

## 빠른 사용법

### 1. 다른 PC에서 새 로고 만들기
이 저장소를 클론한 뒤 AI 에이전트(Antigravity, Claude Code, Cursor 등)에게 아래와 같이 요청하세요.

```text
Skill 폴더의 github-logo-studio/SKILL.md를 참고해서
https://github.com/<owner>/<repo> 저장소 README를 확인하고 로고 시안 3~4개 만들어줘.
```

마음에 드는 시안 번호를 고르면, **투명 배경 애니메이션 GIF**로 제작해 `2. 결과물/`과 `3. 레퍼런스/`에 저장하고 전 프레임 검증까지 마쳐줍니다.

### 2. 프로필 상단·하단 배너 만들기
```text
Skill 폴더를 참고해서 https://github.com/<username> 프로필의
상단·하단 배너 시안(픽셀 3세트 + 모던 3세트)을 만들어줘.
```
### 3. 다음 작업 환경 세팅하기
원하는 배너 또는 로고가 나오면 작업물/결과물 파일 속 데이터를 모두 삭제하여 다음 작업 환경을 다시 맞춥니다.

### 4. 실행 환경 요구사항
| 도구 | 용도 | 비고 |
| :--- | :--- | :--- |
| **Node.js** | `gif89a_encoder.js` 실행 | OS 무관 (외부 패키지 불필요) |
| **Windows PowerShell (`System.Drawing`)** | 픽셀 PNG 변환, GIF 프레임 검증, 모던 프레임 렌더링 | Windows 기본 내장 |
| **Chrome / Edge** *(선택)* | 모던 SVG 및 다크모드 HTML 미리보기 시트 캡처 | 정적 시안 미리보기 시 사용 |

---

## 핵심 제작 규칙

- **애니메이션은 항상 투명 배경 GIF89a** (`NETSCAPE2.0` 무한 루프, `corner(0,0) A=0`).
- **다크·라이트 모드 겸용**: 픽셀 로고는 어두운 외곽선(`#0b1220`/`#1a1b26`)과 2px 입체 그림자 적용.
- **적정 README 스케일**: 프로젝트 로고는 약 `330~615px`, 프로필 풀와이드 배너는 `1200px` 기준.
- **필수 검증**: 생성된 모든 GIF는 `verify_gif.ps1`로 전 프레임 디코딩 및 투명도 검사를 통과해야 함.
- **GitHub 업로드 권장**: 드래그 앤 드롭(`user-attachments`) 대신 저장소의 `docs/` 또는 `assets/` 폴더에 **Add file → Upload files**로 커밋 후 `<img>` 태그로 참조.

---

## 레퍼런스 아카이브 (`3. 레퍼런스/`, 총 14종)

### 프로젝트 픽셀 로고 (12종)

| 미리보기 | 프로젝트 | 파일 |
| :---: | :--- | :--- |
| <img src="3.%20레퍼런스/08_pixel_tier_badge_animated.gif" width="320" alt="GridGuard HVAC" /> | **GridGuard HVAC** | `08_pixel_tier_badge_animated.gif` |
| <img src="3.%20레퍼런스/04_algopulse_arcade_bevel_animated.gif" width="320" alt="AlgoPulse" /> | **AlgoPulse** | `04_algopulse_arcade_bevel_animated.gif` |
| <img src="3.%20레퍼런스/03_docupilot_word_ppt_ai_animated.gif" width="320" alt="DocuPilot" /> | **DocuPilot** | `03_docupilot_word_ppt_ai_animated.gif` |
| <img src="3.%20레퍼런스/03_privacyguard_arcade_bevel_animated.gif" width="320" alt="Privacy Guard AI" /> | **Privacy Guard AI** | `03_privacyguard_arcade_bevel_animated.gif` |
| <img src="3.%20레퍼런스/01_codementor_guard_badge_animated.gif" width="320" alt="Code Mentor Guard" /> | **Code Mentor Guard** | `01_codementor_guard_badge_animated.gif` |
| <img src="3.%20레퍼런스/03_visionup_stack_animated.gif" width="320" alt="Vision-UP" /> | **Vision-UP** | `03_visionup_stack_animated.gif` |
| <img src="3.%20레퍼런스/03_marketingdr_arcade_animated.gif" width="320" alt="대전 마케팅 닥터" /> | **대전 마케팅 닥터** | `03_marketingdr_arcade_animated.gif` |
| <img src="3.%20레퍼런스/02_agvoht_heatmap_bevel_animated.gif" width="320" alt="AGV/OHT 열화 예지보전 AI" /> | **AGV/OHT 열화 예지보전 AI** | `02_agvoht_heatmap_bevel_animated.gif` |
| <img src="3.%20레퍼런스/04_browser_portfolio_cv_animated.gif" width="320" alt="Academic Portfolio" /> | **Academic Portfolio** | `04_browser_portfolio_cv_animated.gif` |
| <img src="3.%20레퍼런스/02_gdgoc_portfolio_4color_animated.gif" width="320" alt="Portfolio Template" /> | **Portfolio Template (GDGoC C&C)** | `02_gdgoc_portfolio_4color_animated.gif` |
| <img src="3.%20레퍼런스/01_logostudio_arcade_gif_badge_animated.gif" width="320" alt="LogoStudio" /> | **LogoStudio** | `01_logostudio_arcade_gif_badge_animated.gif` |
| <img src="3.%20레퍼런스/01_edgetrack_21_badge_animated.gif" width="320" alt="EdgeTrack Blackjack" /> | **EdgeTrack Blackjack** | `01_edgetrack_21_badge_animated.gif` |

### 프로필 헤더 · 푸터 (M2 도쿄나이트 터미널, 2종)

| 미리보기 | 구분 | 파일 |
| :---: | :--- | :--- |
| <img src="3.%20레퍼런스/M2_modern_tokyonight_term_header_animated.gif" width="480" alt="och7905 M2 header" /> | **상단 헤더** (`1200×235`, 40프레임) — `och7905` 프로필용 | `M2_modern_tokyonight_term_header_animated.gif` |
| <img src="3.%20레퍼런스/M2_modern_tokyonight_term_footer_animated.gif" width="480" alt="och7905 M2 footer" /> | **하단 푸터** (`1200×76`, 40프레임) — `och7905` 프로필용 | `M2_modern_tokyonight_term_footer_animated.gif` |

---

## 스크립트 단독 실행 예시

```powershell
# 픽셀 SVG -> 투명 PNG 일괄 변환
powershell -ExecutionPolicy Bypass `
  -File "Skill\github-logo-studio\scripts\rasterize_pixel_pngs.ps1" `
  -InputPath "2. 결과물" `
  -OutputDir "2. 결과물" `
  -Pattern "^P[1-3]_.*\.svg$"

# 원시 RGBA/BGRA 프레임 -> 투명 GIF89a 인코딩
node "Skill\github-logo-studio\scripts\gif89a_encoder.js" `
  --dir "1. 작업물\tmp_frames" --prefix "hdr" `
  --width 1200 --height 235 --frames 40 --delay 10 `
  --bgra --dither --out "3. 레퍼런스\output_animated.gif"

# 완성 GIF 전 프레임 디코딩 및 투명도 검증
powershell -ExecutionPolicy Bypass `
  -File "Skill\github-logo-studio\scripts\verify_gif.ps1" `
  -GifPath "3. 레퍼런스\output_animated.gif" `
  -ExtractDir "1. 작업물\verify" `
  -SampleFrames "0,10,20,30"
```

---

## 라이선스

- **코드 · AI 스킬 · 문서 (`Skill/` 및 스크립트)**: [MIT License](LICENSE)를 따릅니다. 자유롭게 클론·수정·사용하여 새 프로젝트 로고 및 배너를 제작할 수 있습니다.
- **레퍼런스 아카이브 (`3. 레퍼런스/*.gif`)**: 개별 프로젝트 로고 및 개인 프로필 배너의 참고용 아카이브로, 별도 허가 없는 무단 재배포 및 재사용을 금합니다 (All Rights Reserved).

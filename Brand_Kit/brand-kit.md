# AI Sim Studio — Brand Kit (`1080×1920`, 9:16)

> **Locked Style:** *Atmospheric 2D Cutout / Shadow-Theatre Psychological Storytelling Shorts*

---

## 1. Canvas & Technical Output Standard

| Property | Locked Value |
| :--- | :--- |
| **Aspect Ratio & Resolution** | `9:16` — `1080 × 1920 px` |
| **Frame Rate** | `30 fps` (deterministic Remotion timeline) |
| **Video Codec** | H.264 (`libx264`), pixel format `yuv420p` |
| **Audio Codec** | AAC-LC, `48 kHz` stereo |
| **Target Loudness** | `-14 LUFS` integrated, true peak `≤ -1.5 dBTP` |

---

## 2. Visual Direction — 2D Cutout / Shadow-Theatre

### Character Design Rules
- **Style:** Stylized 2D/2.5D **solid illustrated cutout puppets** with layered vector/canvas geometry, crisp silhouettes, directional rim lighting, and subtle paper/charcoal depth shadows.
- **Articulation:** Separate riggable parts for **head, eyes/pupils, eyebrows, torso, upper/lower arms, and hands** to support natural breathing, eye darts, head tilts, and prop interactions.
- **Attire:** Grounded, **modern/everyday Indian clothing**—office shirts, hoodies, kurtis, shawls, windcheaters, backpacks, watches, and ID lanyards.
- **Hard Exclusions (Strictly Forbidden):**
  - **NO** stick figures or minimal line-art placeholders
  - **NO** wireframes or debug/blueprint aesthetics
  - **NO** static image slideshows
  - **NO** mythological, fantasy, or period costumes

### Environment & Parallax Architecture
Every scene is built as a **4-layer Z-depth stage** inside the 9:16 viewport:
1. **Layer 0 — Far Backdrop (`0.15×` parallax):** Night sky, distant Indian apartment blocks, haze, highway horizon, or misty trees.
2. **Layer 1 — Midground Architecture (`0.45×` parallax):** Corridor walls, train bogie windows, dhaba awning, lift doors, haveli pillars, flickering tube lights.
3. **Layer 2 — Interactive Stage (`1.00×`):** Cutout characters, key props (tea cups, ID cards, envelopes, smartphones, keypads), and floor/wall cast shadows.
4. **Layer 3 — Foreground Framing (`1.35×` parallax):** Out-of-focus doorframes, window grilles, drifting fog wisps, rain streaks, and radial edge vignette.

**Approved Indian Settings:** Late-night sleeper/3AC trains, old kiraye ka kamra, lonely highway dhabas, late-night corporate lifts, quiet college hostel corridors, ancestral havelis, empty rain-soaked ATMs, night coaching classrooms, and apartment landings.

---

## 3. Color Palette & Lighting Tokens

Lighting behaves like shadow-theatre: **90% dark negative space and cool midnight shadows, sculpted by localized warm tungsten pools and razor-sharp crimson twist accents.**

| Token | Hex | Role & Usage |
| :--- | :--- | :--- |
| `bg.charcoalDeep` | `#0B0D12` | Primary canvas void, deep shadow silhouettes, vignette edges |
| `bg.charcoalMid` | `#141821` | Cutout base fills, indoor walls, unlit surfaces |
| `env.midnightBlue` | `#0F1B2E` | Night sky gradients, cool moonlight fill, train/street ambiance |
| `env.slateBlue` | `#182A46` | Midground building/corridor silhouettes, glass reflections |
| `light.tungstenWarm` | `#FFB347` | Streetlights, corridor bulbs, doorway light spills, character rim lights |
| `light.amberDeep` | `#D97706` | Warm interior bounce light, tea-stall lanterns, phone screen glow |
| `atm.fogGrey` | `#94A3B8` | Mist layers, secondary HUD labels, subtle cutout edge separation |
| `atm.mistLight` | `#CBD5E1` | Rain highlights, distant fog gradients, glass reflections |
| `accent.crimsonTwist` | `#EF4444` | Twist reveals, danger indicators, red LEDs, active twist caption words |
| `accent.crimsonDark` | `#991B1B` | Twist vignette wash, warning flashes, blood/alert undertones |
| `ui.captionText` | `#F8FAFC` | Primary caption text (high-contrast warm off-white) |
| `ui.captionBacking` | `rgba(9, 11, 16, 0.78)` | Soft pill/shadow backing behind captions for readability |

### Lighting Rules
- Characters in dark rooms must always have a **1.5–3px warm tungsten (`#FFB347`) or cool moonlight (`#38BDF8` @ 25% opacity) rim edge** so silhouettes never vanish into `#0B0D12`.
- Reserve `accent.crimsonTwist` (`#EF4444`) **exclusively** for the psychological twist, key clue reveals, or eerie warning signals—never use red as generic decoration.

---

## 4. Typography

| Usage | Font Family | Weight & Size (at `1080×1920`) |
| :--- | :--- | :--- |
| **Devanagari Captions** | `Noto Sans Devanagari` | `800` (ExtraBold), `56–64 px`, line-height `1.22` |
| **Hinglish / Latin Captions** | `Inter` or `Poppins` | `800` (ExtraBold), `54–62 px`, uppercase or clean sentence case |
| **TopHUD Title & Location** | `Noto Sans Devanagari` / `Inter` | `600–700`, `26–30 px`, letter-spacing `0.04em` |
| **Timestamps / HUD Counters** | `JetBrains Mono` | `600`, `24–28 px` (tabular numerals) |

- **Language Consistency Rule:** Captions must match the episode's script language **exactly** (pure Devanagari Hindi OR clean Hinglish—never mix both inconsistently).

---

## 5. 9:16 Safe Zones & Layout Geometry (`1080 × 1920`)

Designed so **YouTube Shorts** and **Instagram Reels** native UI controls never obscure characters, HUD info, or captions.

```text
  0 px (0%)   ┌──────────────────────────────────────────┐
              │  TOP UNSAFE ZONE (Status bar / Title)    │  0% – 5%   (0 – 96 px)
 96 px (5%)   ├──────────────────────────────────────────┤
              │  TopHUD Band (EP tag, time, location)    │  5% – 11%  (96 – 211 px)
211 px (11%)  ├────────────────────────────────────┬─────┤
              │                                    │     │
              │  PRIMARY CHARACTER & STAGE ZONE    │  R  │
              │  (Eyes, props, parallax scenes)    │  I  │
              │                                    │  G  │
              │                                    │  H  │
1190 px (62%) ├──────┬──────────────────────┬──────┤  T  │
              │ 12%  │  LOCKED CAPTION      │ 12%  │     │
              │ PAD  │  SAFE ZONE (62–74%)  │ PAD  │  U  │  62% – 74% (1190 – 1421 px)
1421 px (74%) ├──────┴──────────────────────┴──────┤  I  │
              │  Lower atmospheric floor / vignette│     │
1498 px (78%) ├────────────────────────────────────┴─────┤
              │  BOTTOM UNSAFE ZONE (Shorts/Reels UI)    │  78% – 100% (1498 – 1920 px)
1920 px (100%)└──────────────────────────────────────────┘
```

### Exact Pixel Specifications
- **TopHUD Zone:**
  - Vertical: `y = 96 px` to `211 px` (`5%–11%` from top).
  - Horizontal: `x = 64 px` to `950 px` (keeps clear of right-side icons).
  - Keep minimal: compact pill/badge showing Episode ID (e.g., `EP 01`) + atmospheric clock/location stamp (`23:45 • LIFT 04`).
- **Locked Caption Safe Zone:**
  - Vertical: **`62%–74%` from top** (`y = 1190 px` to `1421 px`).
  - Horizontal Margins: **12% left & 12% right** (`130 px` each side → centered container width **`820 px`**, `x = 130 px` to `950 px`).
  - Text Alignment: Center-aligned, maximum **2 lines** per chunk, heavy drop-shadow (`0 4px 16px rgba(0,0,0,0.95)`) + subtle dark backing (`rgba(9,11,16,0.72)`).
  - Word Highlighting: Active spoken word highlights in `light.tungstenWarm` (`#FFB347`), switching to `accent.crimsonTwist` (`#EF4444`) during the twist/cliffhanger beat.
- **Character Framing Rule:**
  - Keep faces and key storytelling props in the **`18%–58%`** vertical band (`y = 345 px` to `1114 px`) and left of **`x = 920 px`**, ensuring captions and platform buttons never cover facial expressions.

# AI Sim Studio — Editing & Pacing Style Guide

> **Format:** 50–60s Vertical Psychological Thrillers (`130–150 words`), blending **Indian "Modern Vikram-Betaal"** moral tension with **Japanese Kishōtenketsu** pacing.

---

## 1. Narrative Beat Structure (50–60 Seconds)

Every episode follows a strict 4-act retention curve with **zero greetings or preamble** (*no "Namaste dosto", no "Aaj ki kahani"*):

| Timestamp | Act (Kishōtenketsu) | Goal | Visual & Motion Behaviour |
| :--- | :--- | :--- | :--- |
| **`0.0s – 5.0s`** | **Ki (Hook)** | Immediate pattern interrupt within 2s (strange rule, uncanny alert, or mid-action anomaly) | Instant hard cut into atmospheric scene; slow push-in (`1.00× → 1.08×`); immediate prop/HUD reveal |
| **`5.0s – 25.0s`** | **Shō (Build-up)** | Escalate claustrophobia, paranoia, and curiosity through small details | Visual state change every **`2.5–4.0s`** (eye dart, shadow pass, door crack, parallax pan, secondary cut) |
| **`25.0s – 45.0s`** | **Ten (Psychological Twist)** | Reframe the entire situation—flip who the victim/culprit is or reveal hidden human guilt | **`150–250ms`** ambient breath gap → sharp snap-zoom (`1.25×–1.42×`) + crimson lighting shift onto the clue/face |
| **`45.0s – 60.0s`** | **Ketsu (Moral Cliffhanger)** | Vikram-Betaal dilemma: leave the viewer judging the character and compelled to comment | Slow dread pull-back (`1.15× → 1.00×`) or tight eye-level hold; lingering ambient room tone; final question on screen |

---

## 2. Animation & Visual Motion Rules (Anti-Slideshow Policy)

Static frames kill retention on Shorts/Reels. Even during tense dialogue holds, the frame must feel alive:

1. **Continuous Idle Motion:**
   - Characters always have subtle chest/shoulder breathing (`±1.5%` Y-scale or `2–3 px` vertical bob at `~0.35 Hz`).
   - Natural eye blinks (`120 ms` close/open every `3.0–5.0s`) and deliberate **pupil tracking** toward doors, phones, or props before the camera cuts.
2. **Articulated Gestures:**
   - Sync head tilts, hand raises (holding phone, knocking, gripping bag), and posture slumps directly to script beats.
   - Use smooth spring/ease curves (`cubic-bezier(0.22, 1, 0.36, 1)`) for natural cutout weight—never robotic linear keyframes.
3. **4-Second Visual Change Rule:**
   - Never hold an identical camera framing and lighting state for longer than **`4.0 seconds`**.
   - Alternate between: establishing wide (`1.0×`), over-the-shoulder / medium (`1.12×`), prop insert (`1.35×`), and lighting flicker.
4. **Parallax Drift:**
   - Apply subtle sinusoidal camera drift (`±4 px` X, `±3 px` Y) across the 4 Z-layers so foreground silhouettes and fog always separate from the background.

---

## 3. Camera & Zoom Rules

| Shot Type | Scale | Duration / Easing | When to Use |
| :--- | :--- | :--- | :--- |
| **Establishing / Isolation** | `1.00×` | Slow pan or `1.00× → 1.06×` linear drift | Opening setting, hallway emptiness, final moral pull-back |
| **Tension Creeping Push** | `1.08× → 1.22×` | `1.5–3.0s`, `easeOutCubic` | While narrator builds suspicion or character approaches a door/clue |
| **Twist Snap-Zoom** | `1.25× → 1.42×` | `160–240ms`, crisp ease-out (`[0.16, 1, 0.3, 1]`) | Exact frame of the twist word or visual reveal (ID card, 3rd cup, phone screen) |
| **Impact Micro-Tremor** | `±2–4 px` offset | `180–280ms` damped decay | Door slam, train jolt, elevator sudden stop (never continuous shaky-cam) |

- **Framing Constraint:** Always keep the character's head/eyes above `y = 1114 px` (`58%`) even at `1.42×` zoom so the `62%–74%` caption band remains unobstructed.

---

## 4. Audio & SFX Timing Rules

> **HARD RULE: STRICTLY NO BACKGROUND MUSIC.**
> No synth pads, no piano notes, no horror drones, no lo-fi beats. Dread comes entirely from **narration pacing + realistic environmental ambience + surgical non-musical SFX**.

### 3-Layer Audio Mix
1. **Layer 1 — Voiceover (`0 dB` reference / `-14 LUFS`):**
   - Crisp, close-mic narration (Cartesia AI / ElevenLabs). Keep natural `200–350 ms` pauses before key reveals so tension breathes.
2. **Layer 2 — Continuous Environmental Ambience (`-26 dB` to `-22 dB` below VO):**
   - Scene-specific room tone: steady rain on tin roof, rhythmic train track clack, fluorescent tube hum, night crickets, distant highway wind, or empty corridor air.
3. **Layer 3 — Punctuated Realistic SFX (`-12 dB` to `-6 dB` below VO):**
   - Footsteps on concrete/wood, creaking door hinges, lift chime, keypad beep, paper rustle, cloth movement, muffled heartbeat (`65 → 115 BPM` escalation), and dry air-suck / twist whoosh.

### Precision SFX Timing
- **Pre-Lap (`-80 ms` to `-150 ms`):** Trigger door creaks, footsteps, or twist whooshes `80–150 ms` *before* the visual cut or reveal word so audio primes the eye.
- **The Twist Vacuum (`150–250 ms`):** Duck environmental ambience by `-8 dB` (or cut it briefly) right before the twist sentence, land a single sharp non-musical cue (air-whoosh / heavy thud / metallic click) on the reveal word, then bring in slow heartbeat or eerie silence for the moral question.
- **No Overlapping Mud:** Never stack more than **2 active point-SFX** at the exact same timestamp; pan subtle footsteps/doors slightly (`±20%` L/R) while keeping Voiceover and Heartbeat dead center.

---

## 5. Whisper Word-Timestamp & Caption Rules

1. **Exact Transcription Alignment:**
   - Generate word-level timestamps from the final voiceover audio using `faster-whisper` (`word_timestamps=True`).
   - Verify and correct every word's spelling against the episode's `script.txt` (critical for accurate Devanagari matras and Hinglish terms).
2. **Caption Chunking:**
   - Group words into **`2–4` words per cue** (maximum **`2` lines** inside the `820 px` safe box at `62%–74%` Y).
   - Break chunks at natural spoken pauses or clause boundaries—never leave a single trailing preposition or orphan punctuation alone.
3. **Word-Level Emphasis:**
   - Display the active chunk cleanly; highlight the currently spoken word (`word.start ≤ t < word.end`) in Warm Tungsten (`#FFB347`), shifting to Crimson (`#EF4444`) on twist/dilemma keywords.

# UI Overhaul & Cyberpunk Leet Onboarding Spec — 2026-07-14

## Context & Vibe
To deliver a premium, visually stunning user experience, we are overhauling the CCAI UI from a basic monospaced skeleton into a **Sleek Neo-Minimalist** interface accented with **Cyberpunk Leet-Speak** elements.

**Aesthetic Tokens:**
- **Font:** `JetBrains Mono` as the primary family.
- **Palette:** Monochrome high-contrast theme (Pure white background in light mode, volcanic ink-black in dark mode).
- **Accents:** Neon emerald green (`#16a34a` / `#22c55e`) for active states, terminal carets, and decrypter loaders.

---

## 1. Onboarding & Welcome Flow

We scaffold a stateful onboarding sequence replacing the basic redirection setup.

### State Transitions:
1.  **Splash (Intro):**
    - Renders centered typewriter typing: `"Welcome to CCAI"` -> pauses -> erases -> types `"Let's get you started"`.
    - Automatically fades out and transitions to Step 1.
2.  **Step 1: Choose Provider:**
    - Underline select input for AI Provider.
3.  **Step 2: Model Name:**
    - Underline select/text input for model ID.
4.  **Step 3: API Key:**
    - Obscure text input with suffix toggle text button `"show"`/`"hide"`.
    - Clicking next validates credentials and saves them to local storage.
5.  **Splash (Outro):**
    - Centered typewriter typing: `"That's all, Here you go."` -> pauses -> redirects to Chat/Roadmap.

---

## 2. Leet-Speak Shifter Animation (`LeetShifterText`)

A custom stateful widget `LeetShifterText` that simulates a cyberpunk decryption sequence when the system is processing API calls (evaluating interview chat, generating roadmaps, expanding nodes).

### Behaviors:
- **Timer Tick:** Ticks every `80ms`.
- **Character Decryption:** For a target text string (e.g. `CONNECTING TO API`), each character has a 30% probability of shifting to its Leet-speak equivalent:
  - `A` -> `4`
  - `E` -> `3`
  - `I` -> `1` / `|`
  - `O` -> `0`
  - `S` -> `5` / `$`
  - `T` -> `7` / `+`
- **Dynamic Phrases:** The loader cycles through sequential decryption labels while waiting for results:
  - `C0NN3C71N6 T0 H057...`
  - `4N4LYZ1N6 C4R33R DNA...`
  - `PWN1N6 5K1LL G4P5...`
  - `D3CRYP71N6 R04DM4P...`
- **Caret:** A green terminal block cursor `_` blinking at the end of the text.

---

## 3. UI Alignment & Transitions

- **Page Transitions:** Fades and slides implemented using `AnimatedSwitcher` to ensure screens swap without jank.
- **Card Fills:** Chat bubbles:
  - User: Solid card background (`#111111` in Light Mode, `#f0f0f0` in Dark Mode) with inverted text color, rounded bubble style.
  - Assistant: Plain monospaced console text prefixed with a bold green `"AI"`.
- **Dialogs & Sheet Outlines:** 1px solid outlines in volcanic colors with zero shadow profiles.

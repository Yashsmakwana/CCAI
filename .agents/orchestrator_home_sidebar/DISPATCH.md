## 2026-07-28T20:22:23Z

Implement a centralized HomeScreen with navigation to three core features, a unified slim chat history sidebar with glitch-preview tooltips, and isolated in-place chat versioning (with archiving and UI forking) for the CareerCraft AI Flutter application.

Requirements:
- R1: Central HomeScreen Navigation (HomeScreen replacing immediate redirect to InterviewScreen, three prominent navigation options: Career Path Generator, Job Hunter, Deep Research Agent).
- R2: Slim Chat History Sidebar (hidden-by-default, toggled via top-left icon across feature screens, vertical session icons, long-press blur/glitch effect + summary preview tooltip).
- R3: In-Place Versioning & Forking (update path in-place without cluttering sidebar, Fork UI button 🔀 to branch session into new isolated session with isolated LLM context).
- R4: Version Archives (localized Archive button at end of generated path + Global Archive section on HomeScreen).

Acceptance Criteria:
- App launches to HomeScreen instead of immediate redirect to InterviewScreen.
- Slim sidebar toggles correctly and displays session icons.
- Long-pressing sidebar icon triggers glitch overlay and preview tooltip.
- Forking duplicates session in Riverpod state manager and adds new icon to sidebar.
- Updating path increments version in-place without duplicating sidebar icon.
- `dart analyze` passes cleanly.

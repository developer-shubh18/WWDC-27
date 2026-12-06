# Heat Signal implementation batches

## Product direction

An offline, iPhone-first practice experience for delivery riders, street vendors and other outdoor workers. Calm teal surfaces, semantic system backgrounds, scalable text, and exposure states communicated through words and symbols. English is the first content language; Celsius and Fahrenheit are supported. The simulation is an illustrative teaching model, not a validated heat-stress calculation.

## Batch checklist

- [x] **Batch 1 — Foundation and initial design.** SwiftUI landing screen, reusable surfaces, three work scenarios, configuration form, semantic colors, scalable typography, and accessible control labels. Reviewed in source; Xcode build passed.
- [x] **Batch 2 — Interactive simulation.** Validated configuration, deterministic engine, five decisions, 30-minute progression, Swift Charts timeline with textual alternatives, completion, replay, and exit confirmation. Xcode build passed. Runtime verification is recorded below.
- [ ] **Batch 3 — Local history.** SwiftData sessions and events, explicit save failure handling, history details, deletion, persistence/relaunch checks, and schema migration strategy. Add Progress navigation when functional.
- [ ] **Batch 4 — Learning and emergency response.** Bundle source-reviewed learning content, emergency walkthrough, source links and review dates. Use local emergency-service wording suitable for different countries. Add Learn navigation when functional.
- [ ] **Batch 5 — Audio and haptics.** Core Haptics patterns, independently persisted controls, managed speech playback, interruption handling, hardware fallback and offline speech validation.
- [ ] **Batch 6 — Release validation.** Dedicated Swift Testing and XCUIAutomation targets, complete journey coverage, small/large phones, light/dark appearances, accessibility sizes, VoiceOver, contrast review, offline use, localization, app icon and final content review.

## Batch 1–2 review

- BuildProject succeeded on 6 December 2026 with no reported errors.
- Engine accepts only finite temperatures of 20–45 °C, humidity of 10–100%, and supported shift durations.
- Scores are bounded to 0–100 and explicitly labeled illustrative.
- Water pauses do not lower the score; recovery decisions do. These are teaching weights, not recommended timings or health predictions.
- Completion prevents further events; replay resets state.
- Every chart event has a textual explanation. Exposure categories use symbols and labels as well as color.
- Screens scroll and use system text styles; no essential animation or remote resource is required.
- Temperature unit preference persists using AppStorage.

## Known limits

Sessions are intentionally in memory until Batch 3. Closing a session discards it, and the app explains this before leaving an unfinished session. There is no emergency-learning scenario yet. The current design has not completed device interaction, VoiceOver, contrast, or accessibility-size validation. English content is not yet translated. Batches 1–2 are an initial implementation, not a release-ready MVP.

## Runtime verification

Passed in Xcode RunCodeSnippet: default calculation, invalid inputs (NaN and out-of-range humidity), category boundaries, score clamping, recovery and hydration effects, chronological progression, completion guard, and replay reset. These runtime assertions do not replace the dedicated test targets planned in Batch 6.

The landing screen also rendered successfully in an iPhone 18 Pro preview on iOS 27.2. This preview does not establish full device or accessibility validation.

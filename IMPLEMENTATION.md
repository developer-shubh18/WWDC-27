# Heat Signal implementation notes

## One Shift (December 2026)

One Shift turns the simulation into a written day for each job. The approved [design](docs/superpowers/specs/2026-12-29-one-shift-design.md) and [plan](docs/superpowers/plans/2026-12-29-one-shift.md) hold the reasoning.

### How it fits together

- **`Story`** holds a day's words, choices and work. Every health line must carry its source, or it does not compile.
- **`ShiftRun`** is the only place that knows the rules of a playthrough: situation, outcome, cooling down, emergency, ending.
- **`ExposureModel`** turns conditions and choices into the 0–100 teaching number.
- **`DayComparison`** replays the same day through the same model with breaks. If your day was already careful, it replays it without them.
- **`ShiftSession`** saves a finished day once, never drops an unsaved one without asking, and ignores taps in the first half second after a screen changes.
- **`SkyScene`** draws the day. It is decoration, so it is hidden from VoiceOver.

### Rules the tests hold

- Safer choices never lead to more exposure than riskier ones, at any adjustable heat and humidity.
- With warning signs, the only choices are to stop and get checked, or to carry on.
- Nobody is told to give a drink to someone who may have heat stroke.
- The longest route through any day is at most 550 words, counting everything on screen. That is about two and a half minutes of reading, plus time to choose. All three days sit within two words of the limit, so when you rewrite a story, add words in one place only if you cut them in another.
- A shift saved by the first version still opens with nothing lost.

### History

`HistorySchemaV2` adds the story version, the ending, and each choice's ID and work. All are optional, so version 1 data migrates without changes. Never edit `HistorySchemaV1`. If you change a story's choices, work or conditions, or any weight in `ExposureModel`, raise the `version` of every story it affects: older shifts then show their own chart without a comparison that no longer applies.

### Checked

In the iOS Simulator, on 30 December 2026:

- iPhone 18 Pro, iOS 27.2: all 68 unit tests passed on the final code. All nine interface tests passed during the last round of fixes; after the switch to iPhone only, four of them were run again and passed.
- iPhone 17e, iOS 27.0: an earlier build from the same day passed its unit tests, the rider's full day, and the full day at the largest text size.
- The largest text size in dark mode: a whole day from landing to ending, with Apple's accessibility audit on the situation, emergency and ending screens. The audit's contrast warning for the system's glass Close and Done buttons is ignored, because the text measures 8:1.

### Not checked yet

- A Release build, and the final code on a large iPhone
- Haptics and speech on a real iPhone. The simulator cannot play haptics.
- VoiceOver by hand, from the landing page to the ending
- A timed first play by someone who has not seen the app
- A review of the health text by a qualified person

---

The notes below describe the first version. One Shift replaced its setup form and simulation. Its Learn, Progress, settings, haptics and speech remain.

## Product direction

An offline, iPhone-first practice experience for delivery riders, street vendors and other outdoor workers. Calm teal surfaces, semantic system backgrounds, scalable text, and exposure states communicated through words and symbols. English is the first content language; Celsius and Fahrenheit are supported. The simulation is an illustrative teaching model, not a validated heat-stress calculation.

## Batch checklist

- [x] **Batch 1 — Foundation and initial design.** SwiftUI landing screen, reusable surfaces, three work scenarios, configuration form, semantic colors, scalable typography, and accessible control labels. Reviewed in source; Xcode build passed.
- [x] **Batch 2 — Interactive simulation.** Validated configuration, deterministic engine, five decisions, 30-minute progression, Swift Charts timeline with textual alternatives, completion, replay, and exit confirmation. Xcode build passed. Runtime verification is recorded below.
- [ ] **Batch 3 — Local history: implemented, validation in progress.** SwiftData sessions and cascading events; automatic completion saves; retry without duplicates; explicit unsaved-session discard; Progress list/details; confirmed deletion; schema v1 and migration-plan baseline. Persistence tests added.
- [x] **Batch 4 — Learning and emergency response: implemented and source reviewed.** Offline water/rest/warning-sign cards, emergency steps visible together, local emergency-service wording, sources and review date, and persisted reviewed status. Clinical/content-owner review remains a release gate.
- [ ] **Batch 5 — Audio and haptics: implemented, device validation pending.** Core Haptics patterns, independent persistent settings, on-demand and decision speech, stop controls, background/interruption cleanup, hardware fallback and text alternatives. Actual haptics and offline voice availability still require device checks.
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

Completed sessions now save to SwiftData. Unfinished sessions remain in memory; leaving requires confirmation. Failed saves expose retry and explicit discard choices. English content is not yet translated. Device interaction, VoiceOver, contrast, accessibility-size validation, and offline system-voice verification remain release gates. The app is not release-ready yet.

## Landing page and app navigation

A dedicated welcome page now opens the app, with a native sun/bicycle illustration, clear educational context, and direct routes to simulation and learning. Simulate, Learn and Progress tabs keep the three main journeys separate. Welcome and Settings remain accessible from the app shell. System backgrounds, text styles, scrolling layouts, text alternatives and color-independent status labels are used throughout.

## Persistence and migration policy

`HistorySchemaV1` is the frozen initial schema, with a versioned migration plan. Future changes must add a new schema version and a migration stage, plus fixture tests for the prior store; do not edit the v1 schema after release. History remains local with CloudKit disabled. No destructive reset or silent in-memory fallback is used if the store cannot open. Preferences use AppStorage independently of history.

## Learning sources

Content checked on 6 December 2026 against [CDC/NIOSH heat-related illnesses](https://www.cdc.gov/niosh/heat-stress/about/illnesses.html) and [OSHA water, rest and shade](https://www.osha.gov/heat-exposure/water-rest-shade). All learning text ships in the app; external source links need connectivity. This is a source check, not a clinical endorsement.

## Batch 3–5 verification

- App, Swift Testing bundle and XCUIAutomation bundle compile successfully.
- Swift Testing target `HeatSignalTests` adds six checks covering engine validation, score boundaries, completion/replay, save retry/cascade deletion, reopening a disk store, and feedback preferences/pattern selection.
- `HeatSignalUITests` adds the landing → simulation → saved history → relaunch → learning journey. It launches the app by its bundle identifier. Install the app before running this separate UI-test scheme.
- Test schemes are separate from the app scheme. Unit tests use the current Debug app library as their bundle loader; Release-test configuration is not established.
- Simulator interaction was attempted using the device-interaction skill. Xcode twice returned “The device simulator cannot be connected. Make sure the simulator is available and booted.” The session was closed; no tap-through verification is claimed.
- Unit-test execution did not return a result and the waiting operation was terminated. No runtime test passes are claimed for these batches. The initial unit-test link failure was corrected by pointing its bundle loader at Xcode’s Debug app library; subsequent compilation succeeded.
- The landing-page preview attempt timed out in PreviewsFoundationHost. Its visual layout is therefore still awaiting simulator/device verification.
- The active scheme was restored to `HeatSignal`.

## Runtime verification

### Batch 5–6 follow-up — 7 December 2026

- Batch 5: connected cues to initial simulation entry and replay, alongside existing decision and emergency-learning alerts. Added descriptions of all four pulse patterns, four Settings samples, a Stop feedback control, and visible unsupported-hardware/error messaging. Haptic output is injectable for integration checks; engine callbacks use generation tokens so callbacks from replaced engines cannot clear current playback. Stopping discards the engine; the next explicit cue recreates it without replaying stale alerts.
- Batch 6: added a Swift Testing integration check for simulation/emergency routing, preference gating, stop, failure messaging and recovery. Added an XCUIAutomation Settings journey for preference persistence and sample-button enablement. Seven unit tests are now discovered by the app scheme; UI tests remain in the separate HeatSignalUITests scheme.
- Validation: the app, unit-test build and UI-test build all succeeded on the iPhone 18 Pro destination. Build the app before the unit-test bundle, which currently depends on its built module/library.
- Execution remains unverified: the unit-test tool returned no result after several minutes; its waiting operation was terminated. A focused RunCodeSnippet attempt timed out after 60 seconds. The UI execution request was rejected because Xcode still reported a test run in progress. Terminating the tool wait did not cancel that Xcode run. No runtime passes are claimed. The active scheme was restored to HeatSignal.
- Batch 6 remains open: finish runtime journeys, small/large-device and light/dark checks, accessibility-size and VoiceOver checks, contrast review, offline speech checks, localization, app icon and final content review.

Physical-device feedback acceptance checks:

1. In Settings, enable Haptic cues and try each sample: one gentle pulse, two pulses, three pulses and four emergency-learning pulses. Confirm the text describes the selected cue.
2. Disable Haptic cues; samples must be disabled and simulation/emergency navigation must remain silent. Reopen Settings and verify the preference persists. Audio remains independently controlled.
3. Start a shift, make decisions, complete and replay it; confirm cues match the displayed category. Open Emergency response and confirm its distinct four-pulse cue.
4. Stop feedback, leave the screen, background the app and interrupt audio. Confirm playback stops and a later explicit action can play a fresh cue without replaying an old alert.
5. On unsupported hardware, confirm the visible fallback and all learning/simulation text remain usable. With networking disabled, verify the installed English voice or its visible fallback.

Passed in Xcode RunCodeSnippet: default calculation, invalid inputs (NaN and out-of-range humidity), category boundaries, score clamping, recovery and hydration effects, chronological progression, completion guard, and replay reset. These runtime assertions do not replace the dedicated test targets planned in Batch 6.

The landing screen also rendered successfully in an iPhone 18 Pro preview on iOS 27.2. This preview does not establish full device or accessibility validation.

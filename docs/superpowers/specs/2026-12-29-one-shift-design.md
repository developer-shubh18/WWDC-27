# One Shift: design

**Status:** approved 29 December 2026 · **Date:** 29 December 2026 · **For:** Swift Student Challenge 2027 (8–28 February 2027)

Items marked **(call)** were chosen while writing this and can be changed. Everything else was agreed in conversation or is already true of the app.

## 1. Intent

Heat Signal teaches heat safety to people who work outdoors. Today it does so with a configurable simulator: pick a job, set sliders, press one of five fixed buttons four times. The three jobs play identically, so the app explains heat but never shows why people keep working in it.

One Shift makes each job a short story with its own day. The player faces timed situations where the safe choice usually costs orders, sales or progress. Near the end a co-worker shows signs of heat stroke and the player carries out the emergency steps. The ending compares their day with another version of the same day.

**Reading of the audience (call, stated to the author and not corrected):** people who work through dangerous heat because stopping costs them money, and who rarely get safety training.

### Goals

1. Each job feels like a different day, with its own pressures and choices.
2. A first-time player finishes one job, landing screen to ending, within three minutes. This is Apple's published guideline, so words and situations give way before it does.
3. The player leaves knowing three things: recovery matters before you feel ill, what the warning signs look like, and what to do first in an emergency.
4. Every health statement traces to a named CDC or OSHA page.
5. It works offline, with VoiceOver, at the largest text sizes, with Reduce Motion, and without haptics or sound.

### Non-goals

- Live weather, location, HealthKit, accounts, networking, or AI-generated content.
- A validated heat-stress calculation.
- Watch, Mac or Vision versions; languages other than English.

### Anti-goals

The app has failed, even if it works, if it:

- scolds people for needing the money, or pretends safe choices are free;
- lets a player feel ill with heat-exhaustion signs, rest briefly and return to work as if that were advice;
- suggests that finishing a shift means a real shift is safe.

## 2. Approaches considered

| Approach | Trade-off |
|---|---|
| **One Shift (picked by the author)**: a story-driven day per job, with a sky that changes through the day | Most writing; every health line needs a source |
| **Feel the Heat**: a nearly wordless scene told through visuals, sound and haptics | Striking, but depends on hardware judges may not use, and teaches less |
| **Polish only**: fix defects, tidy screens, write the README | Quick and safe, but the jobs still play the same |

One Shift fixes the biggest weakness, creativity, and borrows the changing sky from Feel the Heat.

## 3. The experience

```
Landing → Choose a job → Job intro → 4 situations → Emergency → Ending → Learn / Replay
                              └ Adjust conditions (optional)
```

### 3.1 Job intro (replaces the setup form)

Two sentences about the day, the peak temperature, and a **Start the shift** button. **Adjust conditions** opens a small sheet: peak temperature (32–44 °C), humidity (20–90%) and Fahrenheit.

**(call)** Direct sun, heavy clothing, activity and shift length are no longer adjustable. Each job fixes them, so the settings can never contradict the story. Every story runs from 10:00 to 3:45.

| Job | Peak | Humidity | Sun | Heavy clothing | Effort |
|---|---|---|---|---|---|
| Delivery rider | 38 °C | 50% | Yes | No | Moderate |
| Street vendor | 36 °C | 65% | Yes | No | Light |
| Outdoor crew | 37 °C | 45% | Yes | Yes | Strenuous |

### 3.2 A situation

```
┌─────────────────────────────────┐
│   (sky and scene for 12:30 PM)  │
│   12:30 PM · 38 °C              │
├─────────────────────────────────┤
│ ☀ Elevated exposure   Orders 5  │
│                                 │
│ The app pings: three deliveries │
│ in an hour pays a bonus. It is  │
│ the hottest stretch of the day. │
│                                 │
│ [ Take all three             ]  │
│ [ Take one, then rest        ]  │
│ [ Skip it                    ]  │
└─────────────────────────────────┘
```

After a choice, the same card shows what happened, what it did to work and exposure, and one line on why, then **Continue**. Choices never show their effect in advance.

**Word budget (call).** Situation text is at most 25 words, a choice at most 7, and an outcome with its reason at most 30. The longest route from landing to ending is at most 550 words, about 2 minutes 20 seconds of reading, which leaves time to decide. A test enforces it.

### 3.3 The three stories (draft content for the author to rewrite)

Co-worker names are placeholders. The city is never named. **(call)** Each choice has one kind, which drives the model and the comparison:

- **P** push: keep working through it
- **W** water: drink and carry on
- **B** breaks: keep working, with rest, shade, help or a gentler pace
- **S** stop: give up that piece of work

| Time | Delivery rider (orders) | Street vendor (sales) | Outdoor crew (loads) |
|---|---|---|---|
| 10:00 | Orders are waiting and your bottle is half empty. *Ride now* (P) / *Fill up and wet a towel first* (B) | Two pitches are free. *Sunny gate, more customers* (P) / *Shaded side, fewer customers* (B) | First day back after two weeks away, and you are given a full load. *Take the full load* (P) / *Ask to build up gradually* (B) |
| 12:30 | A bonus for three deliveries in the hottest hour. *Take all three* (P) / *Take one, then rest in shade* (B) / *Skip it* (S) | The lunch rush, beside a hot griddle, and your water is gone. *Work straight through* (P) / *Ask Meena to cover while you cool off* (B) / *Close for the rush* (S) | Break time, but the crew works on in thick vests. *Work on with them* (P) / *Drink and carry on* (W) / *Take the break and invite them* (B) |
| 2:00 | **Body check** (3.4) | **Body check** | **Body check** |
| 3:00 | One long delivery left, with no shade on the route. *Take it now* (P) / *Go later, with a shaded stop* (B) / *Hand it over* (S) | Stock is left and the school crowd is coming. *Stay in the sun* (P) / *Move to shade, sell less* (B) / *Pack up* (S) | The truck arrives late. *Unload it all now* (P) / *Unload in short turns with Daniel* (B) / *Ask to finish in the morning* (S) |
| 3:45 | **Emergency:** Arjun, a fellow rider | **Emergency:** Meena, at the next stall | **Emergency:** Daniel, on your crew |

### 3.4 Body check: the choices so far catch up with you

At 2:00 the text depends on the exposure category.

| Category | What the player reads | Choices |
|---|---|---|
| Lower | You are warm but comfortable. | *Work on* (P) / *Short break, then carry on* (B) |
| Elevated | The heat is getting uncomfortable. You keep looking for shade. | *Push on* (P) / *Drink and carry on* (W) / *Cool off, then carry on* (B) |
| High | Headache, nausea, dizziness. | *Stop work and get checked* / *Carry on* |

**Rules for High.** These are signs of heat exhaustion, and the guidance is to stop and be medically evaluated.

- The High version replaces the normal situation at 2:00 **and** at 3:00, whenever the player is High on arrival. It offers only those two choices. A short rest followed by more work is never on offer to someone with these signs.
- **Stopping** ends paid work for the day. The outcome says a co-worker goes with you and you are seen by a health worker. If this happens at 2:00, 3:00 becomes a no-choice "cooling down, someone with you" event.
- **Carrying on** adds work, and the outcome says plainly that these signs mean stop.
- Every sign on the CDC lists (headache, nausea, dizziness, weakness, tiredness, heavy sweating, thirst, irritability, cramps, fainting, confusion) stays out of the Lower and Elevated text, so the story never contradicts the Learn tab.

### 3.5 Emergency

The co-worker gives odd answers, slurs words and does not know where they are. Three quick steps, never scored, with no way to fail:

1. **What first?** *Call emergency services* / let them lie down for a while / give them a drink
2. **Help is coming. What now?** *Move to shade, take off outer clothing, cool with cold wet cloths and air* / wait for the ambulance / walk them to a clinic
3. **They are cooler and still confused.** *Stay until help takes over* / go and find the boss / get back to work

A wrong pick explains why and asks again. The scene is identical however the day went, except for one opening line: a player who stopped to get checked reads "A few days later…", so nobody is pulled out of care to help. The text never links the player's choices to the co-worker's illness. The four-pulse emergency cue plays once at the start. "If this is happening now, call your local emergency number" stays visible throughout.

### 3.6 Ending

There are three endings. None predicts what would have happened to the player.

| Ending | When | Message |
|---|---|---|
| Finished | Never carried on with warning signs | *"6 orders, and you made room to recover"*, or a note of when exposure was High |
| Stopped | Chose to stop and get checked | Stopping was the right call, and it cost real work. Both are said. |
| Carried on | Worked on with warning signs and never stopped | *"8 orders. You also worked through signs of heat exhaustion. In real life, that is the moment to stop and get medical help."* |

Every ending then shows:

- One chart with two lines: the player's day and the **same day with breaks** (every B choice). If the player's average exposure is already within 5 points of that, the second line is the **same day without breaks** (every P choice, carrying on throughout). A text summary says the same thing.
- The honest cost: *"The breaks would have cost two orders."* If they would have cost nothing, or gained some, it says that instead.
- **Signs to notice**, a card of at most 25 words. Careful players never see the High body check, so this is where everyone meets the warning signs.
- **Try the day again**, **Try another job** and **Learn the warning signs**.
- The existing "Practice, not prediction" note.

### 3.7 The living sky

A drawn scene behind the top of each situation: sky colour, sun position, haze and a simple foreground for each job. The clock moves the sun and colour; exposure thickens the haze and adds a slow shimmer.

- Drawn with SwiftUI `Canvas`, `TimelineView` and gradients. **No Metal shaders**: they need an optional Xcode download, and a judge's Mac without it could not build the app.
- With Reduce Motion, Low Power Mode or the app in the background, it is a still picture that changes only between situations.
- Text always sits on a solid surface, never on the sky. The scene is hidden from VoiceOver because the clock, temperature and category are already text.

### 3.8 Sound and touch

Existing cues stay: one, two or three pulses by category, four for the emergency. **(call)** They now play when the category *changes*, not after every choice. Spoken guidance stays off by default; when on, it reads each situation and outcome. Changing screens stops it.

## 4. Fixes to what exists

1. **Hidden navigation.** The Welcome/Settings bar covers the Back button and titles. Remove it; put a Settings button in each tab's toolbar and "Show welcome screen" inside Settings. **(call)**
2. **Repeated introductions.** The landing page and the Simulate tab both open with a hero message. Keep the landing; the tab starts at "Choose your workday". **(call)**
3. **Failing UI test.** It taps Progress while the shift cover is still closing. Wait for the cover to go first.
4. **Missing source.** "Do not give drinks" is right but is not on the pages the app cites. Add the CDC sheet that says it.
5. **Minimum iOS version is 27.2.** Apple accepts Xcode 27 or later, and an early Xcode 27 may have no 27.2 simulator. Lower it to 27.0 and test on the installed 27.0 simulator.
6. **Uncommitted project changes** (test-target dependencies and a shared scheme) are correct and needed. Keep them.

## 5. How it works

SwiftUI, SwiftData, Swift Charts, Core Haptics and AVFAudio, no third-party code, as now. The story logic imports no SwiftUI.

| Part | Job |
|---|---|
| `Story`, `Situation`, `Choice` | Plain value types describing a day. Each health line carries a `Source`. |
| `StoryLibrary` | The three stories, one file per job, so the author can edit words without touching logic. Swift rather than JSON, so text is localizable and mistakes fail at compile time. **(call)** |
| `ExposureModel` | Pure function: exposure, conditions, clock time and choice in; exposure out. Replaces `nextScore` and `WorkDecision`. Category thresholds (35 and 65) stay. |
| `ShiftRun` | State of one playthrough: situation → outcome → next → emergency → ending. Replaces `SimulationViewModel`; `SimulationSession` keeps its save and retry role. |
| `DayComparison` | Replays a fixed set of choices through the same model to get the second line. |
| `SkyScene` | Draws the scene from clock time, exposure and job. |

### 5.1 Exposure rules

Exposure stays an illustrative 0–100 value, never a clinical one. Temperature follows a fixed curve that peaks between 12:30 and 3:00 at the chosen value and starts about 8 °C lower at 10:00. A choice affects only the stretch until the next situation, so the vendor's pitch is not tracked all day. The exact weights are left to the builder, but tests must prove:

- hotter, more humid, direct sun, heavier clothing and harder effort never lower exposure for the same choices;
- from the same point, exposure after P is at least that after W, then B, then S;
- water alone never lowers exposure;
- at each job's default conditions, always P reaches High by the 2:00 body check, and always B never reaches High;
- within the adjustable range, nobody is High before making the 12:30 choice;
- the player's line and the comparison line use the same function;
- results are identical every time: no randomness.

In extreme conditions even careful choices may reach High. That is honest, and the ending says so.

### 5.2 Work count

Each choice adds 0–3 orders, sales or loads. From the same point, P earns at least as much as W, then B, then S. For every job, the all-B day finishes with less work than the all-P day, but more than half as much. Money amounts are never shown. **(call)**

### 5.3 Saved history

The project's own rule is never to edit the v1 schema. Add `HistorySchemaV2` with a lightweight migration:

- session: optional story version and optional ending (finished, stopped or carried on);
- event: optional choice ID and optional work count.

Old shifts still open, with today's plain chart and no comparison. New shifts show the comparison, recalculated from the saved choices; if the story version no longer matches, only the player's line appears. The save check accepts the old 30-minute pattern and the new story times (0, 150, 240, 300 and 345 minutes after 10:00). A test opens a real v1 store and confirms nothing is lost. The emergency is saved as completed, never as a score.

### 5.4 When things go wrong

Existing behaviour stays: a failed save offers retry or explicit discard, and Learn opens even if history cannot. If haptics or a voice is missing, the text carries everything. Leaving mid-shift asks first.

## 6. Health content and sources

| Used for | Source |
|---|---|
| Warning signs; first aid; heat exhaustion needs medical evaluation; stay with the person | [CDC/NIOSH illnesses](https://www.cdc.gov/niosh/heat-stress/about/illnesses.html) |
| Drink regularly; longer breaks as heat, humidity, sun and clothing increase; build up over 7–14 days, including returning workers; buddy system | [CDC/NIOSH recommendations](https://www.cdc.gov/niosh/heat-stress/recommendations/) |
| Don't rely on thirst; shade; more frequent breaks | [OSHA water, rest, shade](https://www.osha.gov/heat-exposure/water-rest-shade) |
| Cool first and fast; never leave them alone | [OSHA first aid](https://www.osha.gov/heat-exposure/illness-first-aid) |
| New and returning workers are at higher risk | [OSHA new workers](https://www.osha.gov/heat-exposure/protecting-new-workers) |
| No drinks in heat stroke | [CDC sheet](https://www.cdc.gov/extreme-heat/media/pdf/Heat_Related_Illness.pdf) (opened and confirmed 29 December 2026) |

Rules: paraphrase, never copy. Say "local emergency number", not 911. A test fails if any health line has no source. This is a source check, not a clinical review, and the app says so.

## 7. Testing and acceptance

- **Unit tests:** every rule in 5.1 and 5.2, all paths through each story, the High rules at 2:00 and 3:00, the three endings, migration, save checks, word limits and sources.
- **UI tests:** one full job from landing to saved history, the emergency's wrong-pick path, large text in dark mode with an accessibility audit, and Back reachable from the job intro.
- **By eye:** every screen on a small and a large iPhone, light and dark, largest text, Reduce Motion.
- **Timed:** an unhurried first playthrough within three minutes, checked once the rider's day is complete and before the other stories are written. If it runs over, cut words first, then the 3:00 situation.
- **Only the author can do:** feel the haptics and hear the speech on a real iPhone, and play it with one or two people who don't know the app.

This Mac has 8 GB of memory, so run one simulator at a time.

## 8. README and disclosure

**`README.md`:** what it is and why, screenshots, how a shift plays, how it is built, how to run and test it, how exposure works and what it is not, sources, accessibility, privacy, AI disclosure and credits. The story behind the app is left as a clearly marked space for the author.

**`docs/AI-ASSISTANCE.md`:** a plain log of what AI helped with and what the author decided or wrote, for Apple's disclosure requirement.

**Authorship.** Apple requires the app to be the author's own work, allows AI to assist with specific tasks, and requires essays written by the author. So the author rewrites the draft stories in their own words, reads and can explain each change, and writes the essays.

## 9. Order of work

1. Fixes in section 4, so the base is sound and all tests pass
2. Exposure model and story types
3. The rider's story, playable end to end
4. Emergency and ending, then the timing check
5. History v2
6. The vendor and outdoor stories
7. The living sky
8. Accessibility, timing and polish
9. README and disclosure log

If time runs short, step 7 can shrink to still pictures. The three stories cannot be cut.

## 10. Left to the builder

Exact weights within the tested rules, final layout and spacing, scene artwork, file names, animation timing, and draft wording within the limits above.

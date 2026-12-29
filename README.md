# Heat Signal

Live a hot working day. Practice the choices that keep people safe.

Heat Signal is an offline iPhone app about working through dangerous heat. You play one shift as a delivery rider, a street vendor or an outdoor worker. Safe choices usually cost you orders, sales or loads, because in real life they often do. Near the end, a co-worker shows signs of heat stroke, and you carry out the emergency steps yourself.

| Choose a day | Make the call | Act in an emergency | See what it cost |
|---|---|---|---|
| ![Landing screen with a rider under a hot sky](docs/images/landing.png) | ![A situation with three choices](docs/images/situation.png) | ![The emergency questions](docs/images/emergency.png) | ![The ending, with a chart of two versions of the day](docs/images/ending.png) |

## Why I made it

<!-- Author: write this in your own words. Who or what made you choose this problem? -->

_To be written by the author._

## How a shift plays

1. **Pick a job.** Each one has its own day, co-worker and pressures.
2. **Face four situations** between 10:00 and 3:00. Each choice changes your work and your exposure.
3. **Notice your body.** The 2:00 check depends on what you did before it. If warning signs appear, the only choices are to stop and get checked, or to carry on and be told plainly why that is wrong.
4. **Handle the emergency** at 3:45. A wrong answer explains itself and lets you try again. Nothing is scored.
5. **Compare two versions of the day.** The ending charts your shift against the same shift with breaks, and says honestly what the breaks would have cost.

A day is written to take under three minutes.

## Features

- Three written days, each with choices that change what happens next
- A sky that warms and shimmers as exposure rises, and holds still with Reduce Motion or Low Power Mode
- Haptic patterns and optional spoken guidance, always matched by text
- A Learn section with warning signs and first aid
- A private history of finished shifts
- Celsius or Fahrenheit, and adjustable heat and humidity

## Run it

You need Xcode 27 or later. The app runs on iOS 27.0 or later, with no packages to install and no account.

1. Open `HeatSignal.xcodeproj`.
2. Choose an iPhone simulator.
3. Press Run.

To run it on your own device, choose your team under **Signing & Capabilities** first.

## Test it

```bash
Tools/test.sh all
```

Use `unit` or `ui` to run one kind. By default the script uses an iPhone 17e simulator on iOS 27.3. To use another one:

```bash
HEATSIGNAL_DESTINATION='platform=iOS Simulator,name=iPhone 18 Pro' Tools/test.sh unit
```

The tests also guard the writing. They fail if a day runs over 550 words, if a safer choice ever leads to more exposure than a riskier one, or if a quick rest is offered to someone with warning signs. A health line without a source does not compile.

## How it is built

SwiftUI, SwiftData, Swift Charts, Core Haptics and AVFoundation, all from Apple. There is no third-party code.

| Folder | What is in it |
|---|---|
| `HeatSignal/Story` | The three days, the exposure model and the rules of a playthrough. No interface code. |
| `HeatSignal/Shift` | The screens of a shift |
| `HeatSignal/Sky` | The changing sky, drawn with `Canvas` |
| `HeatSignal` | App shell, Learn, Progress, settings, sound, haptics and storage |

To rewrite a story, edit `RiderStory.swift`, `VendorStory.swift` or `OutdoorStory.swift`, then run the unit tests.

Saved history has a versioned schema. Shifts saved by the first version still open, and a test checks this.

## What the exposure number is, and is not

The number is a teaching aid. It rises with temperature, humidity, sun, effort and heavy clothing, and falls with rest. Its weights were chosen so that safer choices always lead to lower exposure in the story. It is **not** a heat index, a medical measurement or a prediction, and it must never be used to decide whether real work is safe.

## Health sources

- [CDC / NIOSH: Heat-related illnesses](https://www.cdc.gov/niosh/heat-stress/about/illnesses.html)
- [CDC / NIOSH: Workplace recommendations](https://www.cdc.gov/niosh/heat-stress/recommendations/)
- [OSHA: Water, rest and shade](https://www.osha.gov/heat-exposure/water-rest-shade)

The full list is in the app under Learn, and in `HealthSource.swift`. The text was checked against these pages in December 2026. No health professional has reviewed it.

**If someone may have heat stroke, call your local emergency number.**

## Accessibility

- Every state is given in words and a symbol, never by color alone
- Text scales to the largest accessibility size. Chart labels stop growing sooner, and a summary below the chart gives the same facts at full size.
- The chart has a spoken summary, and the sky is hidden from VoiceOver because the same facts are in text
- VoiceOver focus moves to each new situation, outcome and reply
- The advice to call for emergency help stays on screen for the whole emergency
- A quick double tap cannot skip a screen or make an unread choice

## Privacy

Heat Signal makes no network requests and collects nothing. History stays on the device. Source links open in the browser only when you tap them.

## Use of AI

AI helped with parts of this project. [docs/AI-ASSISTANCE.md](docs/AI-ASSISTANCE.md) lists what it did and what the author decided.

## Credits

Icons are Apple's SF Symbols. Everything else in the scenes is drawn in code.

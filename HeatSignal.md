# Heat Signal
## Complete Development & Technical Architecture Document

**Project category:** Public Health · Environmental Safety · Education  
**Primary platform:** iOS  
**Development language:** Swift  
**UI framework:** SwiftUI  
**Architecture:** MVVM with feature-oriented modules  
**Persistence:** SwiftData  
**Minimum network dependency:** None  
**Development model:** Individual / Solo developer  
**Competition:** WWDC Swift Student Challenge 2027

---

# 1. Project Overview

## 1.1 Vision Statement

Heat Signal is an interactive, offline-first heat-safety companion designed to help outdoor workers, delivery personnel, construction workers, street vendors and other people exposed to high temperatures understand the dangers of prolonged heat exposure. It transforms heat-safety education from passive information into an interactive experience where users simulate a working day, observe how environmental heat, humidity and physical exertion influence heat exposure, make decisions about hydration and recovery, and learn to recognize warning signs of heat-related illness. Through accessible visualizations, contextual audio guidance and custom haptic feedback, Heat Signal makes important safety knowledge easier to understand and remember, especially for people who may not have access to formal workplace safety training.

## 1.2 Core Problem

Heat-related illness is a significant occupational and public-health concern.

People working outdoors may face a combination of:

- High ambient temperature.
- High humidity.
- Direct sunlight and radiant heat.
- Prolonged physical exertion.
- Inadequate recovery periods.
- Insufficient access to drinking water and shade.
- Limited awareness of early heat-illness symptoms.

The problem is not simply that people lack weather information.

It is that many people do not understand how multiple exposure factors combine, why recovery breaks matter, when to stop working, or how to respond when someone develops symptoms.

Existing weather applications primarily communicate environmental conditions. They do not necessarily teach workers how to recognize heat-related danger or practice appropriate decisions.

Heat Signal addresses this educational gap through a controlled, interactive simulation.

### Problem statement

> People exposed to extreme heat need an accessible way to understand heat exposure, recognize warning signs and practice safer decisions before facing a real heat-related emergency.

## 1.3 Target Audience

| Audience | Problem | Value provided |
|---|---|---|
| Construction workers | Prolonged outdoor physical activity | Understand exposure and recovery |
| Delivery workers | Extended outdoor movement | Learn heat-safety decisions |
| Street vendors | Long periods in direct sunlight | Recognize unsafe exposure patterns |
| Agricultural workers | Physically demanding work in hot conditions | Understand prevention practices |
| Outdoor maintenance workers | Repeated exposure to environmental heat | Learn early warning signs |
| Students and educators | Limited practical heat-safety education | Interactive educational simulation |

The first version should prioritize outdoor workers rather than attempting to serve every possible heat-exposure scenario.

## 1.4 Target Platforms

| Platform | Scope | Priority |
|---|---|---|
| iOS / iPhone | Complete interactive application | Primary |
| watchOS | Future companion for optional haptic experiences | Stretch |
| macOS | Development and testing environment | Not a submission target |
| visionOS | Future immersive safety-training experience | Out of scope |

The submission should be a complete iOS application. Do not build multiple platform targets simply to demonstrate cross-platform knowledge.

## 1.5 Submission Narrative Hook

The strongest narrative is:

> A person working under extreme heat does not always recognize how dangerous the situation is becoming. Heat Signal lets people experience those decisions in a safe simulation, understand the consequences of ignoring warning signs and learn when to rest, cool down and seek help.

The differentiating element is the combination of:

1. An interactive environmental-exposure simulation.
2. A decision-based workday experience.
3. A visual heat-risk timeline.
4. Haptic and audio safety cues.
5. An emergency-response learning experience.

The application should demonstrate how Apple technologies can make essential public-health education more accessible.

---

# 2. Feature Specification

## 2.1 Core Features — MVP Scope

The MVP should contain five principal features.

### Feature 1: Heat Exposure Simulation

**Purpose:** Help users understand how different exposure conditions influence heat-safety scenarios.

Users begin a simulated workday and select environmental and activity conditions.

Inputs:

- Temperature scenario.
- Humidity scenario.
- Work intensity.
- Sun exposure.
- Clothing or protective-equipment context.
- Work duration.

The application processes these inputs through a deterministic, locally available scenario engine.

The simulation displays:

- Current educational risk category.
- Exposure progression.
- Contributing environmental factors.
- Suggested preventive action.
- Explanation of why the scenario changed.

Important: This is an educational model, not a real-time medical risk assessment or a validated occupational heat-stress calculation.

### Feature 2: Workday Decision Simulation

**Purpose:** Demonstrate how user decisions affect a simulated workday.

The user encounters situations such as:

- Continuing work without a recovery break.
- Taking a break in a shaded area.
- Drinking water.
- Increasing physical activity.
- Moving into a cooler environment.

Each decision changes the scenario's progression according to a predefined educational ruleset.

The interface should explain the reasoning behind each outcome.

Example:

**Situation:** The simulated worker has continued strenuous activity during a high-heat scenario.

Available decisions:

- Continue working.
- Take a recovery break.
- Move to a shaded area.

The application explains why recovery and reduced exposure matter.

Do not present simulated outcomes as predictions of what will happen to an actual person's body.

### Feature 3: Heat Risk Timeline

**Purpose:** Make changing exposure conditions understandable.

Display a timeline showing:

- Environmental scenario changes.
- Work intensity changes.
- User decisions.
- Recovery periods.
- Changes in the educational risk category.

Use Swift Charts for the primary visualization.

The timeline should include both visual and textual explanations.

For example:

| Simulated time | Event | Scenario status |
|---|---|---|
| 09:00 | Work begins | Lower exposure |
| 10:00 | Higher activity intensity | Exposure increases |
| 11:00 | No recovery break | Elevated scenario |
| 11:30 | Shade and recovery | Recovery action |
| 12:00 | Work resumes | Scenario recalculated |

The values above are illustrative demonstration data, not medical thresholds.

### Feature 4: Haptic and Audio Safety Guidance

**Purpose:** Make safety information accessible through multiple sensory channels.

Use Core Haptics for custom feedback.

Suggested patterns:

| Scenario | Feedback |
|---|---|
| Lower educational risk | One subtle confirmation pulse |
| Elevated scenario | Two distinct short pulses |
| High-risk scenario | Stronger repeated pattern |
| Emergency-learning scenario | Distinct urgent pattern |

Audio guidance should explain the meaning of each signal.

Users must be able to disable haptics and audio independently.

Haptic patterns must never be the only way an important warning is communicated.

### Feature 5: Emergency Response Walkthrough

**Purpose:** Teach users what to do when someone develops signs of heat-related illness.

The walkthrough should be based on locally bundled, reviewed educational content.

Topics:

- Recognizing heat exhaustion symptoms.
- Recognizing possible heat-stroke emergencies.
- Moving a person to a cooler or shaded area.
- Cooling the person.
- Calling local emergency services when emergency signs are present.
- Staying with the affected person until help arrives.

For emergency scenarios involving confusion, seizures or loss of consciousness, the content must clearly emphasize immediate emergency assistance and cooling.

The application must not encourage giving oral fluids to an unconscious person.

Content must be reviewed against authoritative guidance before release.

## 2.2 Stretch Features

Only implement these after the MVP is complete.

| Feature | Technology | Priority |
|---|---|---|
| Additional localized learning content | Swift localization | High |
| Interactive heat-safety quizzes | SwiftUI | High |
| Personalized educational scenarios | Foundation Models | Medium |
| On-device educational classification | Core ML | Low |
| Historical learning progress | SwiftData | Medium |
| Optional motion context | Core Motion | Low |
| Watch companion | watchOS / Core Haptics | Low |

### Foundation Models opportunity

Foundation Models can optionally explain predefined educational content in simpler language.

For example:

Input: A technical explanation of humidity and heat exposure.

Output: A shorter explanation suitable for a first-time learner.

However:

- Generated content must be constrained to approved source material.
- It must never generate personalized medical advice.
- It must never calculate the application's core risk category.
- It must not be required for the application to function.

If the model is unavailable, the application should use prewritten explanations.

## 2.3 Out of Scope

Do not build these features for the initial submission:

1. Real-time medical diagnosis.
2. Prediction of heat stroke or other medical conditions.
3. Claims of measuring body temperature using the iPhone.
4. Claims of measuring ambient temperature using an ordinary iPhone.
5. Mandatory cloud-based weather retrieval.
6. Live worker tracking.
7. Employer monitoring dashboards.
8. Social networking.
9. Complex backend authentication.
10. Multi-user synchronization.
11. A custom trained medical model.
12. A comprehensive workplace-management platform.

The competition rewards a polished, meaningful experience, not the number of features.

## 2.4 User Flow

### Main application flow

1. User opens Heat Signal.
2. Introduction explains the purpose and educational nature of the application.
3. User selects Start Simulation.
4. User selects a work scenario.
5. User configures environmental conditions.
6. User chooses physical activity intensity.
7. The simulation begins.
8. The application displays the current educational exposure category.
9. User makes decisions about rest, shade and hydration.
10. The timeline updates.
11. The simulation concludes with a summary.
12. User enters the heat-safety learning section.
13. User completes an emergency-response walkthrough.
14. User can revisit the learning content at any time.

### Recommended navigation

Use a simple three-section navigation model:

- **Learn:** Heat-safety concepts and emergency response.
- **Simulate:** Interactive workday.
- **Progress:** Previous simulations and learning outcomes.

Keep the simulation as the primary entry point.

---

# 3. Apple Frameworks & APIs

## 3.1 Primary Frameworks

| Framework | APIs / Components | Purpose | Priority |
|---|---|---|---|
| SwiftUI | `View`, `NavigationStack`, `@Observable` | Interface and navigation | Essential |
| SwiftData | `@Model`, `ModelContainer`, `ModelContext` | Local persistence | Essential |
| Swift Charts | `Chart`, `LineMark`, `PointMark` | Risk timeline | Essential |
| Core Haptics | `CHHapticEngine`, `CHHapticPattern` | Custom tactile feedback | Essential |
| AVFAudio | `AVSpeechSynthesizer`, `AVSpeechUtterance` | Spoken educational guidance | Essential |
| Foundation Models | `LanguageModelSession`, `@Generable` | Optional explanation generation | Stretch |
| Core Motion | `CMMotionActivityManager` | Optional motion context | Stretch |
| Core ML | `MLModel` | Optional local classification | Stretch |

### SwiftUI

Use SwiftUI as the complete presentation framework.

Reasons:

- Native iOS interface.
- Declarative UI development.
- Accessibility support.
- Easy integration with SwiftData.
- Native navigation and animation.
- Efficient development for a solo developer.

### SwiftData

Use SwiftData to persist simulation history and user preferences.

It provides a modern Swift-native persistence approach without requiring an external database.

Recommended entities:

- `SimulationSession`
- `ScenarioConfiguration`
- `SimulationEvent`
- `UserPreference`
- `LearningProgress`

Apple documentation: https://developer.apple.com/documentation/swiftdata

### Swift Charts

Use Swift Charts to communicate how scenario conditions and educational risk categories change over time.

Recommended chart:

- X-axis: Simulated time.
- Y-axis: Normalized educational exposure score.
- Additional annotations: Breaks, activity changes and environmental changes.

Do not present the score as a clinical measurement.

Apple documentation: https://developer.apple.com/documentation/charts

### Core Haptics

Use Core Haptics to create distinctive tactile feedback.

Implement a dedicated `HapticFeedbackService`.

Example conceptual interface:

```swift
protocol HapticFeedbackServiceProtocol {
    func playLowExposureFeedback()
    func playElevatedExposureFeedback()
    func playHighExposureFeedback()
    func playEmergencyLearningFeedback()
}
```

The service should gracefully fall back to standard feedback when custom haptics are unavailable.

Apple documentation: https://developer.apple.com/documentation/corehaptics

### AVFAudio

Use `AVSpeechSynthesizer` for spoken guidance.

Example:

```swift
import AVFAudio

final class SpeechGuidanceService {
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ message: String) {
        let utterance = AVSpeechUtterance(string: message)
        utterance.rate = 0.48
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}
```

Keep the synthesizer strongly retained while speech is active.

Apple documentation: https://developer.apple.com/documentation/avfaudio/avspeechsynthesizer

## 3.2 Cutting-Edge Apple Technology

### Foundation Models

Foundation Models is the recommended optional AI integration.

Possible implementation:

- Explain environmental exposure concepts.
- Simplify educational terminology.
- Generate alternative explanations from approved content.
- Create short educational summaries.

Use guided generation with typed output where appropriate.

Example conceptual model:

```swift
struct SafetyExplanation: Codable {
    let title: String
    let explanation: String
    let recommendedLearningAction: String
}
```

The final implementation should use the actual supported Foundation Models guided-generation types and availability checks for the selected SDK.

Do not make AI a dependency of the simulation engine.

Apple documentation: https://developer.apple.com/documentation/foundationmodels

### Core Motion

Core Motion can provide movement context, but it cannot reliably determine a worker's metabolic workload.

For this reason:

- Do not use motion data to calculate medical risk.
- Do not infer heat stress from step counts.
- Do not request motion permission in the MVP.
- Consider optional motion-based interaction only after testing demonstrates genuine value.

Apple documentation: https://developer.apple.com/documentation/coremotion

## 3.3 APIs Intentionally Excluded

### WeatherKit

Do not use WeatherKit as a required dependency.

The competition application must operate without a network connection, and live weather retrieval would undermine the offline-first design.

### CoreLocation

Do not request location permission for the MVP.

A location-based experience is unnecessary for the core educational simulation.

### HealthKit

Do not request health-record access for the MVP.

Heat Signal does not need personal medical records to deliver its primary educational experience.

## 3.4 Privacy and Security

The application should follow a local-first architecture.

### Data protection

- Keep simulation history on the device.
- Avoid collecting personally identifiable information.
- Avoid storing precise location.
- Do not upload health-related information.
- Do not transmit simulation history.
- Do not request unnecessary permissions.
- Provide an option to delete saved history.

### App Sandbox

iOS applications operate within the platform's application sandbox.

Use the application's standard storage locations.

Do not request broader filesystem access for ordinary application functionality.

### Permissions

| Permission | MVP requirement | Reason |
|---|---|---|
| Microphone | No | No voice recording required |
| Camera | No | No camera feature required |
| Location | No | No live location dependency |
| Health | No | No health-record dependency |
| Motion | No | Manual activity selection |
| Notifications | Optional | Local learning reminders |

A permission should only be requested when its corresponding feature is genuinely used.

### Sensitive content

Heat Signal must not collect information about a worker's medical condition.

Simulation inputs should remain educational scenario settings rather than personal medical assessments.

## 3.5 Accessibility Requirements

Accessibility must be implemented from the beginning.

| Requirement | Implementation |
|---|---|
| VoiceOver | Meaningful accessibility labels and hints |
| Dynamic Type | Scalable text |
| High contrast | Distinguishable visual states |
| Color independence | Icons and labels alongside colors |
| Reduced Motion | Respect system motion preferences |
| Haptic alternatives | Text and audio equivalents |
| Audio guidance | User-controlled playback |
| Touch targets | Comfortable, sufficiently large controls |
| Chart accessibility | Descriptive chart summaries |

Never communicate an emergency or high-risk state using color alone.

Apple guidance: https://developer.apple.com/design/human-interface-guidelines/accessibility

---

# 4. Architecture & Technical Design

## 4.1 Recommended Architecture: MVVM

Use MVVM with feature-oriented modules and dependency injection.

Why MVVM?

- Straightforward for a solo developer.
- Native SwiftUI integration.
- Clear separation of business logic and presentation.
- Easy to unit test.
- Avoids unnecessary architectural complexity.

Do not introduce The Composable Architecture unless the project develops substantially more complex state management requirements.

## 4.2 High-Level Architecture

```text
HeatSignalApp
│
├── Presentation
│   ├── Home
│   ├── Learn
│   ├── Simulation
│   ├── Timeline
│   └── Progress
│
├── ViewModels
│   ├── HomeViewModel
│   ├── SimulationViewModel
│   ├── TimelineViewModel
│   └── LearningViewModel
│
├── Domain
│   ├── Models
│   ├── UseCases
│   ├── RiskEngine
│   └── ScenarioRules
│
├── Services
│   ├── HapticFeedbackService
│   ├── SpeechGuidanceService
│   ├── PersistenceService
│   └── LearningContentService
│
├── Data
│   ├── SwiftData
│   └── BundledResources
│
└── Resources
    ├── Scenarios
    ├── SafetyContent
    ├── Audio
    └── Assets
```

## 4.3 Data Model

### Entity 1: SimulationSession

Represents an individual simulation.

```swift
@Model
final class SimulationSession {
    var id: UUID
    var startedAt: Date
    var completedAt: Date?
    var scenarioName: String
    var finalExposureCategory: String
    var events: [SimulationEvent]

    init(
        scenarioName: String,
        startedAt: Date = .now
    ) {
        self.id = UUID()
        self.scenarioName = scenarioName
        self.startedAt = startedAt
        self.events = []
        self.finalExposureCategory = "notEvaluated"
    }
}
```

### Entity 2: ScenarioConfiguration

Represents the selected simulation conditions.

```swift
struct ScenarioConfiguration: Codable {
    var temperatureCelsius: Double
    var humidityPercentage: Double
    var activityLevel: ActivityLevel
    var sunExposure: SunExposure
    var protectiveClothing: Bool
    var simulatedDurationMinutes: Int
}
```

Use enums for controlled values.

```swift
enum ActivityLevel: String, Codable {
    case light
    case moderate
    case strenuous
}

enum SunExposure: String, Codable {
    case shaded
    case partial
    case direct
}
```

### Entity 3: SimulationEvent

Represents an event during the simulation.

```swift
@Model
final class SimulationEvent {
    var id: UUID
    var timestamp: Date
    var eventType: String
    var descriptionText: String
    var educationalCategory: String

    init(
        eventType: String,
        descriptionText: String,
        educationalCategory: String
    ) {
        self.id = UUID()
        self.timestamp = .now
        self.eventType = eventType
        self.descriptionText = descriptionText
        self.educationalCategory = educationalCategory
    }
}
```

### Entity 4: UserPreference

```swift
@Model
final class UserPreference {
    var hapticsEnabled: Bool
    var speechEnabled: Bool
    var preferredTextSize: String
    var reducedMotionEnabled: Bool
}
```

### Entity 5: LearningProgress

```swift
@Model
final class LearningProgress {
    var completedModules: [String]
    var completedScenarios: Int
    var lastCompletedAt: Date?
}
```

The above models are implementation starting points. Configure relationships, delete rules, schema migrations and model-container behavior during implementation.

## 4.4 Heat Risk Engine

This is the most important domain component.

Keep the risk engine independent of SwiftUI.

Recommended interface:

```swift
protocol HeatRiskEngineProtocol {
    func evaluate(
        scenario: ScenarioConfiguration
    ) -> ExposureAssessment
}
```

Output:

```swift
struct ExposureAssessment {
    let category: ExposureCategory
    let contributingFactors: [String]
    let explanation: String
    let recommendedAction: String
}
```

Category:

```swift
enum ExposureCategory: String, Codable {
    case lower
    case elevated
    case high
    case emergencyLearning
}
```

### Engine design

The MVP should use a deterministic, versioned educational ruleset.

Inputs:

- Temperature scenario.
- Humidity scenario.
- Work intensity.
- Sun exposure.
- Protective clothing context.
- Exposure duration.
- Recovery decisions.

Processing:

1. Validate scenario inputs.
2. Load the applicable scenario rules.
3. Evaluate contributing factors.
4. Apply predefined scenario progression.
5. Produce an educational category.
6. Generate an explanation from approved content.
7. Record the simulation event.

Do not use an arbitrary weighted score and present it as a scientifically validated heat-risk index.

If a normalized score is useful for chart animation, explicitly label it as an illustrative simulation value.

### Ruleset management

Store scenario rules in bundled JSON resources.

Example structure:

```json
{
  "scenarioID": "outdoor-work-01",
  "version": 1,
  "conditions": {
    "activity": "strenuous",
    "sunExposure": "direct"
  },
  "category": "elevated",
  "explanationID": "exposure-explanation-01"
}
```

The complete ruleset must be tested and reviewed against reliable public-health references before release.

## 4.5 SwiftUI View Hierarchy

```text
HeatSignalApp
│
└── RootView
    │
    └── MainTabView
        │
        ├── HomeView
        │   ├── WelcomeHeader
        │   ├── StartSimulationCard
        │   └── SafetyTipCard
        │
        ├── LearnView
        │   ├── LearningModuleList
        │   ├── HeatSymptomsView
        │   └── EmergencyResponseView
        │
        ├── SimulationView
        │   ├── ScenarioSelectionView
        │   ├── ConfigurationView
        │   ├── ActiveSimulationView
        │   ├── DecisionCard
        │   └── SimulationSummaryView
        │
        └── ProgressView
            ├── SimulationHistoryView
            └── ExposureTimelineView
```

Keep individual views focused.

Avoid putting simulation calculations directly inside SwiftUI view bodies.

## 4.6 Concurrency Model

Use Swift concurrency.

Recommended rules:

- UI-facing ViewModels should be isolated to `@MainActor`.
- Use `async`/`await` for asynchronous operations.
- Use actors for mutable services that require independent isolation.
- Avoid unnecessary detached tasks.
- Keep deterministic scenario evaluation synchronous unless profiling demonstrates a need for asynchronous execution.

Example:

```swift
@MainActor
@Observable
final class SimulationViewModel {
    private let riskEngine: HeatRiskEngineProtocol

    private(set) var assessment: ExposureAssessment?

    init(riskEngine: HeatRiskEngineProtocol) {
        self.riskEngine = riskEngine
    }

    func evaluate(_ scenario: ScenarioConfiguration) {
        assessment = riskEngine.evaluate(scenario: scenario)
    }
}
```

A separate actor may be introduced for persistence operations if asynchronous processing becomes necessary.

Do not introduce background processing merely to demonstrate concurrency.

## 4.7 Local Storage Strategy

Use SwiftData.

Persist:

- Completed simulation sessions.
- User preferences.
- Learning progress.
- Simulation events.

Keep static educational resources bundled inside the application.

Use `UserDefaults` only for lightweight, non-sensitive settings that do not require relational persistence.

Do not introduce CloudKit or a remote database for the competition MVP.

## 4.8 Networking Layer

There should be no mandatory networking layer.

Reasons:

1. Apple evaluates submissions offline.
2. The simulation must work without live weather data.
3. Educational content should be packaged locally.
4. No authentication service is needed.
5. No server is required for the main experience.

If a future production version adds online content, isolate it behind a repository protocol. The competition submission must remain fully functional without it.

---

# 5. Development Roadmap

## 5.1 Phase Plan

| Phase | Timeline | Main objective | Deliverable |
|---|---|---|---|
| Phase 1 | Week 1–2 | Foundation | Running app, domain model and UI scaffold |
| Phase 2 | Week 3–4 | Core features | Simulation, rules engine and chart |
| Phase 3 | Week 5–6 | Polish and UX | Haptics, speech, accessibility and testing |
| Phase 4 | Final week | Submission preparation | ZIP, demo and final validation |

## Phase 1 — Foundation (Week 1–2)

### Tasks

- Create the Xcode iOS application.
- Configure project settings.
- Establish folder structure.
- Implement MVVM.
- Define domain models.
- Configure SwiftData.
- Build navigation.
- Create the home screen.
- Create the simulation configuration screen.
- Prepare bundled educational resources.

### Deliverables

- Compiling iOS application.
- Functional navigation.
- Working local persistence.
- Initial scenario data.
- Basic design system.

### Exit criteria

A user can open the application, navigate between sections and configure a sample scenario.

## Phase 2 — Core Features (Week 3–4)

### Tasks

- Implement `HeatRiskEngine`.
- Create deterministic scenario evaluation.
- Build workday decision logic.
- Implement simulation progression.
- Record simulation events.
- Build Swift Charts timeline.
- Implement simulation summary.
- Add initial emergency-response learning content.

### Deliverables

- Working end-to-end simulation.
- Risk-category transitions.
- Decision-based interaction.
- Timeline visualization.
- Locally stored simulation history.

### Exit criteria

A complete simulation can be executed without internet connectivity.

## Phase 3 — Polish and UX (Week 5–6)

### Tasks

- Implement Core Haptics.
- Integrate AVSpeechSynthesizer.
- Add accessible labels.
- Implement Dynamic Type support.
- Test VoiceOver navigation.
- Add dark mode.
- Improve visual hierarchy.
- Add reduced-motion behavior.
- Validate emergency content.
- Test low-performance and unsupported-device scenarios.

### Deliverables

- Polished iPhone interface.
- Distinct haptic patterns.
- Spoken safety guidance.
- Accessible timeline.
- Stable simulation experience.

### Exit criteria

The entire experience can be completed without assistance and without relying on visual color distinctions alone.

## Phase 4 — Submission Preparation (Final Week)

### Tasks

- Freeze feature development.
- Perform full regression testing.
- Verify offline operation.
- Remove debug code.
- Check bundled resources.
- Review privacy behavior.
- Optimize assets.
- Record the demonstration.
- Prepare the written project description.
- Build the final ZIP.

### Deliverables

- Final Xcode project.
- Submission ZIP.
- Three-minute demo video or presentation recording, if requested by the application process.
- Written submission description.
- Test report.

### Exit criteria

The submission builds, launches and completes the intended experience without a network connection.

## 5.2 Risk Register

| Risk | Impact | Mitigation |
|---|---|---|
| Unvalidated risk thresholds | Critical | Use reviewed educational scenarios, not clinical predictions |
| Incorrect emergency guidance | Critical | Review against OSHA/CDC guidance |
| Haptics unavailable | Medium | Provide text and audio alternatives |
| Foundation Models unavailable | Low | Keep AI optional |
| SwiftData persistence issues | Medium | Test schema and migrations early |
| Scope expansion | High | Freeze MVP after Phase 2 |
| Offline resource failure | High | Bundle and verify every required asset |
| Poor chart accessibility | Medium | Provide textual summaries |
| Battery/performance issues | Medium | Profile animation and audio workloads |
| Insufficient demo clarity | High | Build around one compelling scenario |

---

# 6. UI/UX Design Guidelines

## 6.1 Design Language

Use Apple's Human Interface Guidelines.

The application should feel like a native iOS safety tool rather than a dashboard designed for industrial monitoring.

### Design principles

1. Clear information hierarchy.
2. Large, readable text.
3. Short instructions.
4. Minimal navigation depth.
5. Distinctive safety states.
6. Consistent SF Symbols.
7. Strong visual feedback.
8. Accessible interaction.

### Recommended SF Symbols

| Purpose | SF Symbol |
|---|---|
| Heat / temperature | `thermometer.sun` |
| Hydration | `drop.fill` |
| Recovery | `pause.circle.fill` |
| Shade | `sun.haze.fill` |
| Warning | `exclamationmark.triangle.fill` |
| Emergency | `cross.case.fill` |
| Progress | `chart.xyaxis.line` |
| Learning | `book.closed.fill` |

Verify symbols against the SDK and provide fallbacks if necessary.

## 6.2 Key Screens

### Screen 1: Welcome

Purpose: Introduce the problem and the application.

Elements:

- Heat Signal logo.
- Short introductory statement.
- Start Simulation button.
- Learn Heat Safety option.

### Screen 2: Scenario Configuration

Purpose: Let users select a simulated working environment.

Elements:

- Temperature selection.
- Humidity selection.
- Activity intensity.
- Sun exposure.
- Protective clothing context.
- Start button.

Use understandable labels rather than technical abbreviations.

### Screen 3: Active Simulation

Purpose: Display the current scenario.

Elements:

- Current educational category.
- Environmental conditions.
- Exposure timeline.
- Available decisions.
- Short contextual explanation.

This is the most important screen in the application.

### Screen 4: Timeline

Purpose: Explain how the simulation evolved.

Elements:

- Line chart.
- Event markers.
- Recovery periods.
- Activity changes.
- Explanatory text.

### Screen 5: Emergency Learning

Purpose: Teach users to recognize warning signs and understand appropriate responses.

Elements:

- Symptom categories.
- Emergency warning.
- Step-by-step guidance.
- Audio playback.
- Clear local emergency-services guidance.

### Screen 6: Simulation Summary

Purpose: Reinforce learning.

Elements:

- Decisions made.
- Scenario progression.
- Preventive actions taken.
- Important lessons.
- Replay option.

## 6.3 Animation Philosophy

Animations should explain changes rather than decorate the application.

Recommended:

- Smooth timeline progression.
- Animated category transitions.
- Small visual confirmations when decisions are made.
- Subtle haptic feedback.

Avoid:

- Continuous background animations.
- Excessive gradients.
- Distracting warning effects.
- Long transitions.
- Animations that communicate essential information without an accessible alternative.

Respect `accessibilityReduceMotion`.

## 6.4 Dark Mode

Support both light and dark appearances.

Use semantic colors and system background styles.

Do not rely on hardcoded text colors.

Maintain sufficient contrast for all safety states.

## 6.5 Accessibility

Required:

- VoiceOver navigation.
- Dynamic Type.
- Large touch targets.
- Meaningful accessibility labels.
- Reduced Motion support.
- Color-independent risk communication.
- Audio controls.
- Accessible chart descriptions.

A user should be able to understand the current scenario even if they cannot distinguish the application's colors or hear its audio.

---

# 7. Testing Strategy

## 7.1 Unit Testing

Create a dedicated test target:

`HeatSignalTests`

Test:

### HeatRiskEngine

- Lower-exposure scenario.
- Elevated-exposure scenario.
- High-exposure scenario.
- Emergency-learning scenario.
- Invalid input handling.
- Boundary conditions.
- Activity intensity changes.
- Recovery decision effects.

### Simulation Logic

- Simulation starts correctly.
- User decisions create events.
- Timeline events maintain chronological order.
- Simulation completion is recorded.
- Replaying a scenario resets the appropriate state.

### Persistence

- Simulation sessions save successfully.
- Simulation events persist.
- Preferences survive application relaunch.
- History can be deleted.
- Model migration behavior is tested.

### Haptic Service

- Correct pattern selected for each category.
- Unsupported haptic hardware does not crash the app.
- User-disabled haptics remain disabled.

### Speech Service

- Speech starts correctly.
- Speech can be stopped.
- Disabled audio does not trigger playback.

## 7.2 UI Testing

Create:

`HeatSignalUITests`

Test these journeys:

1. Launch application.
2. Start a simulation.
3. Select a work scenario.
4. Configure environmental conditions.
5. Start the simulated workday.
6. Make a recovery decision.
7. Observe timeline changes.
8. Complete the simulation.
9. Open emergency learning.
10. Navigate to previous simulation history.

Test with:

- Small iPhone screen.
- Large iPhone screen.
- Light appearance.
- Dark appearance.
- Large Dynamic Type.
- VoiceOver enabled.

## 7.3 Manual Testing Checklist

### Functional

- [ ] Application launches successfully.
- [ ] All navigation destinations work.
- [ ] Simulation starts and completes.
- [ ] Scenario inputs are validated.
- [ ] Risk categories update correctly.
- [ ] Decisions update the simulation.
- [ ] Timeline reflects simulation events.
- [ ] History persists after relaunch.

### Accessibility

- [ ] VoiceOver can navigate every screen.
- [ ] Dynamic Type does not break layouts.
- [ ] Charts have accessible descriptions.
- [ ] Warnings are not communicated by color alone.
- [ ] Reduced Motion is respected.
- [ ] Audio and haptic controls are independent.

### Offline

- [ ] Application launches without internet.
- [ ] Simulation works without internet.
- [ ] All educational content is available offline.
- [ ] All audio resources are bundled.
- [ ] No remote API is required.
- [ ] No mandatory authentication exists.

### Safety

- [ ] Educational content cites appropriate sources.
- [ ] No medical diagnosis is presented.
- [ ] Emergency guidance is reviewed.
- [ ] Simulated scores are not presented as clinical measurements.
- [ ] No unsupported body-temperature measurement claim exists.

### Performance

- [ ] No obvious animation stuttering.
- [ ] No memory leaks.
- [ ] No repeated unnecessary haptic-engine initialization.
- [ ] Audio playback is properly managed.
- [ ] Simulation history loads efficiently.

---

# 8. Submission Checklist

## 8.1 Code Quality Gates

Before submission:

- [ ] No compiler errors.
- [ ] No unresolved warnings that affect functionality.
- [ ] No force-unwrapped values in unsafe paths.
- [ ] No unnecessary dependencies.
- [ ] No unused files or debug screens.
- [ ] No hardcoded secrets.
- [ ] No mandatory networking.
- [ ] All required assets are bundled.
- [ ] All simulation logic has unit tests.
- [ ] UI tests cover the primary user journey.
- [ ] Project builds from a clean checkout.

## 8.2 Demo Video Script — Maximum Three Minutes

The demonstration should communicate the problem, show the core interaction and establish the human impact.

### 0:00–0:25 — The Problem

Visual: Outdoor worker performing physical activity under intense sunlight.

Narration:

"Every day, people work under extreme heat. But understanding how heat, humidity and physical activity combine is not always easy. Heat Signal makes these risks easier to understand through interactive safety education."

### 0:25–0:55 — Start the Simulation

Visual: Open Heat Signal and select an outdoor work scenario.

Show:

- Temperature.
- Humidity.
- Physical activity.
- Sun exposure.

Narration:

"Instead of simply showing weather information, Heat Signal lets users experience a simulated workday and understand how changing conditions influence exposure."

### 0:55–1:30 — Decisions and Risk Progression

Visual: Continue the simulation and demonstrate changing scenario conditions.

Show:

- Educational category.
- Exposure timeline.
- A decision to continue working.
- A decision to take a recovery break.

Narration:

"Every decision changes the simulation. Users can see why rest, shade and hydration matter, and how their choices influence the educational scenario."

### 1:30–2:00 — Apple Technology

Visual:

- Timeline animation.
- Haptic demonstration.
- Spoken safety guidance.

Narration:

"Built with SwiftUI, SwiftData, Swift Charts, Core Haptics and AVFAudio, Heat Signal combines visual, tactile and spoken feedback to make safety information more accessible."

### 2:00–2:35 — Emergency Learning

Visual: Open emergency-response walkthrough.

Show:

- Recognition of warning signs.
- Immediate emergency response guidance.
- Cooling and assistance instructions.

Narration:

"Most importantly, Heat Signal helps users recognize warning signs and understand when immediate assistance is needed."

### 2:35–3:00 — Conclusion

Visual: Return to the Heat Signal home screen.

Narration:

"Heat Signal turns essential heat-safety knowledge into an experience people can understand, remember and use. Because knowing when to stop can matter more than knowing how long you can continue."

Final screen:

**Heat Signal**

*Recognize the heat. Understand the risk. Protect yourself.*

## 8.3 Written Description Tips

The written description should explain:

1. The real-world problem.
2. Why existing information is insufficient.
3. The intended audience.
4. The distinctive simulation experience.
5. The Apple frameworks used and why they matter.
6. The offline-first design.
7. The accessibility decisions.
8. The developer's individual contribution.

Avoid:

- Unsupported medical claims.
- Exaggerated claims about AI.
- Claiming the application prevents all heat-related illnesses.
- Describing the project as a real-time diagnostic tool.
- Listing frameworks without explaining their contribution.

The strongest description focuses on the human problem and the technical decisions that make the experience possible.

## 8.4 Official 2027 Submission Requirements

Based on Apple's published 2027 eligibility and terms pages:

| Requirement | Published rule |
|---|---|
| Submission window | February 8–28, 2027 |
| Deadline | February 28, 2027, 11:59 p.m. PST |
| Development environment | Xcode 27 or Swift Playgrounds 4.7 or later |
| Eligible project | Xcode app or Swift Playground app |
| Experience duration | Three minutes or less |
| Network | Must not rely on a network connection |
| Resources | Must be included locally |
| ZIP size | Maximum 500 MB |
| Language | English |
| Authorship | Individual creation |
| Submission evidence | Current proof of enrollment and required contact information |
| AI-assisted development | Permitted with full disclosure of usage |

Check Apple's official requirements again before the final submission because the published terms govern the competition.

Official pages:

- https://developer.apple.com/swift-student-challenge/
- https://developer.apple.com/swift-student-challenge/eligibility/
- https://developer.apple.com/swift-student-challenge/policy/

---

# 9. Recommended Project Structure

Use the following folder structure in Xcode:

```text
HeatSignal/
│
├── App/
│   ├── HeatSignalApp.swift
│   └── AppEnvironment.swift
│
├── Core/
│   ├── DesignSystem/
│   │   ├── Colors.swift
│   │   ├── Typography.swift
│   │   └── Components/
│   │
│   ├── Models/
│   │   ├── SimulationSession.swift
│   │   ├── SimulationEvent.swift
│   │   ├── ScenarioConfiguration.swift
│   │   └── ExposureAssessment.swift
│   │
│   ├── Persistence/
│   │   ├── PersistenceController.swift
│   │   └── ModelContainerFactory.swift
│   │
│   └── Utilities/
│
├── Features/
│   │
│   ├── Home/
│   │   ├── HomeView.swift
│   │   └── HomeViewModel.swift
│   │
│   ├── Learning/
│   │   ├── LearnView.swift
│   │   ├── EmergencyResponseView.swift
│   │   └── LearningViewModel.swift
│   │
│   ├── Simulation/
│   │   ├── ScenarioSelectionView.swift
│   │   ├── SimulationView.swift
│   │   ├── SimulationSummaryView.swift
│   │   └── SimulationViewModel.swift
│   │
│   ├── Timeline/
│   │   ├── ExposureTimelineView.swift
│   │   └── TimelineViewModel.swift
│   │
│   └── Progress/
│       ├── ProgressView.swift
│       └── ProgressViewModel.swift
│
├── Domain/
│   ├── Engines/
│   │   └── HeatRiskEngine.swift
│   │
│   ├── Rules/
│   │   └── ScenarioRules.swift
│   │
│   └── UseCases/
│       ├── StartSimulationUseCase.swift
│       ├── EvaluateScenarioUseCase.swift
│       └── CompleteSimulationUseCase.swift
│
├── Services/
│   ├── Haptics/
│   │   └── HapticFeedbackService.swift
│   │
│   ├── Audio/
│   │   └── SpeechGuidanceService.swift
│   │
│   └── Content/
│       └── LearningContentService.swift
│
├── Resources/
│   ├── Scenarios/
│   ├── SafetyContent/
│   ├── Audio/
│   └── Assets.xcassets
│
└── Tests/
    ├── HeatSignalTests/
    └── HeatSignalUITests/
```

---

# 10. Final Technical Recommendations

## 10.1 Build in This Order

1. Establish the SwiftUI application.
2. Create the domain models.
3. Implement the deterministic simulation engine.
4. Build the scenario configuration interface.
5. Implement the simulation progression.
6. Add the timeline using Swift Charts.
7. Integrate SwiftData persistence.
8. Implement Core Haptics.
9. Add AVFAudio guidance.
10. Complete the emergency learning module.
11. Polish accessibility.
12. Test offline operation.
13. Record the final demonstration.

## 10.2 Technology Priorities

| Technology | Final recommendation |
|---|---|
| SwiftUI | Build the entire interface |
| SwiftData | Persist local simulation history |
| Swift Charts | Visualize exposure progression |
| Core Haptics | Implement distinct tactile signals |
| AVFAudio | Provide spoken safety guidance |
| Foundation Models | Optional educational explanation feature |
| Core ML | Do not add unless a validated model provides real value |
| Core Motion | Exclude from the MVP |
| WeatherKit | Exclude from the competition submission |
| HealthKit | Exclude from the competition submission |

## 10.3 Final Product Definition

Heat Signal should be a compact, technically polished, educational iPhone application.

Its success should be measured by three outcomes:

1. A user understands how heat exposure can change during a working day.
2. A user learns why preventive decisions such as rest, shade and hydration matter.
3. A user can recognize important warning signs and understand when emergency assistance is required.

The strongest implementation is not the one with the most advanced algorithm.

It is the one that combines reliable educational content, meaningful interaction, excellent accessibility and thoughtful use of Apple frameworks.

---

# 11. Reference Material

## Apple Developer Documentation

- SwiftUI: https://developer.apple.com/documentation/swiftui
- SwiftData: https://developer.apple.com/documentation/swiftdata
- Swift Charts: https://developer.apple.com/documentation/charts
- Core Haptics: https://developer.apple.com/documentation/corehaptics
- AVFAudio: https://developer.apple.com/documentation/avfaudio
- Foundation Models: https://developer.apple.com/documentation/foundationmodels
- Core Motion: https://developer.apple.com/documentation/coremotion
- Human Interface Guidelines: https://developer.apple.com/design/human-interface-guidelines/

## Public-Health References

**CDC / NIOSH**

- Workplace Recommendations: https://www.cdc.gov/niosh/heat-stress/recommendations/
- Heat-related Illnesses: https://www.cdc.gov/niosh/heat-stress/about/illnesses.html
- Heat and Outdoor Workers: https://www.cdc.gov/heat-health/risk-factors/heat-and-outdoor-workers.html
- Heat Safety Tool: https://www.cdc.gov/niosh/heat-stress/communication-resources/app.html

**OSHA**

- Heat-related Illnesses and First Aid: https://www.osha.gov/heat-exposure/heat-illness/
- Water, Rest and Shade: https://www.osha.gov/heat-exposure/water-rest-shade/
- Heat Exposure Overview: https://www.osha.gov/heat-exposure/

---

**Document status:** Development blueprint  
**Recommended implementation:** iPhone-first, offline-first SwiftUI application  
**Architecture:** MVVM + deterministic domain engine + SwiftData  
**MVP objective:** A complete, accessible heat-safety simulation with haptic and spoken guidance  
**Submission objective:** A meaningful three-minute experience demonstrating creativity, technical depth, accessibility and human impact.
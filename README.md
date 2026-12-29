# Kilomile

**Run far. Lift strong.**

Kilomile is an iOS app for people who both run and lift. It aims to put running, strength training and nutrition into one plan that adjusts to the training you actually do.

> **Status: early development.** The interface is largely in place and you can click through the app, but it runs on sample data. There is no plan engine, saved training data, login, backend, HealthKit or GPS yet. See [What works today](#what-works-today).

## Contents

- [The idea](#the-idea)
- [What works today](#what-works-today)
- [App tour](#app-tour)
- [Getting started](#getting-started)
- [Project structure](#project-structure)
- [How the code works](#how-the-code-works)
- [Design system](#design-system)
- [Development guide](#development-guide)
- [Planned architecture](#planned-architecture)
- [Roadmap](#roadmap)
- [Known limitations](#known-limitations)

## The idea

People who run and lift often juggle a running app, a lifting log and a food tracker, none of which know about each other. A heavy squat day can land right before a long run, and calorie targets stay the same on rest days and 20 km days.

Kilomile is meant to close that loop:

1. **Plan:** one week that balances runs, lifts and rest.
2. **Do:** log lifts in the app and record runs from a phone or watch.
3. **Fuel:** calorie and macro targets that follow the day's training.
4. **Adjust:** update the plan and targets based on what was completed.

Steps 1 and 4 depend on the plan engine, which hasn't been built.

## What works today

| Area | State | Details |
|---|---|---|
| Onboarding | UI complete | Answers are held in memory and don't yet shape the plan |
| Today | Working on sample data | Shows the session for the current weekday, with calorie and macro totals |
| Lift logger | Interactive | Edit weight and reps, mark sets done, rest timer, duration and volume summary |
| Run tracking | Simulated | The clock is real; distance comes from a fixed 5:53/km pace. No GPS |
| Food log | Interactive | Manual entry works; there is no food database or barcode scanner |
| Weekly plan | Sample data | Every week shows the same fixed plan |
| Progress | Sample data | Week, Month and Year views use fixed numbers |
| Plan builder | Partial | Run plan steps 1–2 of 5 are built; the rest are placeholders |
| Connected services | Stub | Buttons only toggle on and off; nothing is connected |
| Persistence | Minimal | Only "has finished onboarding" is saved between launches |

**Screens:** 19 of the 35 Figma frames are built. The other 16 are:

- Run plan: Schedule, Preferences, Review
- Lift plan: all 5 steps
- Nutrition plan: all 7 steps
- Food log empty state

The 15 plan steps show a placeholder screen, so the flows can still be clicked through. The full frame list, with Figma node IDs, is in [`docs/design/frames.md`](docs/design/frames.md).

## App tour

### Onboarding

A splash screen and Welcome screen lead into seven steps:

| Step | Screen | Purpose |
|---|---|---|
| 1 | Age gate | Kilomile is for adults; choosing "under 18" blocks progress |
| 2 | Goal | Balanced fitness, a stronger race, strength, or staying active |
| 3 | Schedule | Training days per week, with a preview of the run/lift split |
| 4 | Body stats | Height, weight (metric or imperial) and date of birth |
| 5 | Health check | Asks about pregnancy and medical conditions |
| 6 | Connect services | Apple Health, Strava and Garmin; can be skipped |
| 7 | Plan ready | Summary, then into the main app |

A "yes" in the health check sets `trainingOnlyMode`, which is intended to keep calorie deficits out of the app. At the moment it only changes the health check screen; the main tabs don't use it yet.

### Main tabs

- **Today:** the day's workout and a "Fuel today" card. The "•••" menu has a **Hide calorie numbers** option.
- **Plan:** the week at a glance, previous/next week buttons, and a link to the plan builder.
- **Log:** daily calories and macros, plus food entries by meal.
- **Progress:** workouts, training time, run distance and lift sessions.

### Workouts

Open a workout from the Today card. The sample week is:

| Mon | Tue | Wed | Thu | Fri | Sat | Sun |
|---|---|---|---|---|---|---|
| Lower body, 45 min | Easy run, 35 min | Rest | Upper body, 40 min | Rest | Long run, 55 min | Rest |

On rest days there is no workout to open. To work on those screens on any day, use their Xcode previews.

- Finishing a **lift** opens a summary with duration and total volume (weight × reps across completed sets).
- Finishing a **run** returns to Today; it has no summary screen yet.
- The lift logger always loads the lower-body session, including on upper-body days.

## Getting started

### Requirements

- A Mac with **Xcode 27.2** (the version used for development)
- An **iOS 27.2** simulator or device; this is the deployment target

There are no third-party packages, API keys or environment files to set up.

### Run in Xcode

```sh
git clone git@github.com:raphaelpalacio/kilomile.git
cd kilomile
open kilomile/kilomile.xcodeproj
```

Choose the `kilomile` scheme and an iPhone simulator, then press **⌘R**. To run on a real device, select your own team under **Signing & Capabilities**; you may also need to change the bundle identifier (`app.kilomile`).

### Build from the command line

From the repository root:

```sh
xcodebuild \
  -project kilomile/kilomile.xcodeproj \
  -scheme kilomile \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' \
  build
```

If `xcodebuild` says it requires Xcode, your active developer directory is the Command Line Tools. Point it to Xcode for the current shell:

```sh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
```

## Project structure

```text
.
├── README.md
├── docs/design/frames.md          # Figma frames and node IDs
└── kilomile/
    ├── kilomile.xcodeproj
    └── kilomile/
        ├── kilomileApp.swift      # Entry point; forces dark mode
        ├── Assets.xcassets        # Accent color, logo, celebration ring
        ├── Design/
        │   ├── Theme.swift        # Colors, type styles, shared components
        │   └── PreviewSupport.swift
        ├── Models/
        │   ├── AppModel.swift     # Onboarding answers and preferences
        │   └── TrainingStore.swift # Plan, food and workout sample data
        └── Features/
            ├── RootView.swift     # Splash, onboarding or main tabs
            ├── Onboarding/        # Welcome through Plan ready
            ├── Main/              # Tabs, lift logger, run tracking, summary
            └── Plans/             # Plan builder and plan steps
```

The Xcode project uses synchronized folders, so Swift files added inside `kilomile/kilomile/` join the target automatically.

## How the code works

**Stack:** Swift 5 language mode, SwiftUI, Observation (`@Observable`) and Swift Charts.

### State

`RootView` creates two main-actor observable objects and passes them down through the SwiftUI environment:

| Object | Holds |
|---|---|
| `AppModel` | Onboarding answers, unit conversion, connected-service toggles, calorie visibility |
| `TrainingStore` | Weekly plan, completed days, food entries, nutrition targets, plan-builder choices |

Views read them with `@Environment(AppModel.self)` and `@Environment(TrainingStore.self)`. Both live only in memory.

### Navigation

```mermaid
flowchart TD
    Root[RootView] -->|first launch| Onboarding[OnboardingFlow]
    Root -->|hasOnboarded| Tabs[MainTabView]
    Onboarding -->|finish| Tabs
    Tabs --> Today
    Tabs --> Plan[Weekly plan]
    Tabs --> Log[Food log]
    Tabs --> Progress
    Today --> Lift[Lift logger]
    Today --> Run[Run tracking]
    Lift --> Done[Workout complete]
    Plan --> Builder[Plan builder]
    Builder --> RunPlan[Run plan]
    Builder --> LiftPlan[Lift plan]
    Builder --> NutritionPlan[Nutrition plan]
```

Each multi-screen flow has a `NavigationStack` driven by an array of typed routes: `OnboardingStep`, `WorkoutRoute` and `PlanRoute`. Screens usually receive closures such as `onContinue` or `onFinish`, leaving the parent to decide where to go next.

## Design system

The interface comes from the [Kilomile Figma file](https://www.figma.com/design/ItokgvZyxIYtvm0nfk823R/Kilomile) (access may be required). The app is dark-only. Tokens and shared components live in `Design/Theme.swift`.

| Color | Hex | Use |
|---|---|---|
| `kmBackground` | `#0E100F` | Screen background |
| `kmSurface` | `#1A1E1B` | Cards |
| `kmSurfaceRaised` | `#222722` | Raised or selected surfaces |
| `kmStroke` | `#343B35` | Dividers, borders, tracks |
| `kmText` | `#F4F6F1` | Primary text |
| `kmTextSecondary` | `#A0A9A0` | Supporting text |
| `kmTextTertiary` | `#747E75` | Hints |
| `kmLime` | `#D1F75A` | Accent and primary actions |
| `kmOnLime` | `#11160A` | Text on lime |

- **Type:** use `.kmText(_:color:)` with a `KMTextStyle`. Sizes scale with Dynamic Type. The app uses the system font in place of Figma's Inter and Azeret Mono.
- **Layout:** `KM.screenPadding` is 24 pt and `KM.cardRadius` is 16 pt.
- **Components:** `.kmPrimary` and `.kmSecondary` button styles, `KMCard`, `KMChoiceCard`, `KMAnswerTile`, `KMProgressBar` and others.

## Development guide

### Previews

Every screen has a `#Preview`. The `.previewEnvironment()` helper supplies both state objects and dark mode:

```swift
#Preview("My screen") {
    MyScreen().previewEnvironment()
}
```

### Launch arguments

To open a specific screen, add these under **Product → Scheme → Edit Scheme → Run → Arguments**:

| Argument | Effect | Builds |
|---|---|---|
| `-hasOnboarded YES` or `NO` | Open the main tabs or onboarding | All |
| `-debugSkipSplash YES` | Skip the splash screen | Debug |
| `-debugTab plan` | Start on `plan`, `log` or `progress` | Debug |
| `-debugOnboardingStep 3` | Start at onboarding step 1–7; needs `-hasOnboarded NO` if you have already onboarded | Debug |

To see onboarding again without arguments, delete the app from the simulator.

### Adding a plan step

1. Find the frame in `docs/design/frames.md`.
2. Build the view in `Features/Plans/`, using `OnboardingScaffold` and the shared components.
3. Replace its `PlanStepPlaceholder` case in `PlanRouteView` (`PlanSteps.swift`).
4. Store its choices in `TrainingStore` and add a preview.

### Tests

There is no test target yet. The plan engine is the first priority for unit tests because its rules are easy to get subtly wrong.

## Planned architecture

None of this is implemented, and details may change.

```mermaid
flowchart LR
    Watch[watchOS app] <-->|WatchConnectivity| Phone[iOS app<br/>SwiftUI + SwiftData]
    Phone <--> Health[(Apple Health)]
    Watch --> Health
    Phone -->|Apple / Google sign-in| Auth[Supabase Auth]
    Phone <-->|sync| DB[(Supabase Postgres)]
    Phone --> Fn[Edge Functions]
    Fn --> DB
    Fn -->|upload only| Strava
    Fn <--> COROS
    Fn <--> Garmin
    Fn --> Food[Open Food Facts<br/>USDA FoodData Central]
```

Guiding decisions:

- **Local first.** The app should work offline, with Supabase providing sync and backup.
- **Planning on device.** The plan engine will live in a Swift package shared by the phone and watch apps.
- **Apple Health first.** It can supply workouts from many devices before direct integrations exist.
- **Secrets on the server.** Tokens for connected services stay out of the released app.
- **Strava is upload-only.** Strava data will not feed the plan engine.

## Roadmap

- [x] Design system, onboarding and main screens
- [x] Lift logger and workout summary
- [ ] Remaining 16 screens
- [ ] Save data on device with SwiftData
- [ ] Plan engine with unit tests
- [ ] HealthKit sync and real run tracking
- [ ] Food search and barcode scanning
- [ ] Hevy CSV import for lifting history
- [ ] TestFlight build of the proof of concept
- [ ] Supabase sync, with Apple and Google sign-in
- [ ] Apple Watch app and Strava upload
- [ ] COROS and Garmin integrations
- [ ] Public beta and App Store release

## Known limitations

- Food entries, completed workouts and onboarding answers are lost when the app closes.
- Onboarding answers don't affect the weekly plan or nutrition targets.
- "GPS connected" on the run screen is static text; location is never requested.
- The barcode button does nothing.
- The app targets iPhone and iPad, but the layouts were designed for iPhone.

Kilomile is not medical advice. Talk to a qualified professional before starting a new training or nutrition plan, especially if you are pregnant or have a medical condition.

# Mood Tracker – Architecture

Reference document for planning new features. It describes the app **as it is today**
(checkpoint `1.0.0+1`), the rules every change must respect, and a template for
planning a feature against this architecture.

---

## 1. Context

| Item | Value |
|---|---|
| Purpose | Log a daily mood score (1–10) with an optional note; review history and summary |
| Audience | Students of a mobile software engineering course (code must stay readable) |
| Platform | Flutter (Dart SDK `^3.9.0`), Material 3; Android, iOS, web |
| Dependencies | `flutter`, `intl` (date formatting). Dev: `flutter_test`, `flutter_lints` |
| Data | Invented, hardcoded sample entries only. No persistence, no network, no accounts |
| Regulatory frame | Treated as a medical app: GDPR (mood data = health data) and MDR constraints apply |

---

## 2. Layered structure

```mermaid
flowchart TD
    main["main.dart<br/>MoodTrackerApp (MaterialApp, theme)"]
    subgraph Presentation
        screens["screens/<br/>HomeScreen (stateful)"]
        widgets["widgets/<br/>MoodFilterBar · MoodSummary · MoodCard · MoodScoreIndicator"]
    end
    subgraph Domain
        models["models/<br/>MoodEntry · averageScore() · ScoreRange · filterEntries()"]
    end
    subgraph Data
        data["data/<br/>sampleEntries (synthetic)"]
    end

    main --> screens
    main --> data
    screens --> widgets
    screens --> models
    widgets --> models
    data --> models
```

| Layer | Folder | Responsibility | May depend on |
|---|---|---|---|
| Composition root | `lib/main.dart` | Creates `MaterialApp`, theme, injects data into the first screen | all layers |
| Presentation – screens | `lib/screens/` | One file per screen; owns screen-level state; composes widgets | widgets, models |
| Presentation – widgets | `lib/widgets/` | Reusable UI pieces; receive data and callbacks via constructor | models, other widgets |
| Domain | `lib/models/` | Immutable entities and **pure** functions (no Flutter imports) | nothing (Dart core only) |
| Data | `lib/data/` | Source of entries (today: a constant list) | models |

**Dependency rule:** arrows point downward only. `models/` never imports Flutter,
widgets, or data. Widgets never import `data/` – they get data from their parent.

---

## 3. Components

### Domain (`lib/models/`)

| Element | Kind | Contract |
|---|---|---|
| `MoodEntry` | immutable class | `score` (1–10, asserted), `note` (`String?`, `null` = no note), `createdAt` |
| `averageScore(List<MoodEntry>)` | pure function | Mean score, or `null` for an empty list |
| `ScoreRange` | enum | `all`, `low` (1–4), `okay` (5–7), `good` (8–10); `label`, `min`, `max`, `contains()` |
| `filterEntries(entries, range, query)` | pure function | Returns a **new** list, original order kept; query is trimmed and case-insensitive; empty query matches all; non-empty query never matches a `null` note |

### Presentation

| Widget | Type | Inputs | Owns |
|---|---|---|---|
| `HomeScreen` | Stateful | `entries` | `_range`, `_query` (filter state) |
| `MoodFilterBar` | Stateful | `selectedRange`, `onRangeChanged`, `onQueryChanged` | `TextEditingController` (created once, disposed) |
| `MoodSummary` | Stateless | `entries` | – |
| `MoodCard` | Stateless | `entry` | – |
| `MoodScoreIndicator` | Stateless | `score`, `size` | – (colour mapping, semantics label) |

### Data

| Element | Notes |
|---|---|
| `sampleEntries` | Hardcoded synthetic list, newest first. Never put real personal data here |

---

## 4. State and data flow

State lives in the **closest common ancestor** of the widgets that need it.
Data flows down via constructors; events flow up via callbacks (`ValueChanged<T>`).

```mermaid
sequenceDiagram
    actor User
    participant Bar as MoodFilterBar
    participant Home as HomeScreen (State)
    participant Filter as filterEntries()
    participant UI as MoodSummary / MoodCard

    User->>Bar: taps range / types query
    Bar->>Home: onRangeChanged / onQueryChanged
    Home->>Home: setState(_range / _query)
    Home->>Filter: filterEntries(entries, range, query)
    Filter-->>Home: new visible list
    Home->>UI: rebuild with visible entries
```

| State | Owner | Why there |
|---|---|---|
| Entry list | `main.dart` → `HomeScreen.entries` | Single source; injected so tests can pass their own list |
| Selected range, query | `_HomeScreenState` | Needed by both summary and history |
| Search text controller | `_MoodFilterBarState` | Only the text field needs it |

No state-management package is used. `setState` is sufficient at this size; revisit
only when state must be shared across screens (see §7).

---

## 5. Cross-cutting rules

| Area | Rule |
|---|---|
| Immutability | Never mutate a list or entry you received; build a new one |
| Lifecycle | Controllers/streams are created once in `State` and released in `dispose()` |
| UI kit | Material widgets only; colours from `Theme.of(context)` (seed: teal) |
| Layout | Content constrained to `maxWidth: 640`; must not overflow on narrow phones |
| Accessibility | Meaningful `semanticsLabel`/`tooltip` on non-text information (e.g. score circle, icon buttons) |
| Language | User-visible text in English |
| Privacy (GDPR) | Mood entries are health data: no logging of entries, no analytics, no network transfer without an explicit, documented legal basis and consent |
| MDR | Keep features descriptive (show what the user logged). Any feature that interprets scores (diagnosis, alerts, recommendations) changes the regulatory class and needs a separate decision |
| Dependencies | No new packages without approval (`pubspec.yaml` is protected) |
| Simplicity | Prefer the simplest readable solution; abstractions only when a second use appears |

---

## 6. Quality gate and tests

```bash
flutter pub get
flutter analyze   # must report "No issues found!"
flutter test      # all tests must pass
```

| Test file | Covers |
|---|---|
| `test/mood_entry_test.dart` | `averageScore`, score validation |
| `test/mood_filter_test.dart` | `ScoreRange` bands and edges, search rules, combined filters, immutability |
| `test/widget_test.dart` | Home screen rendering, "No note" label, narrow/wide layouts, filtering and search via UI, state surviving rebuild, empty-result message |

Test pyramid rule: business logic gets **unit tests** in `models/`; each user-visible
acceptance criterion gets at least one **widget test**.

---

## 7. Extension points

Where typical new features plug in, and what they would change.

| Feature type | Where | Impact / decision needed |
|---|---|---|
| New filter / statistic | New pure function in `models/` + widget in `widgets/` | Low. Unit-test the function first |
| New reusable UI element | `widgets/` | Low. Stateless if possible |
| New screen | `screens/<name>_screen.dart`; navigate with `Navigator.push(MaterialPageRoute(...))` | Low–medium. No router exists yet; introduce named routes/`go_router` only when there are several screens |
| Add / edit entries | Entry list moves into a `State` (or a repository) above `HomeScreen`; form screen returns a new `MoodEntry` | Medium. Entries become mutable app state |
| Persistence (local) | New repository interface in `data/` (e.g. `MoodRepository`), implementation injected in `main.dart` | High. New package, GDPR: encryption at rest, data deletion/export |
| Sync / backend / accounts | New service layer behind the repository | High. GDPR (legal basis, DPA, transfer), MDR, security review |
| App metadata (version, build) | Read at runtime from the platform | Needs a package (e.g. `package_info_plus`) → approval required |
| Localisation | `intl` already present; `flutter_localizations` + ARB files | Medium. Touches every user-visible string |

Recommended target shape when persistence arrives (not implemented):

```mermaid
flowchart LR
    UI[screens / widgets] --> Repo[(MoodRepository<br/>interface in data/)]
    Repo --> Impl1[InMemoryMoodRepository<br/>tests, sample data]
    Repo --> Impl2[LocalMoodRepository<br/>encrypted storage]
    UI --> Domain[models/ pure logic]
```

---

## 8. Feature planning template

Copy this section into the issue or plan for each new feature.

```markdown
### Feature: <name>  (issue #<n>)

**Goal / user story:** As a <user>, I want <...> so that <...>.

**Acceptance criteria:** (link ACCEPTANCE.md section or list them)
- [ ] AC1 ...

**Layer impact**
| Layer | Files to add | Files to change |
|---|---|---|
| models/  | | |
| data/    | | |
| widgets/ | | |
| screens/ | | |
| main.dart| | |

**State:** what new state exists, which widget owns it, why there.
**Navigation:** entry point and back behaviour.
**Dependencies:** new packages? (requires approval) / pubspec changes?
**Privacy & regulatory:** does it store, send or interpret health data? GDPR/MDR notes.
**Accessibility:** semantics labels, tooltips, text scaling, contrast.
**Tests:** unit tests (models) and widget tests (one per AC).
**Out of scope:** ...
**Risks / open questions:** ...
```

### Example: "About the app" screen (from `ACCEPTANCE.md`)

| Aspect | Plan |
|---|---|
| Entry point | `IconButton(Icons.info_outline, tooltip: 'About the app')` in `HomeScreen` `AppBar.actions` |
| New files | `lib/screens/about_screen.dart` (stateless) |
| Changed files | `lib/screens/home_screen.dart` (action + `Navigator.push`), `test/widget_test.dart` |
| Description text | A `const String` (single source, English) |
| Version from build | **Open decision:** `package_info_plus` (needs pubspec approval) vs. `--dart-define=APP_VERSION=...` at build time (no new package) |
| Back button | Provided automatically by `AppBar` on a pushed route |
| Design system | Same `Theme`, `Scaffold` + `AppBar`, `maxWidth: 640` constraint |
| Accessibility | `tooltip` on the icon (VoiceOver label), `Semantics` labels on description and version |
| Privacy / MDR | No health data involved |
| Tests | Icon opens the screen; description and version visible; back returns to home; semantics label present |

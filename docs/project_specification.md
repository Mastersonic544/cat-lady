# CAT LADY — Project Requirements Document

**Version:** 1.0 · Proposed specification  
**Project:** Flutter mobile application · Pair work · 4 weeks  
**Platform:** Android first; iOS-compatible architecture where practical  
**Team:** [Student A] and [Student B]  
**Course / tutor:** [Complete before submission]  
**Repository:** [Insert public GitHub URL after creation]

## 1. Project overview

Cat Lady is a playful, illustrated dating-preference simulator. A user describes her ideal partner, then receives a fictional match-availability score expressed as a percentage and a complementary “Cat Lady” score represented by bags of cat food. Narrower preferences lead to more cat food bags; broader preferences lead to fewer. An animated reveal, understandable score breakdown, and shareable result make the experience entertaining and repeatable.

The product is inspired by the format of social-media dating-standard calculators, but is an original Flutter application with its own art direction, scoring model and interface. It is not a matchmaking service, a psychological assessment, a prediction of relationship outcomes or a statistical model of the dating population. Being single and owning cats are presented positively; the joke is about the selectivity of an imaginary checklist, not the user's worth.

### 1.1 Problem statement and proposed solution

Dating preferences are often expressed as long, unstructured wish lists, which can be difficult to compare or reflect on. Online entertainment calculators frequently hide their assumptions and imply that their percentages are empirical. Cat Lady turns the checklist into a short, interactive mobile workflow with an explicit fictional scoring system, reusable inputs and immediate visual feedback. An offline-first architecture keeps the experience fast and private while allowing a result to be shared voluntarily using the device's native share interface.

### 1.2 Project objectives

- Demonstrate Flutter compositional layouts, modular widgets, reactive local state, form handling and gesture recognition.
- Implement explicit stack navigation and typed data transfer between multiple operational screens.
- Use original, locally bundled illustrations rather than remote images or generic dashboard templates.
- Integrate a platform service through a native sharing plugin; keep all scoring and core features available offline.
- Document pair collaboration and critically evaluate AI-generated code and artwork.

### 1.3 Target users and contexts

| Persona | Needs | Context |
|---|---|---|
| Curious adult user | A quick, humorous result without creating an account | Personal phone, casual use |
| Social-media user | A visually memorable result that can be shared voluntarily | Group chats, stories or messages |
| Tutor / student reviewer | Clear scoring assumptions, working navigation and demonstrable Flutter concepts | Classroom demonstration / Android emulator |

The intended dating-related audience is adults aged 18 or older. The application does not collect names, contacts, real profiles or dating histories. The first release is in English.

## 2. Scope and priorities

**P0 — required for the assessed release:** four operational screens; input validation; typed model transfer; deterministic scoring; both percentages; cat-food reveal; score breakdown; original local assets; custom gestures; scrollable collections; native sharing; accessible controls; tests; documentation.

**P1 — desirable after P0:** in-memory result history, accessible animation/reduced-motion refinements beyond the baseline, image-card export using native sharing, extra result artwork or haptics.

**Out of scope:** authentication, Firebase, backend, advertisements, paid subscriptions, actual matching, location tracking, scraping profiles, demographic statistics, AI inference inside the app, cloud storage, and public leaderboards. Do not include features merely to make the project appear larger. AI is used during development, not as a runtime requirement.

## 3. User experience and screen specifications

### S1 — Home / Welcome

- An illustrated cat and a small stack of food bags introduce the app; editorial title `cat lady.` with original typography.
- Suggested copy: “How selective is your dream guy checklist?” and “A little dating math. A lot of cat food.”
- Clearly visible line: “For fun only — fictional scores, not dating statistics.”
- Primary `Start the quiz` ElevatedButton opens S2 with default preferences.
- Secondary `How it works` TextButton opens S4 without a result.
- Use a StatelessWidget; responsive illustration and Column / Padding / Stack layout. No fabricated counts, user reviews or fake statistics.

### S2 — Preferences / Build your ideal guy

A StatefulWidget owns the draft form state and an optional currently expanded help panel. Display a single continuous form in a ListView, divided into readable sections, with a progress indicator based on completed valid criteria (not a fake progress bar). Keep choices unselected or broad by default; a calculate button stays enabled when default values are valid.

| Field | Control and values | Default | Validation |
|---|---|---|---|
| Optional nickname | TextField / TextFormField, max 24 characters | Empty | Trim; optional; no personal data required |
| Partner age | RangeSlider, integers 18–80 | 18–80 | Minimum ≤ maximum; both adult |
| Minimum height | RadioListTile: Any, 170+ cm, 180+ cm, 190+ cm | Any | One valid option |
| Minimum annual income | RadioListTile: Any, $40k+, $80k+, $150k+ | Any | One valid option; USD labels for the fictional scale |
| Education | RadioListTile: Any, bachelor's+, postgraduate | Any | One valid option |
| Lifestyle / interests | CheckboxListTile: fitness, travel, creative hobbies, similar social habits | None | Independent optional selections |
| Relationship goals | RadioListTile: Any, committed relationship, marriage-minded | Any | One valid option |
| Optional preference rule | Checkbox: “Must share all my selected interests” | Off | Disabled if fewer than 2 interests; reset to false when count falls below 2 |

Inputs reflect preferences, not judgments about real people. Do not offer race, ethnicity, religion, disability, or other sensitive demographic filters; do not add weight or attractiveness ratings. A user's own age or identity is not needed.

Use `onChanged` to update state immediately. The explicit age range and numerical choices are always visible as accessible text. The preferences summary updates as inputs change. `Reset` restores defaults and requests confirmation if the form was edited. `Calculate my result` validates the draft, creates an immutable `Preferences` snapshot, calculates the result with a pure Dart service and opens S3. The back button preserves the draft while S2 remains on the stack.

### S3 — Results / The cat food reveal

- Receive `CalculationResult` and `Preferences` through the screen constructor; no calculation logic in layout widgets.
- Show a short staged reveal with a food bag illustration, then both `Illustrative match score: X.X%` and `Cat Lady score: Y.Y%` (sum = 100.0%). Never label either as a real-world probability.
- Render 0–10 filled cat food bags in a GridView with up to ten visible slots; use subdued empty slot outlines. A count caption such as `7 / 10 bags` remains visible. Display a separate cat mascot based on result tier.
- Use original nonjudgmental tier captions, e.g. “Open to possibilities”, “A selective little list”, “The cat pantry is growing”, “Fully stocked cat pantry”.
- Gesture interaction: wrap an illustrated food bag in GestureDetector or InkWell; single tap triggers a brief scale/squash animation and a text reaction; double tap triggers a different cat reaction; long press opens an explanatory bottom sheet with a semantic accessible button alternative. Gestures are for visual feedback, not required to navigate or access data.
- `See the math` opens S4 carrying the result object. `Edit preferences` pops back to the existing S2 state. `Share result` opens the device's share sheet with the two scores, bag count and a fictional-score disclaimer. `Start over` returns to S1 without accidentally adding duplicate routes.
- Provide reduced-motion handling (skip the reveal when animations are disabled), accessible textual equivalents and screen-reader-friendly semantics. Use a StatefulWidget for the local reveal / interaction state; core score remains immutable.

### S4 — How it works / Score breakdown

- A StatelessWidget accepting an optional `CalculationResult` constructor argument; when opened from Home, show the model explanation without personalized data; when opened from S3, list the selected criterion factors with their labels and multipliers.
- Use a ListView or ListView.builder for factor rows, plus formula, bag rule, assumptions, rounding and the entertainment disclaimer. Explain that the factors were designed by the team and are not demographic measurements.
- Include an example and `Back` TextButton / app bar back action that calls `Navigator.pop(context)`.
- All important information can be read without tapping illustrations or relying on color.

## 4. Navigation architecture

Route names are stable constants; use `MaterialPageRoute` with `RouteSettings(name: ...)` and typed constructors, not a routing package. Flutter's `Navigator.push` and `Navigator.pop` are explicitly required by the tutor.

```mermaid
flowchart TD
    H[Home /] -->|Navigator.push: defaults| Q[Preferences /preferences]
    H -->|Navigator.push: null result| B[How it works /about]
    Q -->|Validate and calculate; push Preferences + CalculationResult| R[Results /results]
    R -->|Push CalculationResult| B
    B -->|Navigator.pop| P[Previous screen: Home or Results]
    R -->|Navigator.pop| Q
    Q -->|Navigator.pop| H
    R -->|Navigator.popUntil first route| H
    R -->|Native share sheet| S[OS share service]
```

Textual routing map (also usable in a printed report):

| From | Trigger | To | Data / behavior |
|---|---|---|---|
| Home | Start quiz | Preferences | Defaults, or explicitly passed initial Preferences |
| Home | How it works | About | No result |
| Preferences | Calculate | Results | Immutable Preferences + CalculationResult |
| Results | See the math | About | CalculationResult with individual factors |
| About | Back | Calling screen | Pop, preserve state |
| Results | Edit | Preferences | Pop, keep current draft |
| Preferences | Back | Home | Pop |
| Results | Start over | Home | Pop until first route |
| Results | Share | OS share sheet | Generated text; no nickname by default |

Every screen has a normal platform back path. Do not duplicate Home or rebuild the form when editing a result. Rapid double taps on Calculate must not push duplicate Results routes.

## 5. Data model and state management

Use typed, immutable Dart data classes with final fields, enum choices, value equality where helpful, defensive copies of collection fields and documented constructors. No state-management dependency is necessary: use `setState` for the form, reveal and interactions; extract reusable stateless components. Dispose controllers and animations and guard asynchronous UI operations with `mounted`.

| Model | Fields / responsibilities |
|---|---|
| `Preferences` | optional `nickname`, `minAge`, `maxAge`, enum `minHeight`, enum `minIncome`, enum `education`, immutable `Set<Interest>`, enum `relationshipGoal`, `requireAllInterests`; default factory; copyWith; validation |
| `CriterionFactor` | stable criterion ID, human-readable label, chosen value label, double multiplier (0–1) |
| `CalculationResult` | preference snapshot, immutable list of factors, match score in integer tenths of a percent, Cat Lady score in integer tenths, integer `bagCount` (0–10), `ResultTier`; optionally expose formatted score getters |
| `ResultTier` | open, selective, growingPantry, fullyStocked; label, mascot asset key and reaction copy |
| `ScoreCalculator` | pure deterministic function `calculate(Preferences) -> CalculationResult`; validates inputs, builds factors, applies formula and tier mapping |
| `ShareService` | format and share text with the native platform; injected interface or testable wrapper; no network submission by the app |

Local state is not persisted in P0. Going back in the current navigation stack preserves form selections, but a process restart resets them. If history is added under P1, default to session-only history without collecting identity; describe any persistence before implementing it.

## 6. Scoring model (fictional, version 1)

The percentages are deliberately invented entertainment scores, not empirical population probabilities. The score model uses monotonic, independently assigned weights purely as a design convention. Do not imply real-world independence between age, income, education or other preferences. No external dataset is required, and no LLM calculates the result.

For each criterion, multiply the corresponding factors in this table. A neutral or unset preference contributes 1.0. All selections are deterministic.

| Criterion | Factor(s) |
|---|---|
| Age range | 0.20 + 0.80 × ((maxAge − minAge + 1) / 63); adult inclusive reference interval 18–80 |
| Minimum height | Any 1.00; 170+ 0.80; 180+ 0.55; 190+ 0.25 |
| Annual income (USD) | Any 1.00; $40k+ 0.85; $80k+ 0.55; $150k+ 0.25 |
| Education | Any 1.00; bachelor's+ 0.75; postgraduate 0.50 |
| Interests | n = selected count. If n = 0, factor 1.00. Otherwise 0.90^n when requireAllInterests is false; 0.75^n when true. This is a checklist strictness weight, not a literal probability of matching any/all interests. |
| Relationship goal | Any 1.00; committed 0.80; marriage-minded 0.70 |
| Nickname | No effect |

Algorithm (Dart-style pseudocode):

```text
rawMatch = 100 × product(factors)
matchTenths = round(clamp(rawMatch, 0, 100) × 10)
catTenths = 1000 − matchTenths
bagCount = clamp(ceil(catTenths / 100), 0, 10)
matchPercent = matchTenths / 10
catPercent = catTenths / 10
```

Calculate bag count and tier from the displayed rounded scores to avoid contradictory labels. Both percentages have one decimal place and sum to exactly 100.0%. Each bag represents up to ten percentage points of the complementary score; the display rounds up to a whole bag (0% = 0 bags, 0.1–10.0% = 1 bag, 10.1–20.0% = 2 bags, 90.1–100% = 10 bags). The bag count is a visual gag and not a literal number of cats or bags required.

| Bags | Tier | Suggested copy |
|---|---|---|
| 0–2 | Open | Open to possibilities |
| 3–5 | Selective | A selective little list |
| 6–8 | Growing pantry | The cat pantry is growing |
| 9–10 | Fully stocked | Fully stocked cat pantry |

Worked example: age 25–35 gives 0.33968; 180+ cm gives 0.55; $80k+ gives 0.55; education Any gives 1; two interests with require-all off give 0.81; goal Any gives 1. Product × 100 ≈ 8.322%, displayed match score 8.3%, Cat Lady 91.7%, ten bags. Unrestricted defaults yield 100.0%, 0.0%, zero bags. This means “zero fictional restrictions”, not that a partner is guaranteed. Strict settings may round to a 0.0% match score, which must not be described as impossibility in real life.

## 7. Art direction and custom asset production

### 7.1 Visual identity

An original, polished 2D cozy editorial / sticker-book aesthetic: warm cream paper background, dark espresso typography, dusty rose accent, muted sage for secondary highlights, playful hand-drawn ink outlines. Think independent illustrated mobile app rather than a generic Material dashboard. Use asymmetrical but orderly illustrations, consistent line weights, deliberate negative space, tactile details and readable typography. No imitation of specific existing characters, influencer identity, brand or copyrighted food packaging.

| Token | Suggested value |
|---|---|
| Cream / background | `#FFF6E8` |
| Espresso / text | `#302321` |
| Rose / primary accent | `#B84661` |
| Light blush / surfaces | `#F5DCE1` |
| Sage / decorative accent | `#92AB95` |
| Paper / neutral surface | `#FFFCF6` |

Use a consistent spacing scale (4, 8, 12, 16, 24, 32), 16–24 dp corner radii where appropriate, minimum 48×48 dp touch targets and a readable system font or bundled openly licensed font with license. Use cream on dark rose for buttons only after contrast testing; avoid low-contrast sage text. Target 4.5:1 normal-text contrast and do not rely on color alone. No third-party logos, fake handwritten labels, gradients everywhere, emojis as replacement for hero art, or excessive pills/cards. No text baked into image assets: all app copy, scores and controls must remain Flutter text.

### 7.2 Required asset manifest

Generate each asset separately using OpenAI image generation; maintain one coherent visual reference across calls. The image-generation interface must produce actual raster illustrations, not HTML rendered to PNG, stock photos, placeholder SVGs or programmatically drawn substitutes. Basic cropping, resizing, alpha verification and lossless optimization are permitted after generation. The app uses local Flutter `Image.asset` paths. Final files are committed to the repository; raw generations and prompts are archived or linked in AI evidence. The table lists target deliverable dimensions, not mandatory generation-tool dimensions; resize/crop after generation without distorting proportions.

| ID / destination under `assets/` | Target size | Alpha | Purpose |
|---|---:|---|---|
| `illustrations/cat_hero.png` | 1024×1024 | Transparent | Home mascot |
| `illustrations/cat_food_bag.png` | 512×512 | Transparent | Repeated filled bag unit on Results |
| `illustrations/cat_open.png` | 768×768 | Transparent | Tier 0–2 reaction |
| `illustrations/cat_selective.png` | 768×768 | Transparent | Tier 3–5 reaction |
| `illustrations/cat_pantry.png` | 768×768 | Transparent | Tier 6–8 reaction |
| `illustrations/cat_stocked.png` | 768×768 | Transparent | Tier 9–10 reaction |
| `backgrounds/paper_pattern.webp` | 1024×1536 | Opaque | Quiet cream background, optional per screen |
| `illustrations/cat_reaction.png` | 768×768 | Transparent | Double-tap mascot reaction; optional if existing tier art can support it |
| `branding/app_icon.png` | 1024×1024 | Opaque | Launcher icon source, centered with safe padding |

Implement the empty bag slot using a simple Flutter outline/opacity variant of the filled bag; no need to generate ten individually different bag images. Verify transparency by viewing over dark and cream backgrounds; reject checkerboards baked into pixels, duplicate objects, inconsistent mascot anatomy, unreadable marks and unintended text. Maintain consistent bag proportions and visual weight across the grid. Optimize image files for mobile (aim under 3 MB total for required artwork if feasible without visible loss); use explicit display dimensions and cache appropriately. Configure assets in `pubspec.yaml`; avoid remote dependencies for illustrations.

### 7.3 Image-generation prompt pack

Use this shared art direction prefix on each independent call:

> Original 2D cozy editorial illustration for a polished illustrated mobile app called Cat Lady. Clean, consistent medium-weight espresso ink outlines, softly rounded geometric silhouettes, warm cream, dusty rose, muted sage, flat matte colors, subtle paper texture only where suitable. Charming expressive cream-colored cat with one dusty-rose ear patch, a tiny dark nose, and a gently curved tail; preserve mascot anatomy and proportions across all images. Independent original character, not a known cartoon or brand. No typography, no letters, no watermarks, no UI mockup, no photorealism, no 3D render. Compose with generous safe padding.

Add the following suffix to the shared prefix, one generation per asset:

| Asset | Generation instruction |
|---|---|
| Hero | Single seated mascot, looking curious at one small dusty-rose cat food bag beside it, subtle mischievous smile, clear centered silhouette, genuine transparent background. |
| Food bag | One isolated upright paper kibble pouch, front-facing with slight stylized side gusset, dusty rose body, cream panel with a simple dark paw-print symbol, folded sealed top; crisp silhouette, no cat, no shadow beyond object, genuine transparent background. |
| Open | Same mascot lounging comfortably with relaxed expression and curved tail, no food bags, transparent background. |
| Selective | Same mascot sitting upright with one raised eyebrow and curious head tilt, no food bags, transparent background. |
| Pantry | Same mascot peeking over a low plain pantry box, playful expression, no separate food bags, transparent background. |
| Stocked | Same mascot proudly sitting in a simple cozy cardboard pantry box, tiny celebratory gesture, no additional food bags, transparent background. |
| Reaction (optional) | Same mascot surprised in a cheerful way with both paws lifted, full silhouette, transparent background. |
| Pattern | Vertical seamless-looking cream paper field with extremely sparse tiny rose/sage paw marks and abstract dots near edges; large blank center; quiet enough for dark text; no cats or letters; opaque background. |
| Icon | Single recognizable mascot head with cream fill and rose ear patch on a solid muted rose or cream square background; centered large shape, 20% clear padding, no words, opaque background. |

Generate the hero first as the reference for the subsequent mascot assets. If image generation is not available in the coding environment, request the actual images from the team or use a ChatGPT image-generation session with these prompts. Do not invent evidence of image generation. Temporary development placeholders are allowed only when clearly identified in the repository and never presented as finished art; the final visual acceptance gate remains blocked until real assets are supplied.

## 8. Technical architecture and repository structure

Use current installed stable Flutter/Dart tooling, Material 3, sound null safety and pure Dart scoring. Verify package compatibility with `flutter --version`, `flutter pub add share_plus` and package documentation rather than guessing versions. Pin resolved application dependencies through the committed `pubspec.lock`. Use `share_plus` for text sharing via the native platform; handle unsupported platforms or failures with a visible message and an optional copy-to-clipboard action. Sharing must be voluntary and must not upload data from the app automatically.

```text
cat_lady/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── theme/app_theme.dart
│   │   └── navigation/app_routes.dart
│   ├── models/
│   │   ├── preferences.dart
│   │   ├── criterion_factor.dart
│   │   └── calculation_result.dart
│   ├── services/
│   │   ├── score_calculator.dart
│   │   └── share_service.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── preferences_screen.dart
│   │   ├── results_screen.dart
│   │   └── about_screen.dart
│   └── widgets/
│       ├── illustrated_background.dart
│       ├── preference_section.dart
│       ├── food_bag_grid.dart
│       ├── score_reveal.dart
│       └── factor_tile.dart
├── assets/
│   ├── illustrations/
│   ├── backgrounds/
│   └── branding/
├── test/
│   ├── score_calculator_test.dart
│   ├── preferences_validation_test.dart
│   ├── navigation_test.dart
│   └── results_widget_test.dart
├── docs/
│   ├── project_specification.md
│   ├── AI_INTEGRATION_REPORT.md
│   ├── APPLICATION_SCREENSHOTS_REPORT.md
│   ├── ai_evidence/
│   └── screenshots/
├── android/ and ios/ (Flutter-generated platform projects)
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
└── README.md
```

Screens orchestrate interactions; widgets present reusable UI; models hold typed values; services implement calculation and platform integration. Avoid all logic in main.dart or oversized screens. Theme defines colors and typography centrally. Use `SafeArea`, `LayoutBuilder`, constrained content width on larger phones, flexible text, and `MediaQuery` accessibility settings. No unnecessary runtime API or backend. Ensure the app works with airplane mode after installation.

## 9. Functional requirements and acceptance criteria

| ID | Priority | Requirement | Acceptance |
|---|---|---|---|
| FR-01 | P0 | Home screen | Start and About buttons route correctly; disclaimer visible |
| FR-02 | P0 | Input form | Required Flutter controls appear; callbacks update visible state; only valid age/enum/interest data enters calculation |
| FR-03 | P0 | Pure scoring | Same input yields same result; default and strict cases pass tests; both percentages sum to 100.0 |
| FR-04 | P0 | Results view | Shows two scores, accurate bag count, correct tier and original mascot; grid works with 0–10 bags |
| FR-05 | P0 | Custom gestures | Tap, double tap and long press give distinct feedback; accessible alternative available |
| FR-06 | P0 | Typed navigation | Push/pop flows preserve form state and pass Preferences/CalculationResult through constructors; no duplicate routes |
| FR-07 | P0 | Explanation | Formula, illustrative assumptions and per-criterion factors accessible via both entry points |
| FR-08 | P0 | Native share | Device share sheet opens with correct text; cancellation and errors do not crash; no nickname by default |
| FR-09 | P0 | Assets | Required genuine custom images bundled and rendered offline through Image.asset; no broken file references |
| FR-10 | P0 | Reset/recalculate | Reset defaults; back/edit changes result when recalculated; start over returns to clean Home |
| FR-11 | P0 | Accessibility/responsiveness | No clipping or overflow at representative 360 dp and 412 dp widths, large text, or short viewport; scroll works; controls labeled; reduced motion respected |
| FR-12 | P1 | Optional history/image sharing | Only after required scope is validated; preserve privacy and explain changes |

### Non-functional acceptance

- No errors from `flutter analyze`; formatting consistent with `dart format`.
- `flutter test` passes; Android debug APK builds and installs on an emulator or physical device.
- No unexpected errors on screen transitions or repeat calculations; no red overflow warnings.
- No required runtime network, account, secret or permission beyond what platform plugins genuinely need.
- Local assets optimized and correctly licensed; font licensing recorded if bundled.
- No false claims about real probabilities, AI accuracy, or completed tests. Do not claim iOS tested without evidence.

## 10. Validation and test plan

| Test | Expected result |
|---|---|
| Default unrestricted preferences | 100.0% / 0.0%, 0 bags, open tier |
| Worked example from §6 | 8.3% / 91.7%, 10 bags, fully stocked |
| Tightest legal adult range + strictest options | Finite result in range; correct complementary sum and bag count; no impossibility claim |
| Age boundaries 18/80, equal min/max | Valid; out-of-range or reversed values rejected by model validation |
| Height/income/education stricter, everything else fixed | Match score cannot increase; Cat Lady score cannot decrease |
| Add interest or enable require-all with at least 2 selected | Match score cannot increase; requirement resets if fewer than 2 remain |
| Bag thresholds | 0, 0.1, 10.0, 10.1, 90.0, 90.1 and 100.0 map to correct counts |
| Tier thresholds | 2/3, 5/6, 8/9 boundaries select correct tier |
| Mutability | Changing a draft cannot alter a previously calculated result |
| Widget navigation | Home → quiz → results → about → results → quiz; selections preserved; start over clears route stack |
| Input and reset | Radio/checkbox changes, nickname limit, validation and reset confirmation work |
| Gesture and scroll | Tap, double tap, long press respond; bag grid and form remain scrollable without overflow |
| Native sharing | Correct payload with disclaimer; tested on Android; cancellation returns safely; failure path covered via fake service |
| Accessibility | Screen reader labels, tap targets, contrast, large font and reduced-motion behavior verified |
| Offline / assets | Airplane mode still allows quiz, calculation and art rendering; native external apps may require network independently |

Run and record exact commands and observed results in the README or a validation log:

```sh
flutter doctor -v
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```

An emulator/device run and actual share-sheet check are manual validation steps, not replaced by unit tests. Capture screenshots from the running application only.

## 11. Four-week work plan and pair collaboration

Proposed allocation; replace with actual names and agree together before work. Both students must understand the entire project and contribute authentic commits. Codex may accelerate coding, but neither student should submit unreviewed generated code or fabricate authorship.

| Week | Student A proposed lead | Student B proposed lead | Shared checkpoint |
|---|---|---|---|
| 1 | Project skeleton, models, scoring design | UI wireframes, art direction, asset generation | Finalize spec; agree on factors and route map; initialize public repo |
| 2 | Score service, form state/validation, unit tests | Home and About screens, reusable widgets, theme | Connect typed navigation; review each other's PRs |
| 3 | Results logic, share integration, navigation tests | Results artwork, animations, gestures, responsive layout | End-to-end Android test and manual visual QA |
| 4 | Fix logic/test issues, README and build verification | Screenshot report, asset evidence and UI refinements | Complete AI report, actual contribution log and oral rehearsal |

Use short feature branches (`feature/scoring`, `feature/preferences`, `feature/artwork`, etc.), meaningful commits, pull requests and mutual review. Keep the GitHub history truthful; do not have the agent forge multiple authors or rewrite the history to manufacture collaboration. Public repository must contain source, local asset bundles and configuration, but no API keys, private notes, signing keys or personal user data.

## 12. Required school deliverables

### D1. Formal project specification

This PRD is the proposed specification. Complete team names and repository reference, review the architecture and scoring choices, export to the required submission format if the tutor specifies one. Keep the final app and spec consistent; document actual deviations rather than hiding them.

### D2. Public GitHub repository

Include `lib/models`, `lib/widgets`, `lib/screens`, services, assets, pubspec.yaml, lockfile, tests, platform configuration and README with prerequisites, build/run steps, route diagram, model disclaimer and authentic team contribution summary. Create and publish the repository only with team authorization. Insert the genuine public URL in deliverables.

### D3. AI Integration Report

Create `docs/AI_INTEGRATION_REPORT.md` with the exact title “AI Integration Report”. Include at least two actual AI tool usages (recommended: scoring implementation, widget/navigation implementation, plus image generation as an additional case). For each, document:

1. Tool/model and date, purpose and exact prompt submitted.
2. Raw AI output (code or text artifact, not reconstructed later); preserve full raw output in `docs/ai_evidence/` where appropriate. For generated art, save the raw image or its durable reference and prompt as supplementary evidence.
3. Critical evaluation: what worked, errors/risks, what the team actually changed, why, and before/after examples or commit links.
4. Validation: actual test commands, results, edge cases, manual findings and reviewer name. Distinguish an AI suggestion from verified student work.

Do not pre-write invented bugs, fake tool logs or pretend that output was human-reviewed. Create a report template early, fill it only with genuine evidence during development. This PRD and kickoff prompt are themselves AI-assisted planning artifacts and may be documented as additional instances.

### D4. Application Screenshots Report

Create `docs/APPLICATION_SCREENSHOTS_REPORT.md` with actual emulator/device captures for all four screens. Required coverage: Home; Preferences (multiple scroll positions if necessary); Results with nonzero bags; About with result factors. Additional valuable shots: zero-bag result, long-press explanation, native share sheet, About from Home. Each entry includes screen name, actual screenshot, components, input/gesture events, navigation trigger, data passed, and any relevant accessibility behavior. Record device/emulator and capture date. Mockups are not submission screenshots.

### D5. Oral presentation preparation

Proposed sequence: explain the idea and fictional scoring; introduce models and directory structure; demonstrate form, result, bag gesture, About, back/edit, and sharing; explain division of work and AI validation. Both students should be prepared to explain why stateful vs stateless widgets were used, how `setState` rebuilds affected UI, why immutable constructors are used to pass data, how `Navigator.push/pop` works, how callbacks/gestures are wired, why scoring is separated from widgets, how `Image.asset` resolves files, and which tests substantiate the claims.

## 13. Teacher rubric traceability

| Tutor requirement | Concrete implementation / evidence |
|---|---|
| At least 3 distinct screens | 4: Home, Preferences, Results, About |
| Modular models/widgets/screens | Repository structure in §8 |
| StatelessWidget and StatefulWidget | Home/About vs Preferences/Results |
| Row, Column, Stack, Padding, Container | Form sections, hero layout, reveal composition, factor rows |
| TextField, RadioButton, Checkbox, action buttons | Nickname, enum radio tiles, interests/all toggle, TextButton/ElevatedButton |
| onPressed, onChanged, onTap | Buttons, form controls and bag gesture callbacks |
| Advanced touch interaction | GestureDetector tap/double tap/long press, animated feedback and accessible alternative |
| Local media, icons, themes | Image.asset, Material vector Icons and centralized app theme |
| ListView/GridView | Scrollable form and factor breakdown; bag collection grid |
| Navigator.push / Navigator.pop + data models | Explicit route map and typed Preferences/CalculationResult constructors |
| Device/third-party API or platform service | Native share sheet through share_plus |
| Responsive/accessibility | §7 and FR-11; test evidence |
| AI transparency and team validation | AI report, raw evidence, review and real test outputs |
| Screenshot report | Captured four-screen documentation |
| Collaboration and presentation | Genuine two-student commits and peer review; oral prep |

## 14. Risks, decisions and definition of done

| Risk | Mitigation |
|---|---|
| Fictional numbers mistaken for dating statistics | Prominent entertainment disclaimer on Home, Results, About and shared payload; no empirical language |
| Asset generator inaccessible in Codex | Use ChatGPT image generation or team-provided files; keep genuine art gate explicit |
| Inconsistent artwork | Reference first mascot, generate individual assets, review visual consistency and alpha |
| Package incompatibility | Inspect installed Flutter and compatible share_plus version; verify on actual target |
| Scope creep | Prioritize P0; no backend, analytics, profiles or unnecessary architecture |
| AI code defects / collaboration concerns | Pure tests, peer review, genuine logs and commits; report real refinements |

P0 is complete only when the four screens work offline, results and gestures are validated, native sharing is demonstrated, genuine custom art is bundled, source is modular and builds, and all four required submission artifacts are truthful and aligned. The public repository and team names are pending; image generation, code implementation, actual tests, screenshots and GitHub publication have not yet been performed by this specification.

## 15. Revised implementation decisions, 7 December 2026

The initial specification above is retained as the planning record. The following project-owner revisions define the current presentation and workflow.

- Home has one action, Start the quiz. The separate How it works route and its entry points were removed. The result keeps its direct bag-explanation sheet and accessible explanation button.
- Preferences is a seven-question flow within one route. Each question gets a separate screen, with Next and Back controls and alternating cream and deep burgundy generated paper backgrounds. The inline checklist card was removed. Returning from Results preserves the answers and current question.
- Minimum income uses a four-position slider. The choices, default, dollar labels and scoring weights are unchanged.
- Question transitions, the welcome animation, and the result reveal use brief motion effects with reduced-motion alternatives.
- The visible disclaimer and native share text use sentence punctuation without em dashes. The fictional-score meaning, rounding rules and privacy behavior remain as specified.

## 16. Phone-audit build revisions, 7 December 2026

- Age starts the quiz. The nickname question and nickname storage were removed. Smoking and drinking now share a dedicated question, so the quiz still has seven questions. Each habit is an independent preference with mutually exclusive choices.
- Height uses an integer slider from 150 through 200 cm. The fictional weights are 1.00 at 150 cm, 0.80 at 170 cm, 0.55 at 180 cm, 0.25 at 190 cm, and 0.20 at 200 cm. Intermediate values use linear interpolation.
- Each explicitly chosen smoking or drinking preference multiplies the existing lifestyle and interests weight by 0.90. Both sides of each choice use the same weight, and the Any setting is neutral. Requiring all selected interests still needs at least two interests.
- Relationship choices are Open to anything (1.00), Short-term fun (0.80), Long-term relationship (0.80), and Marriage (0.70).
- Results present the two fictional scores as playful likelihood messages with the fictional-score disclaimer. The bag grid is borderless and Go home clears the in-memory draft.
- The welcome and result cats bob gently, filled bags wiggle, and primary buttons ease inward and spring back. Reduced-motion settings suppress those effects.

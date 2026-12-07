# Validation and development timeline

Times are local to Tunis (UTC+1) on 7 December 2026. File creation and Git checkpoint times mark observed milestones. The intervals include pauses and overlapping work. Git timestamps record the actual commits.

| Milestone | First observed artifact | Git checkpoint | Elapsed |
| --- | --- | --- | --- |
| Flutter scaffold and specification | 07:49:57 | 07:54:16 · `ef8948f` | 4m 19s |
| Immutable models, scoring and unit tests | 07:51:10 | 07:54:18 · `4e4ccdc` | 3m 08s |
| Screens, app navigation, motion and sharing | 07:52:54 | 08:03:53 · `3919b01` | 10m 59s |
| Artwork, visual inspection, revisions and launcher assets | 07:49:25 | 08:04:13 · `306aa62` | 14m 48s from first output |
| Score accessibility and widget-test cleanup | 08:12:42 | 08:16:29 · `b48b987` | 3m 47s |
| App and share copy punctuation | 08:33:29 commit | 08:33:29 · `b11625c` | No separate start logged |
| Seven-question quiz and reveal polish | Before 08:41 | 08:43:03 · `616bb94` | No separate start logged |
| Alternating burgundy paper asset | Before 08:41 | 08:43:04 · `317dad8` | No separate start logged |
| Phone-audit refinements | 08:48:48 observed review start | 08:55:43 · `3eb5d0c` | 6m 55s |

The hero generation took approximately 47 seconds. Open and Selective required a second generation each. To view every checkpoint with its exact timestamp, run `git log --reverse --format="%h %cI %s"`.

## Command results

| Command | Observed result |
| --- | --- |
| `flutter doctor -v` | Exit 0. Flutter 3.47.2, Dart 3.13.2. Android SDK license warnings and missing Windows desktop C++ tools were reported. |
| `flutter pub get` | Exit 0. Dependency resolution succeeded with share_plus 13.3.1. |
| `dart format lib test` | Exit 0. Dart formatting applied to source and tests. |
| `flutter analyze` | Exit 0. No issues found. The first full command took 41.6s. The approved audit build passed `flutter analyze --no-pub` with no issues. The analyzer reported 14.6s. |
| `flutter test --reporter expanded` | Exit 0. All 21 tests passed on the approved build. The final test command took 26.1s. |
| `flutter build apk --debug` | Exit 0. The approved build used `flutter build apk --debug --no-pub` after dependency resolution. It took 51.1s, with 42.2s in Gradle. The first attempt stopped after 320.4s when the Windows drive filled during SDK Platform 35 installation. After clearing regenerable HTTP package cache entries, Gradle installed Platform 35 and CMake and built a debug APK. |

## Accessibility and platform checks

The core palette was checked with the WCAG luminance calculation. Espresso on cream is 14.12:1, muted espresso on cream is 6.83:1, and paper on the primary rose fill is 6.03:1. Widget tests cover the Results screen at 360 and 412 dp, a 560 dp viewport, 165% text scaling, reduced-motion mode and selected semantics labels. Full TalkBack navigation and an iOS device run remain pending.

The approved APK installed successfully on the connected Android 16 phone (model 23117RA68G). Android recorded the update at 08:56:28. The owner approved the phone build before submission preparation.



## Approved-build presentation captures

On 7 December 2026 the approved APK ran on the Pixel 7a emulator (Android 17) with airplane mode enabled and Wi-Fi disabled. The flow verified the 97.7% Cat Lady and 2.3% dream-partner result with ten bags, the default zero-bag result, the long-press explanation, the native Android chooser, and Back navigation to the previous question. The successful capture pass took 143.2s. See the [original Android captures](screenshots/) and [presentation evidence](APPLICATION_SCREENSHOTS_REPORT.md).

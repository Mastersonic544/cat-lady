<div align="center">
  <img src="assets/branding/app_icon.png" width="92" alt="Cream cat mascot on a dusty rose background">
  <h1>Cat Lady</h1>
  <p><strong>A little dating math. A lot of cat food.</strong></p>
  <p>An illustrated Flutter quiz that turns your imaginary partner checklist into a pantry of zero to ten cat food bags.</p>
  <p><a href="#run-on-android">Run on Android</a> · <a href="docs/screenshots/">All screenshots</a> · <a href="#project-files">Project files</a></p>
</div>

## In the app

| Welcome | Height slider | Lifestyle | Pantry reveal |
| :---: | :---: | :---: | :---: |
| <a href="docs/screenshots/01-home.png"><img src="docs/screenshots/01-home.png" width="170" alt="Cat Lady welcome and Start the quiz button"></a> | <a href="docs/screenshots/03-height.png"><img src="docs/screenshots/03-height.png" width="170" alt="Height slider on burgundy paper"></a> | <a href="docs/screenshots/06-lifestyle.png"><img src="docs/screenshots/06-lifestyle.png" width="170" alt="Smoking and drinking preferences"></a> | <a href="docs/screenshots/09-results.png"><img src="docs/screenshots/09-results.png" width="170" alt="Two fictional scores and an illustrated ten-bag pantry"></a> |

Seven questions cover age, height, income, education, smoking and drinking habits, interests, and relationship goals. Answers stay in the current quiz when you go back or edit a result. The reveal includes a tier mascot, tactile bag reactions, and optional native sharing. **Scores are fictional**, and the quiz works offline.

## Run on Android

Use Flutter 3.47.2 with Dart 3.13.2, the Android SDK, and a connected phone or emulator.

```sh
flutter pub get
flutter run -d DEVICE_ID
```

| Task | Command |
| --- | --- |
| List devices | `flutter devices` |
| Analyze and test | `flutter analyze` and `flutter test` |
| Build a debug APK | `flutter build apk --debug` |

The APK is written to `build/app/outputs/flutter-apk/app-debug.apk`. The approved build passed 21 automated tests. Android was verified on an emulator and installed on a physical phone. iOS runtime verification is pending.

## Project files

| Location | Contents |
| --- | --- |
| `lib/` | Typed preferences, deterministic scoring, widgets, and Android sharing integration |
| `assets/` | Original local artwork, paper backgrounds, and launcher icon |
| `test/` | Scoring, navigation, accessibility, sharing, and motion |
| `docs/` | [Requirements](docs/project_specification.md) · [Screenshot report](docs/APPLICATION_SCREENSHOTS_REPORT.md) · [AI usage](docs/AI_INTEGRATION_REPORT.md) · [Validation and Git timeline](docs/VALIDATION.md) |

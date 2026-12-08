# Project memory and working rules

## Read this first

This file is the persistent project note for `C:\Users\khubun\Desktop\Flutter SBTC17`. Read it before doing work in this folder and update it when the user authorizes changes that affect the project status or its rules.

## User's rule: do not change the project without permission

- The user explicitly said not to create or modify the app/project without their authorization.
- Treat this as a strict project-wide rule. Do not edit, create, delete, rename, reformat, generate, or otherwise change app/project files unless the user clearly authorizes that specific work.
- Reading and explaining the existing project is okay. Before any project change, wait for clear authorization. Do not assume an earlier request to inspect or discuss the project also authorizes code changes.
- This `AGENTS.md` memory was created because the user explicitly asked for a persistent note. Its creation does not authorize other project changes.
- Do not run commands that modify project files (including formatters, dependency updates, builds, code generation, or tests) unless the user asks for them.

## What this app is

The Flutter app is named **Career Guide** and is being refocused as a learning app for building Discord bots with Python and `discord.py`, with room for other supported languages later. The AI wording on the welcome screen is still marketing/UI text: no AI chat, AI API call, or automated career recommendation was found in the inspected Dart source.

## Current implementation (from source inspection)

- `lib/main.dart`: starts Flutter, attempts Firebase initialization, applies the theme/font, and displays the welcome screen with the robot image.
- `lib/pages/login_page.dart`: separate sign-in screen with username/email input, password reset, Google and Facebook sign-in flows, and a temporary hard-coded local test account (`learner` / `learner@example.com`, password `BotStudy1`) used only while Firebase is unavailable. The test account is not saved on the device. Real Firebase email sign-in is not configured; Firebase username lookup is not implemented.
- `lib/pages/register_page.dart`: separate Firebase email-registration screen; requires a password of at least 8 characters and at least one uppercase letter. Registration cannot complete until Firebase is configured.
- `lib/pages/app_loading_page.dart`: shows an animated skeleton before opening the app after sign-in or registration.
- `lib/pages/app_shell.dart`: provides four bottom-navigation destinations, keeps the selected page in an `IndexedStack`, and applies top safe-area spacing only to Home (other tabs use an AppBar).
- `lib/main.dart`: sets a consistent dark system-bar style and disables Android's translucent status-bar contrast scrim so it does not tint every page.
- `lib/pages/home_page.dart`: shows a sample dashboard, static XP/level/stats, and sample learning cards (including Discord Bot/Python). Tapping sample content shows a demo message.
- The Lessons, Rewards, and Profile tabs are placeholder pages.
- Shared widgets are in `lib/widgets/`; the app image is in `image/`; Mitr font files are in `assets/fonts/`.
- `test/widget_test.dart` contains a welcome-to-login widget test. It has not been run as part of this inspection.
- `deliverables/Career_Guide_File_Explanation_TH.md` documents file roles and current prototype limitations. `PROGRAM_FLOW_TH.md` and `PROGRAM_FLOW_SLIDE.svg` describe the intended flow; the Markdown flowchart displayed with garbled Thai encoding during inspection.

## Known gaps / verify before claiming completion

- No AI assistant/chat or actual automated career guidance was found in the inspected source.
- Lesson content and lesson progression are not implemented as a complete learning system; sample cards are demo UI.
- XP, level, statistics, and progress are static sample values; no persistence or real progress calculation was found.
- Rewards and Profile are placeholders.
- `android/app/google-services.json` is absent, and Firebase initialization catches configuration errors. Real Firebase sign-in and registration therefore do not work until a Firebase project and Android configuration are added.
- The temporary local test account is hard-coded and only for prototype UI testing; it must be removed before release. No account, password, or learning progress is persisted locally.
- The login UI accepts a username or email. In local test mode both supported sample identifiers work, but Firebase mode only authenticates by email. Safe username-to-account lookup needs a backend implementation.
- Google/Facebook provider configuration and platform setup remain unverified.
- No runtime test/build was performed for the recent UI/auth changes. A previous `flutter build apk` attempt failed in `:app:compileFlutterBuildRelease` with `Cannot invoke "java.io.File.exists()" because "parent" is null`; it has not been diagnosed yet.
- `lib/pages/app_shell.dart` has a title-list mismatch: index 0 is the Home tab but its title entry says “บทเรียน”. This is a source observation, not permission to fix it.
- The project flow document's Thai text showed an encoding issue in PowerShell output; investigate encoding only if the user asks to work on that document.
- `PLAN_NEXT_STEPS_TH.md` records the recommended implementation order and remaining work for this app.

## How to resume work

1. Read this file first.
2. Read the relevant source and documentation before describing or changing any feature; distinguish implemented behavior from mock/demo UI and intended flow.
3. Follow the user's no-changes-without-permission rule above. If the user authorizes a specific change, keep the scope to that request and report files changed and verification performed.
4. Keep this note factual. Update the status only after authorized work or a fresh inspection; don't claim unverified Firebase, social login, AI, or learning features work.

## Demo update (2026-12-08, authorized by the user)

This section replaces older statements above about static XP, sample cards, placeholder tabs, and the tab-title mismatch. The actual folder is `C:\Users\khubun\Desktop\razysbtc`.

- Two courses (Python / `discord.py`, JavaScript / `discord.js`), 4 lessons each, in `lib/data/courses.dart`. Exercise types: choice, fill-in, arrange lines.
- XP, level, daily streak, hearts, and achievements are in `lib/state/progress.dart`. Storage is `MemoryProgressStore` only: progress is lost when the app closes or on sign-out.
- Pages: Home, Lessons, lesson runner, Rewards, Profile (with sign-out).
- `flutter analyze` and `flutter test` were run after this work. Not yet run on a device or built as APK.
- The user wants Firebase for storage and is still signing up. Next: a Firestore `ProgressStore` (per user) once `android/app/google-services.json` exists.
- Git: commit, push, and release only after the user has tested the demo and says so.
- 2026-12-08: app renamed razybot, Android package `com.razybot`. Lesson documents (`lib/data/guides.dart`) and a dark redesign (`lib/theme.dart`) added; released as pre-release `v0.3.0-demo`. Project goal: teach Discord bots with connectable blocks, with code copy and later local bot running (not built yet).
- 2026-12-08: block builder tab (`lib/data/blocks.dart`, `lib/pages/builder_page.dart`) generates Python/JavaScript with a copy button; released as `v0.4.0-demo`. Blocks are not saved, and generated code has not been run against a real bot.

## Status at end of 2026-12-08 (v0.20.0-demo)

This section replaces older status statements above.

- Lessons: Python 17 plus chapter 0, JavaScript 11, read one step at a time. Placement check after first sign-in.
- Bots: drag-and-drop blocks that generate Python/JavaScript; a discord.py editor that runs inside the app (Chaquopy, Python 3.11) with a foreground service and notification.
- Accounts: Firebase email login, progress in Firestore `users/{uid}` (rules in `firestore.rules`). `android/app/google-services.json` is gitignored; get it from the Firebase console. Google sign-in was configured in Firebase on 2026-12-09 (v0.20.1) and is not yet confirmed on a device; Facebook sign-in was removed on 2026-12-09 (v0.20.2).
- Building needs Python 3.11 (`py -3.11`). `tool/gen_api.py` regenerates `assets/discord_api.json`.
- Tested on an emulator up to v0.19.0. Not tested: v0.20.0 on a device, a bot with a real token, password change, a real phone.
- Release only when the user says. Never open or commit `token,git.txt`.

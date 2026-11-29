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

The Flutter app is named **Career Guide**. Its welcome screen calls it an “AI Coach” for a professional learning journey. The project flow document describes an intended career-learning app with sign-in, a dashboard, lessons, rewards, and a profile. The AI wording is currently marketing/UI text: no AI chat, AI API call, or automated career recommendation was found in the inspected Dart source.

## Current implementation (from source inspection)

- `lib/main.dart`: starts Flutter, attempts Firebase initialization, applies the theme/font, and displays the welcome screen with the robot image.
- `lib/pages/login_page.dart`: email sign-up/sign-in, password reset, Google and Facebook sign-in flows, plus a demo path that opens the app without authentication. The flows call Firebase/plugin APIs but their working configuration has not been verified.
- `lib/pages/app_shell.dart`: provides four bottom-navigation destinations and keeps the selected page in an `IndexedStack`.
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
- `android/app/google-services.json` was not present during inspection, and Firebase initialization is written to catch configuration errors. Real Firebase authentication therefore remains unverified.
- Google/Facebook provider configuration and platform setup remain unverified.
- No runtime test/build was performed for this memory update.
- `lib/pages/app_shell.dart` has a title-list mismatch: index 0 is the Home tab but its title entry says “บทเรียน”. This is a source observation, not permission to fix it.
- The project flow document's Thai text showed an encoding issue in PowerShell output; investigate encoding only if the user asks to work on that document.

## How to resume work

1. Read this file first.
2. Read the relevant source and documentation before describing or changing any feature; distinguish implemented behavior from mock/demo UI and intended flow.
3. Follow the user's no-changes-without-permission rule above. If the user authorizes a specific change, keep the scope to that request and report files changed and verification performed.
4. Keep this note factual. Update the status only after authorized work or a fresh inspection; don't claim unverified Firebase, social login, AI, or learning features work.

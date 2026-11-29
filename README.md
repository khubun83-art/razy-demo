# razy-demo — Career Guide

This repository currently contains the Flutter **Career Guide** prototype from the Flutter SBTC17 project. The repository previously had a short description referring to a Discord bot demo; the source being published here is the Career Guide app.

## Current app scope

- Welcome screen and sample learning dashboard
- Email sign-up/sign-in and password reset flows using Firebase Authentication
- Google and Facebook sign-in integrations (provider configuration is required)
- Lesson, rewards, and profile navigation placeholders
- Sample learning cards and static XP/progress values

The “AI Coach” wording is currently UI text. AI chat, automated career recommendations, real lesson progression, and saved progress are not implemented yet.

## Run locally

Install Flutter, then run:

```sh
flutter pub get
flutter run
```

Firebase Authentication needs the project's Firebase configuration and provider setup. The login screen also includes a demo path to open the sample dashboard without signing in.

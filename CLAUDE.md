# CLAUDE.md

This file provides guidance to Claude Code when working with this repository.
It mirrors `AGENTS.md`; keep the two files in sync.

## 진행 중인 작업 — 먼저 읽을 것

**작업을 시작하기 전에 `HANDOFF_2026-12-04.md`를 반드시 읽고 이어서 진행하세요.**
(웹 배포 준비와 나중에 검토할 보안 항목이 정리되어 있습니다.)

반드시 지킬 것:
- **Firestore 규칙은 이 폴더에서 다루지 않습니다.** `daily-wordnote` 프로젝트의 규칙은 하나뿐이고, 원본은 `M:\MyProject777\logosflow\dailywordnote\firestore.rules`입니다(콘솔 게시본과 같음). 이 폴더에 `firestore.rules`를 다시 만들거나 `firebase.json`에 `firestore` 설정을 다시 넣지 마세요.
- 웹 배포는 `firebase deploy --only hosting`만 사용합니다.
- 커밋할 때 `git add -A`/`git add .`를 쓰지 마세요. 이번 작업과 무관한 변경(`.dart_tool/`, `build/`, `docs/.pdca-snapshots/` 삭제, `.bkit/`, `android/app/google-services.json`)이 섞여 있습니다. 인계 문서에 적힌 파일만 골라 커밋합니다.
- 사용자에게는 한국어로, 쉬운 말로 설명합니다.
- **이 섹션은 임시입니다.** 웹 배포까지 모두 끝나면 사용자에게 확인을 받은 뒤 이 "진행 중인 작업 — 먼저 읽을 것" 섹션 전체를 `CLAUDE.md`에서 지우세요. (인계 문서 `HANDOFF_2026-12-04.md`는 기록으로 남겨 둡니다.)

## Project Overview

AI Canaan Church (AI 가나안교회) is a Flutter cross-platform app for Korean non-attending believers. The current app shows public sermon content from the `daily-wordnote` Firebase project and provides a local prayer note feature.

All user-facing app text should remain Korean.

## Current Product Shape

- **오늘의 말씀**: shows the latest public sermon from Firestore `public_sermons`.
- **말씀 찾기**: searches and filters recent public sermons by keyword and region.
- **기도 노트**: stores personal prayer notes locally with `SharedPreferences`.
- No login is required in the current app.
- Supabase/Auth/AI generation code in older docs is legacy context, not the current app architecture.

## Development Commands

```bash
flutter pub get
flutter run
flutter run -d chrome

flutter analyze lib test
flutter test
dart format lib test

flutter build apk --release
flutter build ipa --release
flutter build web --release
```

Use `flutter analyze lib test` for normal app checks. Plain `flutter analyze` is configured to ignore legacy/import folders, but the app-owned source is `lib/` and `test/`.

## Backend and Data

The app uses Firebase, not Supabase.

- Firebase project: `daily-wordnote`
- Main collection: `public_sermons`
- Firestore config: `lib/firebase_options.dart`
- Android config: `android/app/google-services.json`
- Security rules: not in this repo. The single rules file for `daily-wordnote` lives in `logosflow/dailywordnote/firestore.rules`; `public_sermons` is public read, write only for admins of broadcast-approved churches.
- Indexes: `firestore.indexes.json` records the `public_sermons` indexes this app's queries need. It is a record only (not wired into `firebase.json`); create missing indexes in the Firebase console.

Expected `public_sermons` fields:

- `isPublic` (`bool`)
- `broadcastDate` (`Timestamp`)
- `churchName` (`String`)
- `region` (`String`)
- `pastor` (`String`)
- `title` (`String`)
- `bibleVerse` (`String`)
- `summary` (`String`)
- `application` (`String`)
- `devotionals` (`Map<String, String>`, optional)
- `sermonDate`, `createdAt`, `source`

The first screen intentionally loads the latest public sermon with `broadcastDate <= now`, not only a sermon whose date is today. This prevents old mock data from appearing when a recent sermon exists but no sermon was published today.

## Architecture

### Initialization Flow

`main.dart` initializes Firebase and Korean date formatting, then runs `AiCanaanChurchApp`.

`app.dart` registers providers and opens `MainScreen`.

### Layer Structure

- `models/` - Firestore and local data models
- `providers/` - `ChangeNotifier` state for sermons and prayer notes
- `services/` - Firestore and local persistence access
- `screens/` - full-page tab screens
- `widgets/` - reusable cards, strips, tiles, and dialogs
- `theme/` - Material 3 theme and Noto Sans KR

### Main User Flow

`MainScreen` uses bottom navigation with three tabs:

1. `TodayScreen`
2. `SearchScreen`
3. `PrayerScreen`

`SermonProvider.loadToday()` loads:

- latest public sermon for the hero card
- latest 7 public sermons for the recent strip
- Firestore's offline cache when the network fails (no mock data)

`SermonProvider.loadRecent()` powers the search tab.

## Legacy and Imported Code

This repository still contains material copied or exported from `logosflow/chimshin`:

- `chimshin/`
- `export_for_chimshin/`
- root-level Supabase/schema checking scripts such as `check_*.dart`

Treat these as reference or legacy files unless the user explicitly asks to work on them. Do not use them as the current app architecture.

## Design Notes

- Current theme colors are defined in `lib/theme/app_theme.dart`.
- Font is globally set with `GoogleFonts.notoSansKrTextTheme()`.
- Keep UI senior-friendly: large text, simple navigation, clear actions.
- Prefer concise Korean copy that matches the current Firebase public sermon experience.

## Web Build Notes

- The same `lib/` code runs on the web (`flutter run -d chrome`, `flutter build web --release`).
- Web audio uses `widgets/sermon_web_audio.dart` (HTML audio element); native uses `audioplayers`.
- On the web, prayer notes are stored in the browser (`SharedPreferences` → localStorage). Clearing browser data deletes them, so the prayer screen tells web users to back up.
- `defaultTargetPlatform` follows the browser's OS on the web, so the bible link sends iPhone/iPad users to the App Store.

## Working Rules

- Keep changes focused on the root Flutter app unless asked otherwise.
- Do not reintroduce Supabase dependencies for current app work.
- Do not convert the app back to AI-generated sermon flow without an explicit product decision.
- Run `flutter analyze lib test` and `flutter test` after code changes.

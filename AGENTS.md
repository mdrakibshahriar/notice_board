# Notice 101: agent rules

Full brief: `docs/Assessment_Brief.pdf`. Read it before starting. This file settles its unclear points.

## How to work
- Do ONE task at a time, then stop and wait.
- Before coding, list the files you will create or change.
- After coding, run codegen, `dart format .`, `flutter analyze` and `flutter test`. Fix every issue.
- Then explain each changed file and each design choice in simple words.
- Append every prompt I give you, word for word and numbered, to `PROMPTS.md`.
- Commit with a meaningful message after each task passes.
- Do not add packages or features I did not ask for without asking.
- Core first. Bonus only after the core is verified.

## Stack
- Latest stable Flutter, Dart 3.
- flutter_riverpod + riverpod_annotation codegen, go_router, dio, freezed, easy_localization, shared_preferences, connectivity_plus.
- Check the installed package versions and use their current APIs, not older ones from memory:
  - Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.
  - Check that easy_localization's delegates work with material_ui. Material delegates must come from material_ui.
  - Riverpod 3 retries failed providers by default. Disable it so the error state and Retry behave predictably.
  - Freezed classes need `abstract` or `sealed`.

## Structure
```
lib/
  main.dart            # composition root, provider overrides
  app/                 # router, theme
  core/                # mock API adapter, storage, debug switch
  features/notices/
    data/              # DTOs, API, repository implementation
    domain/            # entities, repository interface, repository provider
    presentation/      # controller, screen, widgets
```
- Screens never import `data/`. The repository provider is declared in `domain/` and overridden in `main.dart`.
- One screen, one route. No detail screen.

## UI
- Palette: primary `#0891B2`, tint `#E6F6FA`, ink `#0F2530`, error `#E5484D`.
- Colours and spacing come only from the theme (ThemeExtension for spacing). Light and dark mode.
- All user text comes from `assets/translations/en.json` and `bn.json`, including relative times and plurals.
- Unread = bold title + dot + "New" label (not colour alone). Read items fade but stay readable.
- The card itself expands to show the full text.

## Mock API
- A custom Dio `HttpClientAdapter` reading `assets/mock/notices.json`.
- `GET /notices` and `GET /notices?filter=unread` return `{server_time, notices}`.
- `POST /notices/{id}/read` returns `{id, is_read: true}`.
- `POST /notices/read-all` returns `{updated: n}`.
- Delay: one constant, 5 seconds. (The brief also says 0.5s; we follow the 5s state test. Note this in the README.)
- No random errors. A debug switch (debug builds only) makes the next load or save fail once.
- When the device is offline (connectivity_plus), every call throws a connection error.
- One clearly marked line returns the notices, with a comment showing how to switch to an empty response.
- Read flags live in memory in the mock and are saved to shared_preferences, only after a successful save.

## Data
- Keep the 5 notices from the brief unchanged. Add 7 fictional ones (English and Bangla) for 12 total, covering classes, exams and general.
- `published_at` is time only. `server_time` is today at 20:00 local. Optional `days_ago` (default 0) dates older items.

## Behaviour rules
- Opening an unread notice marks it read at once; the badge drops at once; then save.
- Opening a read notice sends nothing.
- Failed save: only the affected notices become unread again; snackbar with Retry; never show raw errors.
- Mark all read rolls back only the notices that call changed.
- Track pending ids to block double taps and duplicate saves. Disable Mark all read when nothing is unread or while it runs.
- A refresh during a pending save must not undo the optimistic state.
- In the Unread filter, an opened notice stays visible until it is collapsed or the filter changes.
- Chips filter the loaded list locally. The unread endpoint still exists in the API and repository.
- Failed pull to refresh keeps the current list and shows a snackbar. The full error screen is only for a failed first load.

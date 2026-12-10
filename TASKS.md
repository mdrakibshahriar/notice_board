# Notice 101: commands and prompts

## 1. Setup (run yourself)
```bash
flutter upgrade
flutter doctor
flutter create --platforms=android,ios notice_101
cd notice_101
git init
mkdir -p docs assets/mock assets/translations
# copy AGENTS.md to the project root, and the brief PDF into docs/
# Claude Code reads CLAUDE.md, so rename AGENTS.md if you use it

flutter pub add flutter_riverpod riverpod_annotation go_router dio freezed_annotation json_annotation easy_localization shared_preferences connectivity_plus material_ui
flutter pub add dev:build_runner dev:riverpod_generator dev:freezed dev:json_serializable

git add . && git commit -m "chore: create project and add dependencies"
```

Useful while working:
```bash
dart run build_runner build
dart format .
flutter analyze
flutter test
flutter run
```

## 2. Prompts (paste one at a time)

### Task 1: Skeleton
> Read AGENTS.md and docs/Assessment_Brief.pdf. First give me your plan and any conflicts you see. Then create the folder structure, light and dark theme, spacing extension, go_router with one route, easy_localization (en, bn) with a language switch, assets in pubspec, and an empty Notices screen.

Check: app runs; language and system dark mode both work.

### Task 2: Data and domain
> Create the 12-notice mock JSON, the Notice entity and DTO (freezed), the repository interface, the Dio mock adapter, local storage of read flags, and the repository implementation. Include the 5s delay, offline error and fail-once switch. Add unit tests for the four endpoints, persistence and fail-once.

### Task 3: List and states
> Build the Riverpod notices controller and the screen: list, All and Unread chips, unread count badge, pull to refresh, skeletons, empty state, error state with Retry, and the "You're all caught up" view. Match the wireframes. Add a debug-only menu for the fail-once switch.

### Task 4: Open and mark read
> Add expand in place, optimistic mark-as-read and Mark all read, with rollback, Retry snackbar and double-tap protection, as written in AGENTS.md. Test: success, failure rollback, double tap, mark-all partial rollback, refresh during a pending save.

### Task 5: Review
> Act as a strict reviewer. Check every line of the brief against the code and give a pass/fail table. Check for hard-coded text and colours, presentation importing data, and raw errors. Check Bangla layout, large font size and dark mode contrast. Propose fixes and wait.

### Task 6: README
> Write README.md: how to run, key decisions, what I cut, what I would do with more time, and a link to PROMPTS.md. Describe only what is really in the code.

### Task 7: Bonus (only if everything passes)
> Add Exams and Classes filter chips. Then swipe to mark read or unread with undo (add a mock unread endpoint). Then an attachment chip for notices with a link. One commit each.

## 3. Test by hand
- [ ] Skeleton stays for 5 seconds
- [ ] Empty: switch the mock line to empty, then restore it
- [ ] Error: airplane mode, restart, then reconnect and tap Retry
- [ ] Fail-once on load shows the error state
- [ ] Fail-once on open and on Mark all read rolls back, and Retry works
- [ ] Read state survives force-closing the app
- [ ] Unread filter shows "You're all caught up"
- [ ] English, Bangla, light, dark

## 4. Submit
- [ ] At least 3 meaningful commits, repo pushed
- [ ] `flutter analyze` clean, code formatted
- [ ] PROMPTS.md complete, including prompts you used outside the agent
- [ ] Screenshots of every screen and state on one phone
- [ ] 30-second recording: open a notice, rollback, Retry, Mark all read

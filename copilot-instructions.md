# Notice 101: instructions for GitHub Copilot

This is an EXISTING Flutter project. Fix it, do not recreate it.

## How to work
1. First run `flutter --version`, `flutter analyze` and `flutter test`, and read all of `lib/`, `assets/` and `pubspec.yaml`.
2. Report a table: requirement number, PASS / PARTIAL / FAIL, file evidence. Change nothing yet. Wait for my "go".
3. Fix in the order below, one group at a time. After each: codegen, `dart format .`, `flutter analyze`, `flutter test`. Show real output, explain the changes, then wait.
4. Never mark PASS without evidence. Say what I must check on the phone.
5. Append my prompts word for word to `PROMPTS.md`.

## Group A: structure and stack
1. flutter_riverpod with riverpod_annotation codegen, go_router, dio, freezed, easy_localization. Use APIs that match the installed versions (Flutter 3.50+: import material_ui).
2. `features/<name>/{data,domain,presentation}`. Screens never import data.
3. Colours and spacing only from the theme: #0891B2, #E6F6FA, #0F2530, #E5484D. Light and dark mode.
4. English and Bangla. No hard-coded user text.

## Group B: data
5. Repository calls a mock API (Dio adapter) that reads local JSON with 12 notices in English and Bangla (category, time, read flag). Keep the brief's 5 unchanged. Mock data only.
6. 5-second delay. GET /notices -> {server_time, notices}; GET /notices?filter=unread; POST /notices/{id}/read -> {id, is_read: true}; POST /notices/read-all -> {updated}.
7. Read flags kept in mock memory and local storage; they survive restart.
8. Debug switch fails the next load or save once. No random errors.

## Group C: screen and states
9. One screen, no detail screen. All and Unread chips, unread count badge, Mark all read, pull to refresh.
10. Unread is obvious without colour alone (bold, dot, "New"); read items fade but stay readable.
11. Loading: skeletons for the full 5 seconds.
12. Empty: "No notices yet", with one marked line in the mock to trigger it.
13. Error: when offline, "Couldn't load notices" with Retry that works after reconnecting.
14. Unread filter with nothing left: "You're all caught up".

## Group D: behaviour
15. Tap expands the card in place with full text and marks it read instantly; badge drops at once.
16. Failed save: item turns unread again, snackbar with Retry, no raw error.
17. Mark all read is optimistic and rolls back only what it changed.
18. Double taps never send duplicate saves.
19. An opened notice stays visible in Unread until collapsed.

## Group E: delivery
20. `flutter analyze` clean, formatted, at least 3 meaningful commits (never rewrite history).
21. README: how to run, key decisions, cuts, more time, AI usage log.
22. Remind me to capture screenshots of every screen and a 30-second recording.

Bonus only after 1-21 pass: category chips, swipe with undo, attachment chip.

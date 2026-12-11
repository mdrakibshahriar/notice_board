# Notice Board

A one-screen Flutter app showing a notice list from a mock API (no real backend). Notices expand in place, unread ones show a "New" badge, and opening one marks it read.

## Screenshots

| English                                                  | Bangla                                                  | Expanded notice                                 |
| -------------------------------------------------------- | ------------------------------------------------------- | ----------------------------------------------- |
| ![Notices list in English](screenshots/home_page_en.png) | ![Notices list in Bangla](screenshots/home_page_bn.png) | ![Expanded notice](screenshots/notice_page.png) |
| Exam Filter                                              | Retry                                                   |
| ![Exam Filter in English](screenshots/exams_filter.png)  | ![Retry in English](screenshots/retry.png)              |

## Run

```bash
flutter pub get
dart run build_runner build
flutter run
```

## Features

- 12 mock notices via a Dio adapter reading `assets/mock/notices.json`; read state persists in `shared_preferences`.
- Filter chips (All / Unread / category), unread badge, pull-to-refresh — only one chip selectable at a time.
- Optimistic mark-read and Mark all read, with rollback and a Retry snackbar if saving fails. English/Bangla (`easy_localization`), light/dark themes.

## Notes

- Mock delay is a single constant of **5 seconds** (the brief also mentions 0.5 s; 5 s was chosen so the loading state is clearly visible/testable).
- Offline (airplane mode) makes every call fail; a debug-only switch can force the next load/save to fail once.
- Every prompt used is logged in [PROMPTS.md](PROMPTS.md).

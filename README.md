# Personal Workspace

A Flutter app for notes, tasks, schedules, voice memos, and AI chat. Android + iOS.

## Features

- Tasks with due dates, reminders, priority, labels
- Text & voice notes (real mic recording, on-device playback)
- Calendar view
- Local scheduled reminders (OS push notifications)
- AI chat powered by the Anthropic API (bring your own key)
- Light & dark themes
- Offline-first — everything stored on-device

## Stack

- Flutter 3.27+ / Dart 3.6+
- `provider` for state
- JSON files (`path_provider`) for tasks & notes
- `shared_preferences` for categories, chat history, theme
- `flutter_secure_storage` for the API key (Keychain / Keystore)
- `flutter_local_notifications` + `timezone` for reminders
- `record` + `audioplayers` for voice
- `http` for the Claude API

## Run

```bash
flutter pub get
flutter run
```

Android API 23+, iOS 12+.

## AI setup

Add your Anthropic API key in **Profile → AI chat**. Get one at https://console.anthropic.com. Model: `claude-haiku-4-5`.

## License

MIT.

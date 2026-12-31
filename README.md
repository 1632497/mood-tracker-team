# Erasmus Split

A Flutter app for exchange students who share flat and travel expenses in several
currencies. Record who paid, see who owes whom, and share the result in the group chat.

- **Works offline**, with no account needed.
- **Transparent conversion:** every converted expense shows its rate, date and source.
- **Exact amounts:** no cent is lost when splitting.
- **No ads, no bank connection.** The app records expenses; it never moves money.

> **Status:** early development. The app is still an empty shell; the list above is what we
> are building. See [NOTES.md](NOTES.md) for the current state.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) (stable; the course asks for
3.50.2 or later) and an Android emulator or phone.

```bash
flutter pub get
flutter run
```

Before opening a pull request:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## Documentation

| Document | Contents |
|---|---|
| [ACCEPTANCE.md](ACCEPTANCE.md) | What the first release must do |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Layers, routes and data flow |
| [docs/decisions/](docs/decisions/) | Why we chose what we chose |
| [NOTES.md](NOTES.md) | Work log and known problems |
| [AGENTS.md](AGENTS.md) | Rules for coding agents; [CLAUDE.md](CLAUDE.md) points to it |

## Contributing

1. Take an issue with acceptance criteria and assign it to yourself.
2. Create a branch: `feat/<issue>-<short-name>`, `fix/…` or `docs/…`.
3. Commit in small steps: `feat(expenses): add equal split (#12)`.
4. Open a pull request, complete the template and ask a teammate for a review.
5. Merge once it is approved. Nobody pushes directly to `main`.

## Team

Ivan López · Miguel Ramos Vargas · Mario González · Maria Jesús Jiménez-Espada Pallares

Project for *Multiplatform Mobile Software Engineering in Practice*, AGH University of
Krakow, 2026.

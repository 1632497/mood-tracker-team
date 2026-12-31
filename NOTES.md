# Notes

Work log, newest first. Add an entry in the pull request that does the work: what is done,
what is not, what was not verified, and any trap for the next person.

## 2026-12-31: project foundations

- **Done:** removed the Mood Tracker code and tests; left an empty app shell. Rewrote
  `AGENTS.md`, `ACCEPTANCE.md`, `ARCHITECTURE.md` and `README.md`. Added `CLAUDE.md`, four
  proposed ADRs, and the issue and pull request templates.
- **Checked:** after removing the code, `flutter analyze` reported no issues and
  `flutter build web` succeeded.
- **Not verified:** Android and iOS builds. There are no tests yet, so `flutter test` has
  nothing to run.
- **Not done:** the team has not accepted the ADRs; the package is still called
  `mood_tracker`; there is no CI.
- **Trap:** `_documentation` is listed in `.gitignore`. Files already tracked there keep
  working, but Git ignores new ones. Put new documents in `docs/`.
- **Trap:** the course code needs Flutter 3.50.2 or later (`flutter upgrade`).

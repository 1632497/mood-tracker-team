# AGENTS.md

Rules for coding agents working in this repository. Read this file on every task.

## Project

Erasmus Split is a Flutter app for exchange students who share flat and travel
expenses in several currencies. It records expenses, shows who owes whom and shares a
plain-text summary. It works offline and without an account. It never moves money.

The code is read, defended and maintained by a team of students: every line must be
simple enough for any team member to explain.

## Project knowledge (read before planning)

| Document | Use it for |
|---|---|
| [ACCEPTANCE.md](ACCEPTANCE.md) | What "done" means. Refer to criteria by ID (`EXP-3`) |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Layers, routes, where state lives, how data flows |
| [docs/decisions/](docs/decisions/) | One ADR per decision. Never contradict an accepted ADR |
| [NOTES.md](NOTES.md) | Work log, known problems and traps. Read the latest entries |
| `_documentation/` | Product discovery and the original roadmap (history) |

If documents disagree, an accepted ADR wins, then `ARCHITECTURE.md`. Report the
contradiction; do not resolve it silently. A **proposed** ADR is not approved: ask
before writing code that depends on it.

## Workflow

1. **Issue.** Work from a GitHub issue with acceptance criteria. If there is no issue
   number, ask for it.
2. **Plan.** Name the documents used, the files to change, the criteria covered and any
   open question. Wait for approval before editing.
3. **Implement.** One issue per branch: `feat/12-add-expense`, `fix/…`, `docs/…`.
4. **Check.** Run the quality gate and report its real output.
5. **Explain.** Write the pull request and explain it to the developer (see below).
6. **Open.** Push and open it only after the developer says yes.

## Roles

- **Implementer:** edits only the files named in the approved plan.
- **Reviewer:** reads the diff and comments; never edits.

## Quality gate

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze     # must report "No issues found!"
flutter test        # every test must pass
```

Run it after every change. Do not claim that a check passed unless you ran it.

## Code standards

**Architecture**
- Dependencies follow the table in `ARCHITECTURE.md`. Screens never touch the database,
  HTTP or Supabase directly.
- Shared and asynchronous state lives in hand-written Riverpod notifiers in `lib/state/`.
  State that one widget needs (controllers, form key) stays in that widget's `State`.
- Use `ref.watch` in `build` and `ref.read` in callbacks.
- Replace provider state; never mutate it (`state = [item, ...state]`).
- Routes carry IDs only, never objects. An unknown ID shows the not-found view.
- Model a process with one enum status, not with several booleans.
- Add an abstraction only when it has a second use.

**Money**
- Amounts are integers in minor units (cents, grosze). Never use `double` for money.
- Split, conversion and balance rules live in `lib/domain/` as pure Dart, with unit tests.
- A converted expense keeps its rate, rate date and source (`api`, `cached`, `manual`).
  A later rate refresh never changes it.

**Dart and UI**
- Never change a list or model you received; build a new one.
- Do not read the clock or create random IDs inside domain logic; pass them in.
- Create controllers once in the `State` and dispose of them in `dispose()`.
- Check `mounted` before using `context` after an `await`.
- Every asynchronous screen handles loading, data, empty and error.
- User-visible text is in English. Icon buttons have tooltips; values that rely on colour
  or an icon have a semantics label.

## Privacy and security

- The app must work fully without an account. Never make sign-in mandatory.
- Use synthetic data only in code, tests, screenshots and prompts.
- Never log expense descriptions, nicknames, emails or tokens.
- Requests for exchange rates contain currencies and dates only.
- No secrets in the repository: no passwords, keystores, service-role keys or `.env` files.
- No ads, analytics, bank connections or payment processing.

## Commits

[Conventional Commits](https://www.conventionalcommits.org/), atomic, in the imperative,
with the issue number:

```text
feat(expenses): split remainder cents by member order (#12)

Shares now always add up to the total. Covers EXP-3.
```

- Never commit directly to `main`.
- Agents are not authors. Do not add `Co-Authored-By`, "Generated with" or any other
  AI trailer to commits or pull requests.

## Pull requests

Use the [template](.github/pull_request_template.md): small, one issue, real evidence,
reviewed by at least one teammate.

The agent writes the whole description. **Before opening it, explain it to the developer**
in their language and in plain words:

1. what changed and why, file by file where it matters;
2. how the main code works, and why it was done this way and not another;
3. the riskiest part, what was tested and what was not;
4. the questions a teammate or the instructor could ask, with their answers.

Then show the full description, answer any question and wait for a clear yes. The developer
has to be able to defend every line.

The course's AI policy requires the description to record AI assistance. Draft that section
truthfully: what the AI tool did, which checks ran, and what the developer changed, as they
tell you. Never write "None" if an agent contributed, and never claim a review or a change
that did not happen.

## Boundaries

- Change only the files in the approved plan. Ask before touching any other file.
- Ask before adding a package or editing `pubspec.yaml`, even for a package named in an ADR.
- Do not delete or weaken a test to make it pass. If a requirement changed, say so.
- Do not push or open a pull request before the developer has heard the explanation and
  said yes. Never merge one.
- Do not write retrospectives, peer evaluations, interview notes or research findings.
  They must come from real people.

## When you finish

Report the files changed, the criteria covered, the exact quality gate results, what you
did not verify, and whether `ARCHITECTURE.md`, an ADR or `NOTES.md` needs an update.
Documentation changes go in the same pull request as the code they describe.

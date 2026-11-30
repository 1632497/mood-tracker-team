# AGENTS.md

Instructions for coding agents working in this project.

## Project

Erasmus Split: a multiplatform Flutter mobile app for exchange students and travel/flatmate groups to track shared expenses across multiple currencies (such as EUR and PLN), calculate simplified balances, and export plain-text settlement summaries.

The app follows a local-first, offline-friendly approach with no mandatory user accounts, no ads, and no bank connections. Keep code clean, readable, and well-tested, and explain what you changed and why.

## Commands

- flutter pub get    # fetch packages
- flutter analyze    # must report "No issues found!"
- flutter test       # every test must pass

Run `flutter analyze` and `flutter test` after every change, and report their actual output. Do not claim a check passed unless you ran it.

## Layout

| Path | Contents |
|---|---|
| `lib/models/` | Immutable domain models (`Group`, `Member`, `Expense`, `Split`, `Settlement`) using integer minor units for money |
| `lib/domain/` | Pure Dart business logic: split calculations, currency conversion, balance simplification (no Flutter or storage imports) |
| `lib/data/` | Local storage repository, JSON backup/restore, cached/manual exchange-rate adapter (Frankfurter API), and synthetic sample data |
| `lib/widgets/` | Reusable UI components (expense cards, balance summaries, currency/rate badges) |
| `lib/screens/` | Feature screens (groups list, group ledger, add/edit expense, settlement view, export/backup) |
| `test/` | Unit tests (rounding, remainders, multi-currency balances) and widget tests |
| `_documentation/` | Product discovery, user research plan, ADRs, and initial architecture & roadmap |

## Conventions

- Material widgets from `package:flutter/material.dart`.
- Keep business logic and monetary math out of widgets; state that one widget needs lives in its `State`, and shared screen state lives in the closest common ancestor.
- Never mutate input lists or models; return new immutable instances.
- Create controllers once in `initState()` and dispose of them in `dispose()`.
- Text shown to the user is in English.
- Store and calculate all monetary amounts as integers in the smallest currency unit (e.g., cents, grosze) — never use `double` as the source of truth for money.
- Always preserve and display the exchange rate value, date, and source (`API`, `cached`, or `manual`) on converted expenses.

## Coding standards

- **Privacy by design (GDPR):** Do not collect emails, phone numbers, real full names, or bank credentials. Use synthetic sample data only in `lib/data/` and tests.
- **Scope guardrails:** Do not add payment processing, bank integrations, mandatory cloud accounts, analytics SDKs, or ads.
- **Architecture:** Follow CLEAN principles and SOLID boundaries (Presentation -> Domain <- Data) pragmatically without over-engineering.

## Git workflow standards

- For new implementation, ask for the issue number and create a separate branch (use git worktrees if applicable).
- Commit atomically using conventional commits (`feat:`, `fix:`, `docs:`, `test:`, `refactor:`).
- Always include the issue number in the commit message.
- Explain what was changed and why, and include AI attribution (model, agent, harness).

## Boundaries

- Change only the files named in the task. Ask before touching any other file.
- Do not add packages or edit `pubspec.yaml` without approval (keep dependencies minimal and verify platform support).
- Do not delete or weaken tests to make them pass. If a requirement changes, update the corresponding test and explain why.
- Do not push or open pull requests; the developer does that after reviewing your work.

## When you finish

Summarise: which files you changed, which acceptance criteria each change addresses, the exact `flutter analyze` and `flutter test` results, and anything you did not verify.
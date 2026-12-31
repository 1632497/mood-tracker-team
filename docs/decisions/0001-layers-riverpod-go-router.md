# ADR-0001: Layers with Riverpod, go_router and repositories

Status: proposed (2026-12-31)

## Context

Several screens show the same groups, expenses and balances. The roadmap of 30 November
suggested starting with `setState` and no state package. The course now expects central
navigation, repositories and notifiers that screens observe, and teaches them with Riverpod
and go_router.

## Decision

Use the layers in [ARCHITECTURE.md](../../ARCHITECTURE.md): `flutter_riverpod` for shared
state, `go_router` for navigation by ID, and one repository per data type. Providers are
written by hand, without code generation.

This replaces the state-management advice in the roadmap.

## Consequences

- Screens cannot disagree, and tests can replace any repository.
- Everyone on the team must learn both packages before reviewing code that uses them.
- `pubspec.yaml` gains two packages, and the course's versions need Flutter 3.50.2 or later.

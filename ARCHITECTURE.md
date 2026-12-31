# Erasmus Split: architecture

## Purpose

Erasmus Split helps exchange students record shared expenses in several currencies and
see who owes whom. The phone holds the ledger; the network is optional.

> **Status, 31 December 2026: target design.** Today `lib/` contains only `main.dart`
> with an empty screen. See [Not yet built](#not-yet-built).

## Layers

Dependencies point down only.

```mermaid
flowchart TD
    R["router.dart"] --> S["screens/"]
    S --> W["widgets/"]
    S --> N["state/<br/>Riverpod notifiers"]
    N --> D["data/<br/>repositories"]
    N --> L["domain/<br/>pure rules"]
    W --> M["models/"]
    L --> M
    D --> M
    D --> DB[("SQLite")]
    D --> FX["Frankfurter API"]
    D -.->|"proposed, ADR-0002"| SB["Supabase"]
```

| Layer | Folder | Contains | May depend on |
|---|---|---|---|
| App | `lib/main.dart`, `lib/router.dart` | Start-up, theme, route table | everything |
| Screens | `lib/screens/` | One file per screen; local UI state only | state, widgets, models |
| Widgets | `lib/widgets/` | Reusable UI; data in, callbacks out | models |
| State | `lib/state/` | Riverpod providers that own shared and asynchronous state | data, domain, models |
| Domain | `lib/domain/` | Pure functions: splits, conversion, balances, settlement suggestions | models |
| Data | `lib/data/` | Repositories, database, API clients, JSON format | models |
| Models | `lib/models/` | Immutable `Group`, `Member`, `Expense`, `Split`, `Settlement`, `ExchangeRate` | Dart only |

## Routes

Routes carry IDs only. Each screen looks its data up, so it never shows an old copy.

| Path | Screen |
|---|---|
| `/` | Group list |
| `/groups/new` | Create group |
| `/groups/:groupId` | Ledger: expenses and balances |
| `/groups/:groupId/expenses/new` | Add expense |
| `/groups/:groupId/expenses/:expenseId` | Expense detail and edit |
| `/groups/:groupId/settle` | Suggestions and recorded payments |
| `/groups/:groupId/share` | Summary preview and JSON export |
| `/account` † | Sign in, backup, delete account |
| anything else, or an unknown ID | Not found |

† Depends on [ADR-0002](docs/decisions/0002-optional-account-and-cloud-backup.md), proposed.

## Where state lives

| State | Owner |
|---|---|
| Stored groups, expenses, settlements and rates | SQLite, through one repository per type |
| What the screens show | One notifier per feature in `lib/state/` |
| Balances and suggestions | Nobody stores them: calculated in `domain/` from the ledger |
| Text being typed, form keys, selected chips | The form's own `State` |
| Session † | The Supabase client, behind the account repository |

## Data flow

**Writing an expense:** screen → notifier → `domain/` validates and splits → repository
writes one SQLite transaction → notifier replaces its state → every watching screen rebuilds.

**Reading a rate:** the notifier asks the rate repository, which returns the saved rate
first, then requests a new one, saves it and returns it. API data never goes straight to a
screen.

## Five questions per feature

| Feature | Where is the true copy? | How do we read? | How do we write? | How do we learn of outside changes? | What happens offline? |
|---|---|---|---|---|---|
| **Ledger**: local only | SQLite on this phone | Repository → notifier | Local transaction | There are none: one device owns the ledger | Everything works |
| **Exchange rates**: cache first, then refresh | Frankfurter; on saved expenses, the stored rate | Saved rate, then refresh | Save each response; manual rates belong to the expense | On request, when adding an expense | Saved rate with its date, or a manual rate |
| **Cloud backup** †: manual snapshot | The phone; the server holds a copy | Download when the user restores | Upload one snapshot per group, keyed by group ID | Compare revisions before each upload | Not available; the ledger is unaffected |

- **Resending is harmless †:** an upload replaces the row with the same group ID, so a
  repeated upload cannot create a duplicate.
- **Conflicts are caught †:** each snapshot has a revision. If the server's revision is not
  the one this phone last saw, the app asks before replacing it. It does not merge.

## Privacy and data protection

| Data | Where | Protection |
|---|---|---|
| Nicknames, expenses, settlements | SQLite, app-private folder | Encryption at rest and device backups: **open**, see ADR-0004 |
| JSON export | Where the user sends it | Warning before export |
| Email and password † | Supabase Auth | TLS; the app never stores the password |
| Ledger snapshot † | Supabase database | TLS; Row Level Security per user; deleted with the account |
| Session tokens † | Phone | Storage used by the SDK: **to verify**, see ADR-0002 |

## Rules

- Money is an integer in minor units ([ADR-0003](docs/decisions/0003-money-and-rounding.md)).
- Repositories are the only way to reach stored or remote data
  ([ADR-0001](docs/decisions/0001-layers-riverpod-go-router.md)).
- A schema change is a new numbered migration with a test that keeps existing rows
  ([ADR-0004](docs/decisions/0004-sqlite-and-android-first.md)).
- Tests replace repositories through provider overrides; they never use the network.
- Unit tests cover `domain/` and `data/`; each user-visible criterion in
  [ACCEPTANCE.md](ACCEPTANCE.md) has at least one widget test.

## Not yet built

Everything except the empty shell in `lib/main.dart`: models, domain rules, database,
router, screens, rates, account, backup, tests and CI. Remove items from this list in the
pull request that builds them.

The package, Android, iOS and web configuration still use the old name `mood_tracker`.

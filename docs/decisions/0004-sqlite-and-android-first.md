# ADR-0004: SQLite storage, Android first

Status: proposed (2026-12-31)

## Context

The ledger must survive restarts and future schema changes. The discovery record left the
choice between SQLite and Hive open, and planned an installable web build for iPhone
testers. The course teaches `sqflite`, which has no web support, and requires a signed
Android release; iOS is optional.

## Decision

Store the ledger in SQLite with `sqflite`, using a schema version and numbered migrations.
IDs are UUIDs created on the phone. Android is the release and pilot platform. The web
build is not a target.

## Consequences

- Related data and transactions are simple, and the approach matches the lectures.
- Testers need an Android phone. iPhone support needs a Mac and stays optional.
- Tests run on a computer with `sqflite_common_ffi`.

## Open

- [ ] Encryption at rest. Expenses and nicknames are personal data, and the course's gate
      forbids sensitive data in plain text. Evaluate `sqflite_sqlcipher` with the key in
      secure storage, or justify in writing why it is not needed.
- [ ] Whether to exclude the database from Android's automatic device backup.

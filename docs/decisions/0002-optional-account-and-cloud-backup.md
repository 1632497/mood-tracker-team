# ADR-0002: Optional account with cloud backup

Status: **proposed** (2026-12-31). The team must accept it before any code depends on it.

## Context

Our product promise is a ledger that works offline and without an account. The course's
minimum specification requires a backend connection and an authentication flow; a project
without them receives at most 40 of 100 points. Losing the phone also loses the ledger,
which the discovery record already lists as a risk.

## Decision

Keep every feature usable without an account. Add an optional account whose only purpose is
to back up and restore groups. Use Supabase for authentication and storage.

A backup is one JSON snapshot per group, in the same format as the file export. The phone
keeps the true copy. There is no live sync and no shared editing.

## Options considered

| Option | For | Against |
|---|---|---|
| **Supabase** | Login and database included; access rules in SQL | External service; its limits and terms must be checked |
| Firebase | Login and database included | Access rules in a separate language; less natural for relational data |
| Course FastAPI backend | Known from the lectures | Built for mood entries; we would have to extend and host it |
| No backend | Simplest and most private | Fails the minimum specification |

## Consequences

- We now process personal data on a server: emails and other people's nicknames. We need a
  data inventory, a privacy policy, a processor agreement check and account deletion.
- Access must be enforced on the server with Row Level Security, tested with two users.
- Deleting an account needs server-side code; the app must never hold the service-role key.
- The discovery record says "no emails" and "no cloud sync". Our product promise must be
  updated to "no account needed".

## To verify before accepting

- [ ] Current free-tier limits, inactivity rules and available EU regions.
- [ ] Where the Flutter SDK stores the session on the phone, and whether that is safe enough.
- [ ] Whether snapshots should be encrypted on the phone before upload.
- [ ] That the instructor accepts an optional login as the authentication flow.

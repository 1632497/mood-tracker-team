# Erasmus Split - initial architecture and roadmap

| Item | Value |
|---|---|
| Date | 30.11.2026 |
| Status | Initial proposal for Lab 6; subject to user research and technical spikes |
| Product | Shared expense tracker for exchange students and similar groups |
| Inputs | [Product Discovery Record](../Product%20Discovery%20Record.docx), [research plan](../internal_notes/customer_meetings.md), [readiness assessment](../decision_records/30_11_2026_project_readiness_assessment.md) |
| Not covered | A production security review, legal opinion, or confirmed market validation |

## 1. Summary

Erasmus Split is a proposed multiplatform app that helps a group record shared flat
and travel expenses and understand who owes whom. Its initial value proposition is
not a larger feature list than established products. It is a simple, offline-friendly
ledger with no mandatory account, no ads, explicit exchange-rate details and a
shareable settlement summary.

The recommended first implementation is a **local-first Flutter app**. One member
creates and maintains the group's ledger; the app stores data on that device and
shares a reviewed summary as text. It does not move money or connect to bank
accounts. This keeps the first architecture and operating cost small, but it also
means the group does not get simultaneous multi-device editing or automatic
recovery.

The first decision gate is user validation. The survey and interviews are planned,
not completed. A small POC should test the riskiest technical assumptions before a
full MVP is scheduled.

## 2. Product context and market

### 2.1 Problem and intended users

Exchange students may share recurring flat costs and group travel expenses while
using different currencies. Today they may rely on chat messages, notes or memory.
The proposed product helps the group record each expense and review a settlement
without manually reconstructing a long conversation.

**Primary users:** international exchange students sharing accommodation or
travelling together.  
**Secondary users:** short-term flatmates and holiday groups, to consider only after
the primary group is tested.

The product is consumer-led: users decide whether the group adopts it. The proposal
does not identify a separate paying buyer or a business customer.

### 2.2 Market position

The discovery record names Splitwise, Tricount, Splid and Settle Up. These products
already cover much of the basic feature set, including expense splitting and
multi-currency scenarios. Competing on feature count is unlikely to be a useful
strategy.

The hypothesis to test is that some student groups prefer:

- quick expense entry without a required account;
- offline use and local storage;
- a visible exchange rate and date for each converted expense;
- a clear distinction between ongoing flat costs and a particular trip; and
- a one-tap, human-readable settlement summary.

The existing competitor notes are preliminary. Verify current product features,
pricing, account requirements and API terms against official sources before
presenting them as current facts. The five-person external trial is an early
usability signal, not a market-size estimate.

### 2.3 Scope and intended use

The first version records expenses, calculates balances and helps users communicate
the result. It does not execute payments, custody funds, connect to financial
accounts, lend money or guarantee that a group will settle a debt. Avoid describing
calculated balances as legally verified debts. The team should review applicable
consumer, privacy and platform obligations before public release.

## 3. Use cases and user journeys

### UC-1: Create a group

1. A student creates a group for a flat or trip.
2. They enter a short group name, choose a base/settlement currency and add members
   using nicknames.
3. The app explains that the ledger is stored on this device and that this person
   is responsible for keeping and sharing it.

**Outcome:** a group ledger exists without requiring account registration.

### UC-2: Record an expense

1. The ledger owner enters a description, amount and currency.
2. They choose who paid and which members share the expense.
3. The app obtains a cached exchange rate or lets the owner enter a manual rate if
   no usable rate is available.
4. Before saving, the app shows the original amount, converted amount, rate, rate
   date/source and split preview.
5. The owner confirms the entry.

**Outcome:** an immutable or explicitly editable expense record is added. Define
whether edits create a visible correction/history before implementation.

### UC-3: Review expenses and balances

1. A member reviews the group's expenses.
2. They can inspect the calculation behind each balance.
3. The app presents a simplified suggested settlement in the group's base currency.
4. Users can identify which expenses and assumptions contributed to the result.

**Outcome:** the group can discuss a transparent calculation rather than relying on
an unexplained total.

### UC-4: Mark a settlement

1. Members agree that a payment happened outside the app.
2. The ledger owner records who paid whom, the amount and currency, and confirms.
3. The app updates the displayed balances without processing or verifying the
   payment.

**Outcome:** the ledger reflects a user-reported settlement. Make clear that the app
does not confirm that money moved.

### UC-5: Share a group summary

1. The owner previews a plain-text summary of the group's balances and relevant
   currency assumptions.
2. They review it for names or information they do not want to share.
3. They choose to share it through the device's available sharing options.

**Outcome:** the group can coordinate in its existing chat. The user controls the
external share; the app does not send it automatically.

### UC-6: Work offline and protect the ledger

1. The owner adds an expense without an internet connection.
2. The app uses a previously cached rate where appropriate or asks the owner to
   enter a manual rate.
3. The owner exports a JSON backup and can restore it later.

**Outcome:** local entry remains possible offline, and the owner has a recovery
option. Backup encryption, overwrite behavior and compatibility need a technical
decision before release.

## 4. Initial product requirements

### Proposed MVP

- Create one or more local groups and add/remove members.
- Add expenses with payer, participants, currency and split details.
- Support a clearly defined set of currencies, initially including EUR and PLN.
- Display original amounts and the exchange rate/date/source used for conversion.
- Calculate balances and show an understandable settlement suggestion.
- Record user-confirmed settlements; do not process money.
- Export a reviewed text summary and provide JSON backup/restore.
- Keep core group and expense operations usable offline.

### Explicitly out of scope for the first version

- Required accounts, cloud sync and collaborative multi-device editing.
- Bank links, card processing, transfers or payment initiation.
- Receipt OCR, social feeds, ads, analytics and push notifications.
- Automatic exchange-rate updates while offline.
- Claims that the app guarantees repayment or provides financial advice.

### Acceptance signals

The Product Discovery Record proposes at least five students outside the team using
the app for one full week before the semester deadline. Agree on the exact deadline
and what counts as an active user. Also observe whether users can add an expense,
understand a converted amount, explain the resulting balance and share a summary
without developer help.

## 5. High-level architecture

### 5.1 Context

```mermaid
flowchart LR
    student["Student group member"]
    app["Erasmus Split<br/>Flutter app"]
    device[("Local group ledger<br/>and cached rates")]
    fx["Frankfurter API<br/>reference rates"]
    share["User-selected share target<br/>(for example group chat)"]

    student -->|"records expenses and reviews balances"| app
    app --> device
    app -->|"rate request only; no expense data"| fx
    app -->|"user previews and initiates share"| share
```

The exchange-rate provider should receive only the request needed to obtain a rate;
expense descriptions, amounts and member names must not be sent. A rate request may
still expose network metadata to the provider.

### 5.2 Components and dependency direction

```text
Presentation (Flutter screens and widgets)
        |
        v
Domain (groups, expenses, split rules, conversion, balances)
        ^
        |
Data (local repository, JSON backup, cached FX adapter)
```

| Layer | Responsibility | Rule |
|---|---|---|
| Presentation | Group, expense, balance, settlement and settings screens | Displays domain results; does not implement money arithmetic |
| Domain | Immutable models and pure calculation functions | No Flutter or database imports; deterministic and unit tested |
| Data | Local persistence, backup/restore and FX-rate adapter | Implements small interfaces consumed by the app |
| Composition root | Selects repository and FX implementations | Keeps implementation choices out of widgets |

Start with simple Flutter state at the nearest common screen/feature owner. Add a
state-management package only if real complexity justifies it.

### 5.3 Initial data concepts

- **Group:** id, name, base currency, members and creation time.
- **Member:** id and display nickname. Avoid collecting email addresses or phone
  numbers in the initial version.
- **Expense:** id, group id, description, payer, participants, original amount in
  integer minor units, original currency, converted base-currency amount, rate
  value/source/date and creation time.
- **Split:** explicit member shares or a split rule. For an equal split, define a
  deterministic way to distribute remainder minor units.
- **Settlement:** payer, recipient, amount/currency, recorded time and an explicit
  user-confirmed status. It records a claim by the user, not verified payment.

Do not use binary floating-point values as the stored source of truth for money.
Use currency-aware minor units and define conversion precision, rounding direction,
rate representation and remainder allocation before implementing calculations.
Test zero/negative inputs, very small amounts, unequal splits, currencies with
different minor-unit conventions and round-trip backup behavior.

### 5.4 Exchange rates and offline behavior

Frankfurter is the proposed rate source, but its current terms, availability,
supported currencies and response behavior must be checked before release. Store
the rate used with the expense so a later rate refresh cannot silently change
historical balances. Show the rate's date and whether it came from the API, cache
or a manual entry.

When offline, use a cached rate only if its age is visible and acceptable to the
user; otherwise allow manual entry or require the user to record the expense without
conversion and resolve it later. The exact policy is an MVP decision. Do not imply
that a reference rate is the rate a bank or card provider will charge.

### 5.5 Platform decision

Flutter supports the proposed cross-platform direction, but the distribution plan
needs a spike. In particular, do not assume an installable Flutter web build on
iPhone has the same offline persistence, storage lifetime, sharing and update
behavior as a native iOS app. Test a minimal build on representative Android and
iOS devices before selecting the pilot distribution method. If native iOS
distribution cost is a blocker, document the web alternative's limitations and get
tester agreement.

## 6. Privacy, security and compliance considerations

An account-free, local-first design reduces data collection; it does not make the
app automatically private or compliant. Expense descriptions and member nicknames
can identify people. Consider:

- collect only information needed to calculate and explain the ledger;
- explain what stays on the device, what an FX request sends, and what happens when
  a summary is shared;
- do not add analytics or crash reporting that collects ledger contents;
- protect local data using platform-appropriate storage and avoid exposing it in
  debug logs;
- let users delete a group and export/restore a backup; clearly explain that
  deleting the app may remove local data;
- review device backup behavior and the security of exported JSON, which may contain
  the entire ledger;
- do not include real participant data in development, tests, screenshots or AI
  prompts.

Before distributing beyond a course prototype, review the data flows, privacy
notice, applicable GDPR responsibilities and relevant consumer/platform rules with
an appropriate supervisor or adviser. This document is not a legal opinion.

## 7. Quality attributes and verification

| Attribute | Initial target | Verification |
|---|---|---|
| Calculation correctness | Same inputs always produce the same result; no lost minor units | Focused unit tests for currencies, splits, rounding, remainders and settlements |
| Offline use | Create and review expenses without a network connection | Device test with network disabled; verify cached/manual-rate paths |
| Privacy | No expense or member data sent to the FX provider or analytics | Inspect network requests and dependencies; review logs |
| Usability | External students can complete core journeys without developer guidance | Observe prototype use; record task completion and confusion |
| Recovery | Exported JSON can restore groups and calculations accurately | Round-trip tests and a manual restore walkthrough |
| Performance | Typical group history remains responsive on supported student devices | Profile a representative local data set; agree a measurable size target |
| Accessibility | Readable text, meaningful labels, keyboard/screen-reader support where applicable | Flutter accessibility checks and manual device review |

Avoid a synthetic load test of thousands of groups unless a measured performance
problem warrants it; for a local student ledger, realistic on-device responsiveness
is the more relevant early check.

## 8. Initial roadmap and decision gates

Use relative timing because the exact semester deadline and available team capacity
are not specified. Confirm both before turning this into dated sprint commitments.

| Stage | Work | Exit criteria |
|---|---|---|
| 0. Validate the problem | Survey 8-10 students; hold 3 short conversations; verify competitor claims and core assumptions | Findings are documented, including negative evidence; team chooses proceed, revise or stop |
| 1. Technical POC | Create a group, add members and expenses, persist locally, calculate balances, test EUR/PLN rates and offline/manual fallback | Core calculations pass edge-case tests; app works offline; iOS distribution question has an evidence-based next step |
| 2. MVP build | Implement the defined group, expense, balance, settlement, summary and backup journeys; add accessibility and error handling | Each in-scope journey has acceptance criteria and tests; no out-of-scope integrations |
| 3. External trial | Give a working build to at least 5 non-team students for one week; observe usage with consent and without collecting ledger contents | Agreed success measure is reported; critical defects fixed; users understand single-owner and backup limits |
| 4. Evaluate | Review adoption, calculation trust, support issues, privacy and platform feedback | Team decides to iterate, broaden testing, or stop; remaining risks are documented |

The Product Discovery Record's goal of five external users for a full week is a useful
early gate, not evidence by itself that the product is commercially viable. Define
"active use" and the calendar deadline with the team before the trial.

## 9. Open decisions

Resolve these before the MVP data model and UI are considered stable:

1. Does one person maintaining the group ledger fit the target workflow?
2. Are unequal splits required for the first trial, or is equal split enough?
3. Which currencies and group settlement currency are in the initial scope?
4. What exact conversion precision and rounding rule will be used?
5. Can an expense be edited/deleted after others have seen it? Is a correction history
   needed?
6. Is JSON backup/restore in the MVP, and should exported backups be encrypted?
7. Is the iOS web build acceptable for the intended testers, or is native iOS
   distribution required?
8. Which local persistence option best supports Android, iOS and any web prototype?
9. How old may a cached exchange rate be before the app asks the user to confirm?
10. What is the semester deadline, team capacity and release channel?

## 10. Assumptions and risks

| Assumption or risk | Why it matters | Action |
|---|---|---|
| Students are dissatisfied with current methods | Existing products may already solve the problem | Conduct planned discovery before full build |
| Offline, no-account use is a meaningful differentiator | Could be a feature users do not value | Ask users to compare benefits with their existing workflow |
| Single-device ownership is acceptable | No cloud sync means no shared live ledger | Validate directly; treat rejection as an architecture change |
| Local storage is sufficient | Device loss can erase records | Test backup/restore and communicate limitations |
| Rate source meets product needs | Stale or misunderstood rates can cause disputes | Verify provider terms and show source/date |
| iOS web distribution will work for testers | Platform behavior may differ from native | Test installation, storage, offline use and sharing on real devices |
| Market comparison remains current | Product features and pricing can change | Recheck official sources and date the comparison |

## 11. AI-assisted work and review

AI assistance may be used to draft documentation, code scaffolding and test ideas.
The team remains responsible for confirming market claims, API terms, privacy
assumptions, arithmetic rules and all generated code. Do not provide AI tools with
participant data, real expense ledgers, credentials or other sensitive information.
This document is an initial proposal and should be updated when user research or
the POC changes an assumption.

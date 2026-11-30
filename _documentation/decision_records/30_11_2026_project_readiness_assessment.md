# DR-001: Erasmus Split - initial project readiness assessment

| Item | Value |
|---|---|
| Date | 30.11.2026 |
| Status | Initial assessment - validate before committing to the MVP |
| Prepared with | AI assistance; team review required |
| Inputs | [Product Discovery Record](../Product%20Discovery%20Record.docx), [user research plan](../internal_notes/customer_meetings.md), [initial architecture and roadmap](../project_documentation/30_11_2026_initial_roadmap_and_architecture.md) |

## 1. Context

Erasmus Split is a proposed Flutter app for exchange students and other groups that
share flat or travel expenses. It aims to make expense entry and settling balances
less confusing, particularly when a group uses EUR, PLN or other currencies. The
proposal favours local storage, offline use, no required account, no ads and no
bank connection.

The discovery record describes a problem the team has experienced and names
existing products, but the planned survey and conversations have not been completed
in the supplied research notes. This is therefore a product hypothesis, not evidence
of validated demand.

## 2. Decision

**Readiness: ready for focused user validation and a technical proof of concept; not
yet ready for a full MVP commitment or a claim of market fit.**

- Competing products already cover expense splitting and multiple currencies. The
  proposed differentiation is a focused, low-friction experience: no required
  account, offline entry, clear exchange-rate details and an easy-to-share summary.
- Validate the problem with the planned survey of 8-10 students and three short
  conversations. Treat these small samples as directional discovery, not market
  proof.
- Build a narrow POC to test local save/load, offline expense entry, deterministic
  balance calculations and the currency-rate fallback.
- Continue to an MVP only if external students agree to use a prototype and the
  single-ledger-owner approach is acceptable to the target groups.
- Do not include real payments, bank integrations, accounts, cloud sync, OCR or
  notifications in the first scope.

## 3. Market and user assessment

The Product Discovery Record identifies Splitwise, Tricount, Splid and Settle Up as
alternatives. It reports that these products already provide many overlapping
features. Its pricing, feature and account requirements are a starting point only;
recheck current official app-store and product information before relying on those
claims in a final presentation.

The most plausible initial users are exchange students sharing accommodation or
travelling in groups. Short-term flatmates and holiday groups are possible secondary
users, but should not distract the first validation effort. In this consumer model,
the people using the app also choose whether to adopt it; there is no separate
business buyer identified.

The strongest risks to desirability are that current tools are good enough, groups
do not want one person to own the ledger, and users will not trust a ledger that
cannot be collaboratively edited or recovered after device loss.

## 4. Feasibility, privacy and regulatory considerations

### Technical and economic

- Flutter and local persistence fit the team's stated course skills and avoid
  per-user server costs in the first version.
- Currency arithmetic is a core correctness risk. Store monetary amounts as integer
  minor units, define conversion and rounding rules, and test split remainders.
- Frankfurter is proposed for reference exchange rates. Verify its current API terms,
  availability and data format before implementation. Cache rates and allow a clearly
  labelled manual rate when offline.
- Local-only storage avoids building a sync service, but means groups depend on the
  ledger owner's device. JSON backup/restore and an understandable sharing flow need
  to be considered early.
- The proposed iOS installable web build is an unresolved platform assumption, not a
  confirmed substitute for a native iOS app. Test offline storage and installation on
  actual supported devices before promising iPhone support.

### Privacy and regulation

The app does not plan to transfer money, hold funds, provide credit or connect to a
bank. That narrows the initial product scope, but does not establish that every
financial-services or consumer-law obligation is inapplicable; check the intended
features and distribution model before release.

Group names, nicknames, notes, expense history and device identifiers may be personal
data when they identify or can be linked to people. Local storage is not automatically
private or GDPR-compliant. Minimise collected information, explain local storage and
sharing, protect data on device, provide deletion/export where appropriate, and avoid
sending expense details to analytics or external services. An exchange-rate request
can reveal network metadata such as an IP address to its provider; disclose and assess
that data flow. The team should confirm its responsibilities with the course
supervisor and, before public distribution, obtain appropriate privacy/legal review.

This assessment is not legal advice or a GDPR compliance sign-off.

## 5. Initial architecture assessment

**Recommended for the POC:** a single Flutter app with clear presentation, domain and
data boundaries; local-first persistence; and a small exchange-rate adapter. Keep
conversion and balance calculations independent of Flutter widgets and storage.

```text
Flutter screens
    -> domain rules (expenses, splits, conversion, balances)
    -> repository interface
        -> local database
        -> cached/manual exchange-rate source
```

There is no backend in the proposed first version. This is appropriate for a
single-device POC, but it does not provide collaborative multi-device use or
automatic recovery. Decide the local database after a short persistence spike; do
not add a package before checking platform support and maintenance. Keep the
repository boundary small so storage can change without rewriting balance rules.

## 6. Main risks and mitigations

| Risk | Impact | Next mitigation |
|---|---|---|
| Existing free tools already satisfy users | Low adoption | Interview users about actual workarounds and switching reasons |
| One person owns the ledger | Group conflict or abandoned records | Test ownership and sharing journeys in research |
| Rounding or split errors | Loss of trust in balances | Integer minor units, explicit rules and edge-case unit tests |
| Stale or unavailable exchange rate | Wrong or disputed totals | Show source/date, cache rates, permit labelled manual rate |
| Device lost or app data cleared | Ledger loss | Prototype JSON export/restore and explain its limitations |
| Expense data shared unintentionally | Privacy harm | Minimise names/notes, review before sharing, no analytics collection |
| iOS web install differs from native behavior | Platform promise not met | Run an iOS feasibility spike before selecting distribution |
| Competitor claims/prices are outdated | Weak market assessment | Verify official current sources and date the comparison |

## 7. Immediate next steps

1. Complete the planned survey and three short conversations; record actual findings
   separately from hypotheses.
2. Confirm v1 decisions: one ledger owner, equal and unequal split support, group
   settlement currency, backup/restore scope and iOS distribution.
3. Build the POC described in the roadmap and test calculation edge cases.
4. Ask at least five students outside the team to use a working prototype for one
   week before calling the initial validation successful.
5. Reassess scope, privacy, platform feasibility and competitor positioning before
   scheduling a polished MVP.

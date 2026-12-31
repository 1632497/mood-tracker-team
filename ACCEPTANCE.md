# Erasmus Split: acceptance criteria

What the first release must do, in terms a user or a test can observe. Issues, tests and
pull requests refer to criteria by ID. A criterion is met only when it has evidence: an
automated test, or a manual check recorded in the pull request.

**Priority:** **M** = must have for the release candidate. **S** = should have; dropped
first if time runs out.

Criteria marked † depend on [ADR-0002](docs/decisions/0002-optional-account-and-cloud-backup.md),
which the team has not accepted yet.

## Example used below

Group "Krakow flat", base currency EUR, members in this order: Ana, Ben, Carla. Ana pays
100.00 PLN for groceries, split equally, at 1 PLN = 0.2350 EUR.

| | Ana | Ben | Carla | Total |
|---|---|---|---|---|
| Share | 7.84 | 7.83 | 7.83 | 23.50 EUR |
| Balance | +15.66 | −7.83 | −7.83 | 0.00 EUR |

## 1. Groups

| ID | Criterion | |
|---|---|---|
| GRP-1 | Without an account, the user creates a group with a name, a base currency and at least two nicknames. It appears in the group list. | M |
| GRP-2 | An empty name, fewer than two members or a repeated nickname shows a message next to the field, and nothing is saved. | M |
| GRP-3 | With no groups, the list explains what to do and offers a button to create one. | M |
| GRP-4 | The app states that the ledger is stored on this device. | M |
| GRP-5 | Groups and their contents are still there after the app is closed and reopened. | M |
| GRP-6 | Deleting a group asks for confirmation and removes all its local data. | M |
| GRP-7 | A member who appears in an expense or a settlement cannot be removed; the app says why. | S |

## 2. Expenses

| ID | Criterion | |
|---|---|---|
| EXP-1 | The user records a description, amount, currency, payer and participants. | M |
| EXP-2 | A zero, negative or non-numeric amount, or no participants, shows a message and nothing is saved. | M |
| EXP-3 | In an equal split, shares add up exactly to the total. Remaining minor units go one by one to participants in group order: 7.84, 7.83, 7.83 in the example. | M |
| EXP-4 | In an unequal split by amounts, saving is possible only when the shares add up to the total; the app shows the difference. | M |
| EXP-5 | Before saving, a converted expense shows the original amount, converted amount, rate, rate date and source. | M |
| EXP-6 | The user can edit or delete an expense. Balances update at once on every screen. | M |

## 3. Exchange rates

| ID | Criterion | |
|---|---|---|
| FX-1 | Online, the app proposes a reference rate for the currency pair and marks it `API`. | M |
| FX-2 | Offline, it proposes the last saved rate, marks it `cached` and shows its date. | M |
| FX-3 | The user can always type a rate, marked `manual`. With no saved rate, this is the only option and the app says so. | M |
| FX-4 | A new rate never changes an expense that is already saved. | M |
| FX-5 | A rate request contains currencies and dates only, never names, descriptions or amounts. | M |

## 4. Balances and settlements

| ID | Criterion | |
|---|---|---|
| BAL-1 | The group shows each member's net balance in the base currency. Balances always add up to zero. | M |
| BAL-2 | The app suggests who should pay whom. Following every suggestion leaves all balances at zero, with at most one payment fewer than the members who have a balance. | M |
| BAL-3 | The user records a payment made outside the app. The app says that it does not move or verify money. | M |
| BAL-4 | Tapping a balance shows the expenses and settlements behind it. | S |

## 5. Sharing and backup files

| ID | Criterion | |
|---|---|---|
| SHR-1 | The user previews a plain-text summary and shares it through the system share sheet. | M |
| SHR-2 | The user exports a group to JSON and restores it with identical balances. | M |
| SHR-3 | A damaged or unsupported file shows an error and changes no existing data. | M |
| SHR-4 | Before export, the app warns that the file contains names and expenses. | S |

## 6. Optional account and cloud backup †

| ID | Criterion | |
|---|---|---|
| ACC-1 | Every criterion in sections 1 to 5 works without signing in. | M |
| ACC-2 | The user registers, signs in and signs out with an email and a password. A wrong password shows a clear message. | M |
| ACC-3 | Before registration, the app says what is stored on the server and why, and links to the privacy policy. | M |
| ACC-4 | A signed-in user backs up a group and restores it on another device with identical balances. | M |
| ACC-5 | Repeating a backup after a lost connection creates no duplicates. | M |
| ACC-6 | If the server holds a version this device has not seen, the app asks before replacing it. | M |
| ACC-7 | One user can never read or change another user's backup, even by calling the API directly. Checked with two invented users. | M |
| ACC-8 | The user deletes the account and all its server data from inside the app. Local groups stay. | M |

## 7. Quality of every screen

| ID | Criterion | |
|---|---|---|
| UX-1 | Loading, empty and error states are visible, and errors say what to do next. No raw exception reaches the user. | M |
| UX-2 | No overflow at 320 logical pixels wide, nor with text at 200 %. | M |
| UX-3 | Controls and amounts are understandable with TalkBack; colour is never the only signal. | M |
| UX-4 | Text contrast is at least 4.5:1 and touch targets at least 48 × 48. | M |
| UX-5 | An unknown address or ID shows a not-found view with a way back. | M |

## 8. Release candidate

| ID | Criterion | |
|---|---|---|
| REL-1 | CI runs the quality gate on every pull request. | M |
| REL-2 | CI builds a signed Android release from a version tag, and it runs on a real phone. | M |
| REL-3 | The repository and its history contain no secrets or real personal data. | M |
| REL-4 | `docs/release/` holds the documents required by the course's Launch guide, including the data inventory, risk table, privacy policy and draft store listing. | M |
| REL-5 | At least five students outside the team use the app for one week, against criteria fixed beforehand. | M |

## Out of scope

Payments or bank connections; simultaneous editing by several people; receipt scanning;
push notifications; ads and analytics; mandatory accounts; publishing in the app stores.

## Definition of done

An issue is done when its criteria have evidence, the quality gate passes, a teammate has
reviewed it, it is merged through a pull request, and the documents it affects are updated.

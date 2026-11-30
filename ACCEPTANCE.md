# MVP ACCEPTANCE CRITERIA: Erasmus Split

## 1. Create and manage a group ledger
- User can create a new group with a short name, base/settlement currency (e.g., EUR, PLN), and member nicknames without registering an account.
- App clearly indicates that the ledger is stored locally on the current device.

## 2. Record multi-currency expenses
- Ledger owner can add an expense with description, amount, currency, payer, and participating members (equal or unequal split).
- All monetary amounts are stored and calculated as integer minor units (e.g., cents, grosze) with no rounding loss.
- Converted expenses display the original amount, converted amount, exchange rate value, date, and source (`API`, `cached`, or `manual`).

## 3. View balances and record settlements
- Group view displays each member's net balance and a simplified settlement suggestion in the group's base currency.
- Ledger owner can mark a debt as settled outside the app without processing real money or bank transfers.

## 4. Offline capability, sharing, and backup
- Core group and expense operations work without an internet connection (using cached rates or manual rate entry).
- Owner can preview and share a plain-text settlement summary via the device's native share sheet.
- Owner can export and restore a full JSON backup of the group ledger.

## 5. Design system and accessibility
- Consistent Material 3 design system across all screens, responsive on narrow mobile viewports without overflow.
- Meaningful accessibility labels/identifiers for VoiceOver and TalkBack on interactive controls and summary values.
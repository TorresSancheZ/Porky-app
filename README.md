# Porky

A personal finance app for iPhone, built natively with **SwiftUI** and **SwiftData**. Everything stays on the device:
no account, no server, no analytics.

> The app's interface is in Spanish.

<p align="center">
  <img src="docs/screenshots/summary.png" width="260" alt="Summary">
  <img src="docs/screenshots/transactions.png" width="260" alt="Transactions with calendar">
  <img src="docs/screenshots/new-transaction.png" width="260" alt="New transaction">
</p>
<p align="center"><sub>Screenshots taken on the simulator with generated test data.</sub></p>

## Features

- **Transactions:** quick entry with a cash-register style keypad, list grouped by day with daily totals, search and
  advanced filters, tags, swipe to delete and an optional receipt photo.
- **Calendar:** month grid inside the transactions tab (income and expense dots, swipe between months, tap a day to
  filter) and infinite scroll back through the history.
- **Summary:** monthly dashboard with a balance sparkline, income vs. expenses, spending by category (Swift Charts
  donut that jumps to the filtered list) and daily spending bars.
- **Budgets:** optional monthly limit per category, with a warning while adding an expense that would go over it.
- **Savings goals:** progress, deposits and withdrawals, history and a projection of the date you will reach the goal.
- **Recurring transactions:** rules with a pending inbox and local reminders (UserNotifications).
- **Receipt scanner:** OCR with VisionKit and Vision to prefill amount, date and merchant.
- **Insights:** natural-language tips from the month's data (pace of spending, budgets exceeded) and detection of
  small recurring "ant" expenses.
- **Privacy:** optional Face ID lock (the content is not built until you unlock), shake to hide amounts, and a privacy
  cover when the app goes to the background.
- **Backups:** manual export/import and automatic backups to a file.
- **Design:** fully dark "liquid glass" design system (theme tokens, glass cards, floating tab bar, shared sheet
  chrome).

## Architecture

```
Porky/       SwiftUI app: features (one folder per tab), design system and app state
SharedKit/   Swift package with the SwiftData models and all the pure logic, covered by tests
docs/perf/   performance baseline and an Instruments guide
project.yml  XcodeGen spec (the .xcodeproj is generated, not committed)
```

- Money is always `Decimal`; balances are computed, never stored.
- The logic that matters (finance, budgets, savings projections, calendar layout, transaction windowing, recurring
  rules, insights, backups) lives in `SharedKit` as pure types and is developed test-first: **151 tests** with Swift
  Testing.
- Performance: a debug seeder generates 5,000 transactions; the summary uses month-bounded `@Query` predicates and the
  list filters and groups in a single pass, measured with signposts and Instruments (`docs/perf/`).

## Requirements

- Xcode 26 or later, iOS 26 deployment target
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## Build and run

```bash
xcodegen generate
open Porky.xcodeproj
```

Run on a simulator directly. To run on a device, choose your own team in *Signing & Capabilities* (and change the
bundle identifier if needed).

Tests:

```bash
cd SharedKit && swift test
```

## About

Built by [Iván Torres](https://github.com/TorresSancheZ) as a personal project, with AI-assisted development
(Claude Code) under a spec → plan → test-first workflow, and every feature checked on a real iPhone.

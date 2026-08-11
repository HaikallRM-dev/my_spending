# My Spending

A local-first **group expense tracker** built with Flutter. Track shared and
personal spending per group, scan receipts with OCR (web), and visualise
breakdown with charts. Data stays on the device (SQLite / WASM).

## Features (v3)

- **Groups** — create personal or shared groups with a name, category
  (Travel / Food / Bills / Shopping / Others), colour, role and currency.
- **Multi-currency** — MYR, USD, SGD, IDR, BND, THB, GBP, EUR. New groups
  default to the currency set in **Settings → Mata Wang Default** (editable
  per group when creating).
- **Transactions** — add / edit / delete expenses, tap to edit, swipe left to
  delete (with confirm). Filter by month.
- **OCR receipt scan** — snap or pick a receipt; text is read and the amount /
  description are auto-filled into the add form. *Web-only* (Tesseract.js); on
  other platforms a clear "not supported" message is shown.
- **Charts** — pie chart of spend by category + 6-month trend bar chart
  (fl_chart).
- **Settings** — language (Bahasa Melayu / English), theme (system / light /
  dark) and default currency, persisted via `shared_preferences`.
- **Local-first** — SQLite on mobile/desktop, SQLite WASM (IndexedDB) on web.

## Project structure

```
lib/
  main.dart                 # entry: DB factory setup + app shell (tabs)
  home_page.dart            # list of groups, search, filter chips, FAB
  create_group_modal.dart   # bottom-sheet to create a group (incl. currency)
  group_detail_page.dart    # group totals, transactions, charts, OCR scan
  database_helper.dart      # SQLite singleton (groups + transactions)
  models/                   # Group, ExpenseTransaction
  services/                 # settings_service, ocr_service (+ web/stub)
  reports/charts.dart       # CategoryPieChart, MonthlyTrendChart
  utils/money.dart          # currency symbols + formatting
  settings_screen.dart      # language / theme / default currency
test/widget_test.dart       # smoke test (home renders + create modal opens)
```

## Getting started

```bash
flutter pub get
flutter analyze      # should report 0 issues
flutter test         # runs the smoke test
flutter run          # run on a connected device / emulator
flutter build apk    # Android release build
flutter build web    # web build (OCR + WASM SQLite supported)
```

## Notes

- OCR (`Scan Receipt`) is implemented for **web only**; the Android/iOS stub
  throws a clear `UnsupportedError` so the UI shows a friendly message instead
  of crashing.
- `login_screen.dart` / `register_screen.dart` are legacy prototype screens
  (unused by `main.dart`) — safe to delete or wire in later if auth is wanted.

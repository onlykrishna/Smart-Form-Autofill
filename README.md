# Smart Form Autofill (Flutter)

A **Flutter** mobile application demonstrating intelligent, local-first form autofill across personal, contact, and address forms with encrypted storage, history tracking, and typeahead suggestions.

## Overview

Smart Form Autofill reduces repetitive mobile form entry by persisting structured user profiles, addresses, and field histories locally using SQLite (`sqflite`), Hive, and `flutter_secure_storage`, then surfacing real-time typeahead completions and input masks.

## Key Features

- **Smart Typeahead Field (`AutofillTextField`):** Suggests previously saved entries dynamically as users type.
- **Multi-Category Forms:** Dedicated modules for Personal, Contact, and Address forms with formatters (`mask_text_input_formatter`) and email validation (`email_validator`).
- **Hybrid Local Persistence:** Combines `sqflite` relational storage, `hive` fast local boxes, `shared_preferences`, and `flutter_secure_storage` for sensitive fields.
- **Saved Data & History Manager:** Inspect, manage, and reuse saved form profiles and history records.

## Tech Stack

- **Framework:** Flutter, Dart, GetX
- **Storage & Security:** SQLite (`sqflite`), Hive, SharedPreferences, Flutter Secure Storage
- **Input & UX:** `flutter_typeahead`, `mask_text_input_formatter`, `email_validator`, `intl`

## Setup & Installation

```bash
flutter pub get
flutter run
```

## Recommended Improvements

- Add screenshots showing typeahead autofill suggestions and saved profile management.
- Add unit tests for `autofill_service.dart` and `database_service.dart`.

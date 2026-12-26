# Vaulta — Verification Report

Captured from real runs on **2026-12-26** inside `Source-Code/` (`Flutter 3.50.4`, `Dart 3.14.4`).

## Static Analysis (`flutter analyze`)

- **Exit code:** `0`
- **Errors:** `0`
- **Warnings:** `0`
- **Info hints:** `34` (all informational `package:flutter/material.dart` → `package:material_ui/material_ui.dart` migration notices on Flutter 3.50; zero `unnecessary_underscores` or unused import issues)

## Automated Tests (`flutter test`)

- **Total tests:** `14 / 14 passed` (`00:05 +14: All tests passed!`)
- **Suites:**
  - `test/models_test.dart` (4 tests) — `UserAccount`, `VaultDocument`, `ApplicationStatus`/`ApplicationRecord`, `ChecklistItem`, `LearningRecord`, `SupportTicket`
  - `test/store_workflows_test.dart` (3 tests) — bookmarks, search history, guidance steps, application submission/status updates, learning records, support tickets, admin broadcast, WhatsApp URL update, and demo reset
  - `test/screens_test.dart` (4 tests) — `ServicesScreen`, `VaultScreen`, `EligibilityCheckerScreen`, `ChecklistScreen`, `FaqScreen`
  - `test/widget_test.dart` (3 tests) — `AuthScreen`, demo login to `MainShell`, and `VaultaStore` auth/PIN/eligibility/document/checklist flows

## Android Release Build (`flutter build apk --release`)

- **Result:** Succeeded (`622.5s`)
- **Local artifact:** `apk/vaulta-1.0.0.apk` (`51.01 MB`, `53,488,860` bytes; excluded from Git)
- **Font tree-shaking:**
  - `CupertinoIcons.ttf`: 257,628 → 844 bytes (99.7% reduction)
  - `MaterialIcons-Regular.otf`: 1,645,184 → 17,772 bytes (98.9% reduction)

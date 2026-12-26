# Vaulta

> **Offline-first Citizen Document Vault, Government Services & Guidance Mobile Application**

| Field | Value |
|---|---|
| **Application Name** | Vaulta |
| **Application ID** | `com.example.vaulta` |
| **Version** | `1.0.0+1` (`versionName: 1.0.0`, `versionCode: 1`) |
| **Platforms** | Android & Web |
| **Source Folder** | [`Source-Code/`](Source-Code/) |
| **Implementation Plan** | [`IMPLEMENTATION_PLAN.md`](IMPLEMENTATION_PLAN.md) |
| **Release APK** | `apk/vaulta-1.0.0.apk` (`51.01 MB`, local build artifact — not committed to Git) |

---

## Description

**Vaulta** is an offline-first Flutter mobile application that brings personal document storage, government service and scheme discovery, eligibility evaluation, step-by-step application guidance, progress tracking, checklists, civic learning records, support ticketing, community mentorship, and admin tools together in a single unified Material 3 interface.

All user data—accounts, document metadata, checklists, applications, learning records, notifications, support tickets, and security preferences—is stored locally on the device so the app works reliably even without internet connectivity. Sensitive accounts and vault PINs are stored as salted SHA-256 hashes (never plain text).

---

## Target End Users

| User Group | How They Use Vaulta |
|---|---|
| **General Citizens** | Store and categorize identity, address, financial, and medical documents offline; track renewals and expiry alerts. |
| **Students** | Discover scholarships, verify eligibility, cross-check required documents, track approvals, and log civic learning guides. |
| **Families & First-Time Homebuyers** | Evaluate health shield and housing subsidy eligibility, organize income proofs, and manage family checklists. |
| **Job Seekers & Micro-Entrepreneurs** | Explore youth skill grants and starter loans, follow step-by-step guidance, and track application status milestones. |
| **Community Mentors** | Support applicants through the integrated Mentor WhatsApp Group schedule, guidelines, and invite hub. |
| **Administrators** | Monitor KPIs (users, documents, applications, open tickets), advance application statuses, resolve support tickets, and broadcast in-app announcements via the Admin Dashboard. |

---

## Tech Stack

| Layer | Technology / Package | Version | Purpose |
|---|---|---|---|
| **Framework** | Flutter (stable channel) | `3.50.4` | Cross-platform UI for Android & Web |
| **Language** | Dart SDK | `^3.14.4` | Application logic and strongly typed models |
| **UI System** | Material 3 (`material_ui`) | `^1.1.0` | Light & Dark responsive themes, navigation bar, dialogs, cards |
| **Icons** | `cupertino_icons` | `^1.0.8` | Supplementary icon support |
| **State Management** | `ChangeNotifier` + `InheritedNotifier` (`VaultaStore` / `VaultaScope`) | Built-in | Reactive, lightweight global state with zero heavy external dependencies |
| **Local Persistence** | `shared_preferences` | `^2.5.6` | Offline-first JSON storage for users, vault docs, applications, checklists, notifications, tickets, and settings |
| **Security & Hashing** | `crypto` | `^3.0.8` | Salted SHA-256 hashing for user passwords and 4-digit Vault PIN lock |
| **File Picking** | `file_picker` | `^13.6.3` | Device file selection for Document Upload and local image preview |
| **External Links** | `url_launcher` | `^6.3.3` | Opening official government portals and the Mentor WhatsApp Group invite link |
| **Android Build** | Gradle Kotlin DSL (`build.gradle.kts`), JDK 17 (Temurin), Android SDK 36.0.0 | API 36 | Release APK compilation & icon tree-shaking |
| **Testing & Linting** | `flutter_test`, `flutter_lints` | `^6.0.0` | Unit/widget tests and static analysis |

---

## Technical Flow

```mermaid
flowchart TD
    A["App Launch (main.dart)"] --> B["Initialize VaultaStore & Load SharedPreferences"]
    B --> C{"Session Active?"}
    C -- "No" --> D["AuthScreen (#1 Login / Registration / Demo Access)"]
    D -- "SHA-256 Verify / Register" --> B
    C -- "Yes" --> E["MainShell (#25 Bottom Navigation)"]

    E --> T1["Home Dashboard (#2)"]
    E --> T2["Government Services (#3)"]
    E --> T3["Document Vault (#4)"]
    E --> T4["Topic Based Guidance (#17)"]
    E --> T5["Profile & Hub (#21)"]

    T1 --> S1["Smart Search (#9)"]
    T1 --> N1["Notifications (#15)"]
    T1 --> CL["Personal Checklist (#14)"]
    T1 --> WA["Mentor WhatsApp Group (#24)"]

    T2 --> SD["Scheme Details (#16)"]
    SD --> EC["Eligibility Checker (#6)"]
    SD --> RD["Required Documents (#7)"]
    SD --> SG["Step-by-step Guidance (#8)"]
    SD --> AP["Application Process (#12)"]
    AP --> PT["Progress Tracker (#13)"]

    T3 --> DC["Document Categories (#5)"]
    T3 --> DU["Document Upload (#10 - file_picker)"]
    T3 --> PG{"PIN Lock Check (#22)"}
    PG -- "Verified / Unlocked" --> DP["Document Preview (#11)"]

    T4 --> LR["Learning Records (#18)"]

    T5 --> SEC["Document Security (#22)"]
    T5 --> FAQ["FAQs (#19)"]
    T5 --> SUP["Help & Support (#20)"]
    T5 --> ADM["Admin Dashboard (#23)"]

    EC & RD & AP & PT & DU & CL & LR & SUP & ADM --> STORE["VaultaStore (ChangeNotifier)"]
    STORE --> PREFS[("Local Storage (SharedPreferences JSON)")]
    SD & WA --> EXT["External Browser / WhatsApp (url_launcher)"]
```

### Runtime Data Flow
1. **Bootstrap:** `main()` initializes `VaultaStore`, loads persisted JSON collections from `SharedPreferences` (seeding offline demo data on first launch), and applies the saved light/dark Material 3 theme.
2. **Authentication Gate:** `VaultaApp` routes logged-out users to `AuthScreen` (`#1`). Passwords are validated against salted SHA-256 hashes before saving the active user session.
3. **Navigation & Feature Hub:** Authenticated users enter `MainShell` (`#25`), which hosts an `IndexedStack` with 5 primary tabs (**Home**, **Services**, **Vault**, **Learn**, **Profile**) and pushes dedicated screens for all 25 modules.
4. **Cross-Module Integration:**
   - **Vault → Required Docs → Application Wizard:** `VaultaStore.hasDocumentByTitle()` automatically checks stored documents against any scheme's required list and pre-selects matching docs in the application wizard.
   - **Profile → Eligibility Checker:** Updating age, annual income, or occupation updates eligibility scoring across the entire catalog immediately.
   - **Actions → Notifications & Admin:** Submitting applications, completing guides, adding documents, resolving tickets, and sending admin broadcasts all emit live in-app notifications updating badge counters immediately.
5. **Security Layer:** Sensitive documents and vault access can be protected with a 4-digit PIN (hashed with SHA-256) and masked document numbers (`•••• •••• 1234`) before rendering previews.
6. **Persistence:** Every mutation calls `notifyListeners()` for instant UI updates and persists the updated state asynchronously to `SharedPreferences`.

---

## Included Modules (25)

1. Login and Registration
2. Home Dashboard
3. Government Services
4. Document Storage
5. Document Categories
6. Eligibility Checker
7. Required Documents
8. Step-by-step Guidance
9. Smart Search
10. Document Upload
11. Document Preview
12. Application Process
13. Progress Tracker
14. Personal Checklist
15. Notifications
16. Government Scheme Details
17. Topic Based Guidance
18. Learning Records
19. Frequently Asked Questions
20. Help and Support
21. User Profile Management
22. Document Security
23. Admin Dashboard
24. Mentor WhatsApp Group
25. Complete Mobile App Integration

---

## Project Structure

```text
.
├── README.md                  # Project overview, tech stack & technical flow
├── IMPLEMENTATION_PLAN.md     # Architecture, module map & milestones
├── CHANGELOG.md               # Commit-by-commit progression history
├── Source-Code/               # Flutter application root
│   ├── pubspec.yaml
│   ├── android/               # Android Gradle Kotlin DSL & Manifest
│   ├── web/                   # Web entry point & icons
│   ├── test/widget_test.dart  # Widget & store unit tests
│   └── lib/
│       ├── main.dart          # Entry point & store bootstrap
│       ├── app.dart           # MaterialApp, themes & auth routing
│       ├── theme/             # Material 3 light & dark themes
│       ├── models/            # Typed models with JSON serialization
│       ├── data/              # Offline catalog seed data
│       ├── state/             # VaultaStore (ChangeNotifier) & VaultaScope
│       ├── widgets/           # Shared cards, badges, PIN dialog & helpers
│       └── screens/           # auth, home, services, vault, search,
│                              # checklist, notifications, learn, support,
│                              # profile, admin, main_shell.dart
├── apk/                       # Release APK output folder (README tracked)
├── assets/                    # Screenshots directory
└── setup/                     # Agent skill, AGENTS.md & Windows keylogger tooling
```

---

## Demo Accounts

Quick-fill buttons are built directly into the Sign In screen:

- **Demo Citizen:** `aarav@vaulta.local` / `vaulta123`
- **Demo Admin:** `admin@vaulta.local` / `admin123`

---

## Running & Building

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test

# Run in Chrome (web preview)
flutter run -d chrome --web-port=8080

# Run on a connected Android device/emulator
flutter run

# Build Release APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

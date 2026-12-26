# Vaulta — Implementation Plan

## Goal
Build **Vaulta**, an offline-first Flutter mobile application (Android & Web) that helps citizens securely store and organize personal documents, discover government services and schemes, check eligibility, follow step-by-step application guidance, track progress, manage checklists and learning records, and access support/admin tools — all across 25 integrated modules.

**Outcome:** Opening Vaulta gives users a polished Material 3 experience (light & dark themes) with full offline persistence, working authentication (demo user + demo admin), document vault with PIN lock and preview, smart search, scheme eligibility checker, application wizard & tracker, learning center, FAQ/support, WhatsApp mentor hub, and admin dashboard — built and verified into a downloadable release APK (`apk/vaulta-1.0.0.apk`).

## Screens & Navigation (All 25 Modules)

### Bottom Navigation (5 Tabs)
1. **Home** — Home Dashboard (`#2`)
2. **Services** — Government Services (`#3`)
3. **Vault** — Document Storage (`#4`) & Categories (`#5`)
4. **Learn** — Topic Based Guidance (`#17`) & Learning Records (`#18`)
5. **Profile** — User Profile Management (`#21`) & quick hub to Security, Admin, Support, FAQ, Checklist, Notifications, WhatsApp Group

### Full Module Mapping
| # | Module | Screen / Component |
|---|---|---|
| 1 | Login and registration | `lib/screens/auth/auth_screen.dart` |
| 2 | Home Dashboard | `lib/screens/home/home_dashboard_screen.dart` |
| 3 | Government Services | `lib/screens/services/services_screen.dart` |
| 4 | Document Storage | `lib/screens/vault/vault_screen.dart` |
| 5 | Document Categories | `lib/screens/vault/categories_screen.dart` |
| 6 | Eligibility Checker | `lib/screens/services/eligibility_checker_screen.dart` |
| 7 | Required Documents | `lib/screens/services/required_docs_screen.dart` |
| 8 | Step-by-step Guidance | `lib/screens/services/guidance_screen.dart` |
| 9 | Smart Search | `lib/screens/search/smart_search_screen.dart` |
| 10 | Document Upload | `lib/screens/vault/document_upload_screen.dart` |
| 11 | Document Preview | `lib/screens/vault/document_preview_screen.dart` |
| 12 | Application Process | `lib/screens/services/application_process_screen.dart` |
| 13 | Progress Tracker | `lib/screens/services/progress_tracker_screen.dart` |
| 14 | Personal Checklist | `lib/screens/checklist/checklist_screen.dart` |
| 15 | Notifications | `lib/screens/notifications/notifications_screen.dart` |
| 16 | Government Scheme Details | `lib/screens/services/scheme_detail_screen.dart` |
| 17 | Topic Based Guidance | `lib/screens/learn/topic_guidance_screen.dart` |
| 18 | Learning Records | `lib/screens/learn/learning_records_screen.dart` |
| 19 | Frequently Asked Questions | `lib/screens/support/faq_screen.dart` |
| 20 | Help and Support | `lib/screens/support/help_support_screen.dart` |
| 21 | User Profile Management | `lib/screens/profile/profile_screen.dart` |
| 22 | Document Security | `lib/screens/profile/security_screen.dart` |
| 23 | Admin Dashboard | `lib/screens/admin/admin_dashboard_screen.dart` |
| 24 | Mentor WhatsApp Group | `lib/screens/support/whatsapp_group_screen.dart` |
| 25 | Complete Mobile App Integration | `lib/app.dart` + `lib/screens/main_shell.dart` + `lib/state/vaulta_store.dart` |

## Data Model & Persistence (Offline-First)
- **State management:** Pure Flutter `ChangeNotifier` (`VaultaStore`) + `ListenableBuilder` / `VaultaScope` (`InheritedNotifier`) — zero heavy external state dependencies.
- **Storage:** `shared_preferences` storing versioned JSON blobs for:
  - Registered users & active session (SHA-256 hashed passwords via `crypto`)
  - User profile details (used directly by Eligibility Checker)
  - Stored document metadata (+ optional small base64 image previews)
  - Submitted applications & timeline status
  - Personal checklist items
  - In-app notifications & admin broadcasts
  - Guidance step completion & learning records
  - Support tickets & FAQ state
  - Security preferences (SHA-256 hashed 4-digit PIN, vault lock toggle, masked ID mode)
  - Bookmarked schemes, recent searches, theme mode
- **Seeded catalog data:** Rich offline catalog of government services/schemes, eligibility rules, required documents, step-by-step guides, learning topics, and FAQs in `lib/data/seed_data.dart`.

## Theme & Folder Structure
- **Theme:** Material 3 light & dark (`lib/theme/app_theme.dart`) — civic navy/blue primary (`#1E3A8A` / `#3B82F6`), teal secondary (`#0F766E`), clean rounded cards, consistent spacing & typography.
- **Folder layout under `Source-Code/lib/`:**
  - `main.dart` — bootstrap & store initialization
  - `app.dart` — `MaterialApp`, theme binding, auth gate, PIN lock gate
  - `theme/app_theme.dart` — Material 3 light/dark `ThemeData`
  - `models/models.dart` — typed immutable models with `toJson`/`fromJson`
  - `data/seed_data.dart` — services, schemes, guides, FAQs, demo records
  - `state/vaulta_store.dart` — global offline-first `ChangeNotifier` store & `VaultaScope`
  - `widgets/common_widgets.dart` — shared UI components, badges, section headers, PIN pad dialog
  - `screens/` — feature folders: `auth/`, `home/`, `services/`, `vault/`, `search/`, `checklist/`, `notifications/`, `learn/`, `support/`, `profile/`, `admin/`, `main_shell.dart`

## Milestones
| Milestone | Delivers | Verification | Status |
|---|---|---|---|
| M1 | Project scaffold, theme, models, seed data, offline store | `flutter analyze` | Done |
| M2 | Login/Registration (#1), Main Shell (#25), Home Dashboard (#2), Smart Search (#9) | `flutter analyze`, widget tests | Done |
| M3 | Vault (#4), Categories (#5), Upload (#10), Preview (#11), Document Security (#22) | `flutter analyze`, unit & widget tests | Done |
| M4 | Services (#3), Scheme Details (#16), Eligibility Checker (#6), Required Docs (#7), Guidance (#8), Application Wizard (#12), Progress Tracker (#13) | `flutter analyze`, unit & widget tests | Done |
| M5 | Checklist (#14), Notifications (#15), Topic Guidance (#17), Learning Records (#18) | `flutter analyze`, unit & widget tests | Done |
| M6 | FAQ (#19), Help & Support (#20), Profile (#21), Admin Dashboard (#23), Mentor WhatsApp Group (#24), Release APK | `flutter analyze`, `flutter test`, `flutter build apk --release` | Done (`apk/vaulta-1.0.0.apk`, 51.01 MB) |

## Risks & Open Questions
- **WhatsApp group link:** Uses a configurable placeholder invite URL opened via `url_launcher` with copy-link fallback (never hardcoding a private invite).
- **Large document binaries:** File picker stores real file metadata and image bytes up to ~512 KB locally; larger files store safe metadata entries to stay within `shared_preferences` limits.
- **No backend server:** Auth, Admin Dashboard, and application status tracking are offline-first local simulations clearly labeled as local/demo data.
- **Keystore signing:** Release APK uses the standard debug signing config generated by `flutter create` for easy sideloading/testing.

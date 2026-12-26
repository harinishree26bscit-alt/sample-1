# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [56b8e01] - 2026-12-26 19:53:16 IST

- **Progression**: `c9167f7` --> `6df7158` --> `56b8e01`
- **Old Commit Hash**: `c9167f7`
- **New Commit Hash**: `56b8e01`
- **Timestamp (IST)**: `2026-12-26 19:53:16 IST`
- **Commit Message**: `docs(plan): mark milestones verified and document screenshot layout`

### Progression Summary
Updated IMPLEMENTATION_PLAN.md milestones M1-M6 with verified completion status and release APK metadata.
Updated assets/README.md with numbered Vaulta screenshot naming guidance.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__19-00-40.log (1,502 bytes) is the latest session log from 2026-12-26.
It records the VS Code session leading into these documentation, test, and feature commits.
No sensitive credentials or raw keystrokes are reproduced in this changelog.

---

## [c9167f7] - 2026-12-26 19:53:15 IST

- **Progression**: `64c7ef1` --> `d81dd46` --> `c9167f7`
- **Old Commit Hash**: `64c7ef1`
- **New Commit Hash**: `c9167f7`
- **Timestamp (IST)**: `2026-12-26 19:53:15 IST`
- **Commit Message**: `feat(profile): add local JSON data export and demo reset controls`

### Progression Summary
Added Local Data Management controls inside ProfileScreen to copy a formatted JSON snapshot of profile and record counts to clipboard and restore default demo data after confirmation.
Verified with flutter analyze (0 errors, 0 warnings) and flutter test (14/14 passing).

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__19-00-40.log (1,502 bytes) is the latest session log from 2026-12-26.
It records the VS Code session leading into these documentation, test, and feature commits.
No sensitive credentials or raw keystrokes are reproduced in this changelog.

---

## [64c7ef1] - 2026-12-26 19:53:14 IST

- **Progression**: `5fc0c2a` --> `0037874` --> `64c7ef1`
- **Old Commit Hash**: `5fc0c2a`
- **New Commit Hash**: `64c7ef1`
- **Timestamp (IST)**: `2026-12-26 19:53:14 IST`
- **Commit Message**: `test(ui): add widget tests for services, vault, checklist, and faq`

### Progression Summary
Added Source-Code/test/screens_test.dart pumping ServicesScreen, VaultScreen, EligibilityCheckerScreen, ChecklistScreen, and FaqScreen against VaultaStore.
Verified zero layout overflows and all 4 widget tests pass.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__19-00-40.log (1,502 bytes) is the latest session log from 2026-12-26.
It records the VS Code session leading into these documentation, test, and feature commits.
No sensitive credentials or raw keystrokes are reproduced in this changelog.

---

## [5fc0c2a] - 2026-12-26 19:53:12 IST

- **Progression**: `7734d36` --> `7246a41` --> `5fc0c2a`
- **Old Commit Hash**: `7734d36`
- **New Commit Hash**: `5fc0c2a`
- **Timestamp (IST)**: `2026-12-26 19:53:12 IST`
- **Commit Message**: `test(store): add tests for applications, learning, tickets, and admin flows`

### Progression Summary
Added Source-Code/test/store_workflows_test.dart testing bookmarks, search history, guidance steps, application submission/status advancement, learning records, support tickets, admin broadcasts, WhatsApp URL updates, and demo reset.
Verified all 3 tests pass under flutter test.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__19-00-40.log (1,502 bytes) is the latest session log from 2026-12-26.
It records the VS Code session leading into these documentation, test, and feature commits.
No sensitive credentials or raw keystrokes are reproduced in this changelog.

---

## [7734d36] - 2026-12-26 19:53:11 IST

- **Progression**: `5036c57` --> `1bb5d50` --> `7734d36`
- **Old Commit Hash**: `5036c57`
- **New Commit Hash**: `7734d36`
- **Timestamp (IST)**: `2026-12-26 19:53:11 IST`
- **Commit Message**: `test(models): add JSON serialization and document helper tests`

### Progression Summary
Added Source-Code/test/models_test.dart with 4 unit tests covering UserAccount, VaultDocument masking/size/expiry helpers, ApplicationStatus progression, and JSON round-trips.
Verified all 4 tests pass under flutter test.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__19-00-40.log (1,502 bytes) is the latest session log from 2026-12-26.
It records the VS Code session leading into these documentation, test, and feature commits.
No sensitive credentials or raw keystrokes are reproduced in this changelog.

---

## [5036c57] - 2026-12-26 19:32:11 IST

- **Progression**: `14099bc` --> `27cb2e6` --> `5036c57`
- **Old Commit Hash**: `14099bc`
- **New Commit Hash**: `5036c57`
- **Timestamp (IST)**: `2026-12-26 19:32:11 IST`
- **Commit Message**: `docs(project): update app description and apk/source setup guides`

### Progression Summary
Updated Source-Code/pubspec.yaml description to reflect Vaulta instead of the default Flutter placeholder.
Rewrote Source-Code/README.md with Vaulta-specific commands and folder overview for all 25 modules.
Updated apk/README.md with exact local vaulta-1.0.0.apk metadata, package ID, version, and adb install command.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__19-00-40.log (1,502 bytes) remains the latest session log from 2026-12-26.
It matches the documentation and commit-granularity updates requested in VS Code.
No sensitive credentials or raw keystrokes are reproduced in this changelog.

---

## [14099bc] - 2026-12-26 19:27:55 IST

- **Progression**: `90be383` --> `0bcf331` --> `d92e62d` --> `14099bc`
- **Old Commit Hash**: `d92e62d`
- **New Commit Hash**: `14099bc`
- **Timestamp (IST)**: `2026-12-26 19:27:55 IST`
- **Commit Message**: `docs(readme): document Vaulta metadata, tech stack, users, and flow`

### Progression Summary
Replaced the placeholder README with full Vaulta project documentation including name, application ID (com.example.vaulta), version (1.0.0+1), and description.
Documented target end users across citizens, students, families, job seekers, mentors, and administrators.
Added the verified tech stack table, all 25 integrated modules, project directory layout, demo accounts, and run/build commands.
Included a Mermaid technical flow diagram and runtime data flow walkthrough covering auth, state store, security PIN gate, and offline persistence.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__19-00-40.log (1,502 bytes, updated 2026-12-26 19:18:46) covers this session.
It follows the GitHub push and the follow-up requests in VS Code to document README metadata and expand commit granularity to 25 commits.
No sensitive credentials or raw keystrokes are reproduced in this changelog.

---

## [90be383] - 2026-12-26 19:05:37 IST

- **Progression**: `0bc95d4` --> `90be383`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `90be383`
- **Timestamp (IST)**: `2026-12-26 19:05:37 IST`
- **Commit Message**: `feat(vaulta): implement 25-module offline-first Flutter app`

### Progression Summary
Added IMPLEMENTATION_PLAN.md and scaffolded the Vaulta Flutter app (Android + Web) inside Source-Code/ with Material 3 light and dark themes.
Implemented all 25 integrated modules including auth, dashboard, services, scheme details, eligibility checker, vault, upload/preview, search, checklist, learning records, FAQ/support, WhatsApp mentor hub, PIN security, and admin dashboard.
Verified with flutter analyze (0 errors, 0 warnings), flutter test (3/3 passing), and built the release APK to apk/vaulta-1.0.0.apk (51.01 MB, excluded from Git).
Kept Source-Code/android/local.properties and local keylogger logs/binaries ignored and uncommitted.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-26__19-00-40.log (592 bytes) captures the session creating the sample_1 repository in Google Chrome.
It also records switching back to PROMPT.md in Visual Studio Code, pasting the GitHub repository URL, and requesting to push the project into GitHub.
The logged activity matches this commit and push directly, with earlier logs from 2026-12-26 covering the feature list and APK request.
No sensitive credentials or raw keystroke dumps are reproduced in this changelog.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---

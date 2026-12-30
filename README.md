# ExamAlert

**Opportunities that match your future.**

ExamAlert is a native iOS application built with **Swift 6**, **SwiftUI**, **SwiftData**, **URLSession**, **UserNotifications**, **BackgroundTasks**, **PDFKit**, and **Swift Charts** (minimum deployment target: **iOS 17.0**).

It helps students, graduates, and job seekers in India create a personal profile once, evaluate eligibility against published recruitment criteria with transparent plain-English explanations, track applications manually, view examination calendars, and schedule local deadline reminders.

> **Disclaimer:** ExamAlert is an independent information and tracking tool. It is **not** affiliated with any government organisation or private employer. It never collects Aadhaar, PAN, passwords, or OTPs, and never submits applications automatically. Always verify eligibility, fees, and cut-off dates in the official recruitment notification PDF.

---

## Project Structure

```
ExamAlert.xcodeproj/          # Xcode project with shared ExamAlert scheme
ExamAlert/
  App/                        # Entry point, coordinator, 5-tab navigation
  Core/
    Models/                   # SwiftData models & Sendable value snapshots
    Persistence/              # ModelContainer, verified portal registry, region data
    Networking/               # URLSession client, RSS/Atom & JSON feed parsers, sync service
    Notifications/            # UserNotifications planner/manager & BackgroundTasks refresh
    Utilities/                # AgeCalculator, DateFormatting, EligibilityEngine, importer
    DesignSystem/             # Adaptive palette, cards, chips, FlowLayout, PDFKit viewer
  DataProviders/
    OpportunityDataProvider.swift
    GovernmentProviders/      # Official RSS/JSON providers & honest portal-only providers
    CorporateProviders/       # Corporate portal-only providers
  Features/
    Onboarding/               # Welcome splash + 6-step personal profile setup
    Profile/                  # Editable profile + additional qualifications
    Dashboard/                # Greeting, live stats, quick actions, journey ring/chart
    Explore/                  # Search, category/eligibility filters, official portals, add/PDF import
    OpportunityDetails/       # Details, PDF viewer, save/track/remind actions
    Eligibility/              # Transparent 5-status criteria breakdown sheet
    Applications/             # Application tracker, status confirmation, Swift Charts bar chart
    Calendar/                 # Interactive monthly grid + upcoming agenda + custom events
    Settings/                 # Notification toggles, source management, privacy, delete all data
  Resources/                  # Assets.xcassets, Localizable.xcstrings, Info.plist
ExamAlertTests/               # XCTest unit test suite (5 test classes)
project.yml                   # Optional XcodeGen specification
```

---

## How to Open, Build, and Run in Xcode (macOS)

### Prerequisites
- macOS with **Xcode 15.4 or Xcode 16+** (Swift 6 recommended; Xcode 16 is recommended for full Swift 6 language mode).
- An iOS 17.0+ Simulator runtime (e.g., iPhone 15 / iPhone 16).

### Steps
1. Open **`ExamAlert.xcodeproj`** directly in Xcode.
2. Select the **`ExamAlert`** scheme in the top toolbar.
3. Choose an **iOS 17+** simulator (e.g., iPhone 16).
4. Press **`Cmd + R`** to build and launch.
5. Press **`Cmd + U`** to execute the `ExamAlertTests` unit test suite.

*(Optional)* If you use [XcodeGen](https://github.com/yonaskolb/XcodeGen), you can also run `xcodegen generate` from the repository root using `project.yml`.

### Signing Note
No paid Apple Developer team is hardcoded (`DEVELOPMENT_TEAM` is empty). To run on a physical iPhone, select the `ExamAlert` target → **Signing & Capabilities** → pick your personal or organisation Team.

---

## Honest Data & Platform Limitations

1. **Zero Cloud Backend & Zero Invented Vacancies:** ExamAlert uses no Firebase, Supabase, AWS, paid APIs, external accounts, or custom server. On first launch it seeds only:
   - The **14 preconfigured official portal entries** (UPSC, SSC, TNPSC, Puducherry, RRB, IBPS, AFCAT, Employment News, National Career Service, TCS NQT, Infosys, Wipro, Cognizant, Accenture) with real official URLs.
   - Default **local notification preference rows**.
2. **External Source Feed Support:** Major Indian recruitment authorities (UPSC, SSC, TNPSC, Puducherry, RRB, IBPS, AFCAT, Employment News, NCS) and corporate career sites (TCS, Infosys, Wipro, Cognizant, Accenture) do **not** currently expose documented public RSS/JSON feeds for automated access. ExamAlert therefore marks them as **Official Portal (Manual Check)** and opens them right inside the built-in **in-app Safari browser (`SFSafariViewController`)** without scraping or bypassing CAPTCHAs/logins. You can also:
   - Connect any permitted official **RSS/Atom**, **JSON**, or **static public web page** URL under **Explore → Official Portals → +**.
   - Use **Quick Paste & Auto-Fill** inside **Add Notification** to paste any announcement text and auto-extract title, organisation, qualification, age range, closing date, and official link offline (plus attach its PDF).
3. **Background Refresh on iOS:** iOS does not allow continuous background execution. ExamAlert uses `BGAppRefreshTask` (`com.examalert.app.refresh`) for best-effort background refresh, foreground refresh on launch / pull-to-refresh, and reliable local `UserNotifications` reminders for saved dates. Instant push notifications for newly published vacancies would require an optional future backend monitoring service with Apple Push Notification service (APNs).
4. **Eligibility Evaluation:** Uses a deterministic 5-status system (`Strong profile match`, `Potential match`, `Match with conditions`, `Insufficient information`, `Does not meet specified criteria`) — never a fake percentage — and respects cut-off dates, final-year graduation status, awaiting-results status, domicile, and relaxation caveats.

---

## Unit Tests Included (`ExamAlertTests/`)

- `ProfileAndAgeTests`: Exact birthday age calculation, future DOB guard, boundary checks, SwiftData persistence and graduation status updates.
- `EligibilityEngineTests`: Completed graduate strong match, final-year caution, explicit final-year disqualification, missing-criteria honesty, mandatory domicile mismatch, age relaxation conditional handling.
- `OpportunityAndRSSProviderTests`: Valid RSS XML parsing, invalid XML error handling, JSON feed DTO decoding, deduplication on repeated merges.
- `ApplicationAndCalendarTests`: Application tracker persistence and custom calendar event persistence.
- `NotificationSchedulingTests`: Deterministic duplicate-prevention identifiers, future-only scheduling, disabled reminder filtering.
- `QuickNoticeAndWebParserTests`: Static public HTML link extraction, CAPTCHA backoff guard, and Quick Paste notice auto-fill extraction.

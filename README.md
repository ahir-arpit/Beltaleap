<div align="center">

# BeautyLeap (`salon_app`)

**End-to-End Multi-Role Salon SaaS, AI Business Mentor & Operations Platform built with Flutter**

[![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.11.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![State Management](https://img.shields.io/badge/State-Provider%20%26%20GetX-752FED)](#-tech-stack)
[![Payments](https://img.shields.io/badge/Payments-Razorpay-0C2451?logo=razorpay&logoColor=white)](#-engineering-highlights)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-success)](#-getting-started)

</div>

---

## Overview

**BeautyLeap** (`BeltaLeapApp`) is a full-scale, production-oriented Flutter application designed to digitize salon operations and power the entire SaaS business ecosystem behind it. Beyond daily salon management (bookings, invoicing, staff commissions, portfolio reels, and e-commerce), the app ships **5 dedicated role-based portals**—serving **Salon Owners/Managers/Staff**, **Platform Admins**, **Company Agents**, **Salespeople**, and the **Support Team**—from a single unified codebase.

---

## Project Scale at a Glance

| Metric | Count | Details |
| :--- | :---: | :--- |
| **Total Dart Files** | **216** | Clean MVC-inspired layered architecture in `lib/` |
| **UI Screens (`view/`)** | **80** | Dedicated flows across 5 distinct role portals |
| **State Controllers (`controller/`)** | **40** | Reactive `ChangeNotifier` state management via `MultiProvider` |
| **Data Models (`model/`)** | **49** | Typed JSON models for bookings, invoices, AI stats, audits, etc. |
| **API & Core Services (`services/`)** | **32** | Retry-enabled HTTP client, secure token storage, PDF generator |
| **Reusable Widgets & Utils** | **14** | Liquid bottom nav bars, voice command sheet, permission guards |
| **Access Control Rules** | **22 + 6** | 22 granular `AppPermissions` + 6 remote `AdminControls` feature flags |

---

## Multi-Role Architecture

On launch, `AuthController.checkSession()` restores the user's encrypted session and automatically routes them to their role-specific workspace (`lib/main.dart`):

```mermaid
flowchart LR
    A["App Launch & TokenStorage"] --> B{"Authenticated?"}
    B -- No --> C["Login / Signup"]
    B -- Yes --> D{"User Role"}
    D -- "admin" --> E["Admin Portal\n(Stats, Salons, Subscriptions, AI Tokens)"]
    D -- "company_agent" --> F["Company Agent Portal\n(Onboarding, Sales, Commissions)"]
    D -- "salesperson" --> G["Salesperson Portal\n(Referrals, Owner Registration, Payouts)"]
    D -- "support_team" --> H["Support Team Portal\n(Ticket Queue, Locking, Resolution)"]
    D -- "owner / manager / staff" --> I["Salon Portal\n(Bookings, Billing, AI Mentor, Shop)"]
```

### 1. Salon Owner, Manager & Staff Portal (`HomeView`)
- **Business Dashboard & Revenue Charts**: Live KPI cards, today/filtered revenue breakdowns, monthly revenue trends, and interactive visualizations via `fl_chart`.
- **Smart Bookings & Home Services**: Full appointment calendar, booking request accept/reject workflows, home-service request tracking, and regional holiday integration.
- **Client CRM & Partial-Payment Invoicing**: Client history, bill creation, partial payment recording, and **A4 PDF invoice generation & sharing** (`PdfExportService`).
- **Services, Staff & Commissions**: Manage service catalogs, business hours, employee profiles, and commission tracking.
- **Portfolio Reels & Reviews**: Upload salon photos and short video reels (`image_picker` + `video_player`) and respond to customer reviews.
- **AI Business Mentor & Smart Marketing**:
  - Conversational AI Mentor (`AiMentorScreen`) with locally cached chat history.
  - AI-recommended/personalized offers, AI-generated promotional messages, and AI growth tips.
- **Voice-First Navigation**: Built-in microphone voice command sheet (`speech_to_text`) for hands-free navigation across Calendar, Clients, Revenue, Shop, and Settings.
- **In-App Shop & Orders**: Browse and purchase salon supplies, manage seller listings, cart state, and order fulfillment statuses.
- **Subscriptions & Support**: Integrated **Razorpay** checkout, coupon validation, free-trial/extra-day redemption, and in-app support ticket tracking.

### 2. Platform Admin Portal (`AdminDashboardScreen`)
- **Platform Telemetry**: Real-time overview of total users, salons, and current-month AI activity.
- **Granular User & Salon Governance**: Toggle user/salon statuses, reset passwords, inspect salon profiles, and dynamically enable/disable **6 per-user feature flags** (`aiMentor`, `calendarAI`, `staffManagement`, `promotion`, `canCreateInvoice`, `canViewInvoice`).
- **Subscription, Payment & Coupon Engine**: Create/seed subscription plans, add/pause/resume/extend user subscriptions, validate coupons & usage logs, and review **paginated** subscription payments (20/page), payment collections (10/page), and audit logs.
- **Field Team & Area Management**: Register agents/staff, assign territories with historical area logs, and drill down into team/member performance.
- **AI Cost & Token Analytics**: Track AI token consumption by endpoint and per salon owner.
- **Broadcasts & Support Oversight**: Manage platform announcements, admin notifications, and escalated support tickets.

### 3. Company Agent & Salesperson Portals
- Dedicated mobile workflows (`CompanyAgentDashboardScreen`, `SalespersonDashboardScreen`) for onboarding new salon owners, tracking referrals, monitoring sales history, and viewing earned commissions.

### 4. Support Team Portal (`SupportTeamDashboardScreen`)
- Live ticket queue with status filters, ticket locking (`support-team/tickets/{id}/lock`) to prevent duplicate handling, clipboard ticket ID copy, standardized categories, auto status progression, and resolution tracking.

---

## Engineering Highlights

- **Two-Layer RBAC + Feature Flags (`PermissionGuard`)**: Combines 22 role-based permissions (`AppPermissions`) with 6 server-driven `AdminControls` switches so managers/staff only access what both their owner and platform admin allow.
- **Encrypted Session Persistence (`TokenStorage`)**: Uses `flutter_secure_storage` (Android Keystore / iOS Keychain) with automatic fallback migration for legacy `SharedPreferences` tokens.
- **Resilient Networking (`ApiClient`)**: Centralized HTTP wrapper enforcing a 15-second request timeout and automatic retry logic on transient network/socket failures.
- **Bilingual Support with Optimistic UI (`LanguageController`)**: Instant English / Marathi switching synced with the backend profile, complete with automatic state rollback if the API call fails.
- **List & Scroll Optimization**: Paginated admin payment/support lists and cached local-vs-network media path resolution (`ApiConstants.imageUrl`) to avoid blocking main-thread disk I/O during scrolling.
- **Custom Glassmorphic Navigation**: Role-tailored bottom navigation bars built with `liquid_bottom_nav_bar` across all 5 portals.

---

## Tech Stack

| Category | Packages & Tools |
| :--- | :--- |
| **Core** | Flutter (Material 3), Dart `^3.11.0` |
| **State Management** | `provider` (`^6.1.5+1`), `get` (`^4.7.3`) |
| **Networking & Auth** | `http` (`^1.6.0`), `http_parser`, `flutter_secure_storage`, `shared_preferences` |
| **Payments** | `razorpay_flutter` (`^1.4.0`) |
| **Data Visualization** | `fl_chart` (`^1.2.0`) |
| **AI & Voice** | `speech_to_text` (`^7.0.0`), REST-backed AI chat, offers & growth tips |
| **Documents & Media** | `pdf`, `printing`, `share_plus`, `image_picker`, `video_player`, `image_gallery_saver_plus`, `qr_flutter` |
| **UI & Utilities** | `liquid_bottom_nav_bar`, `google_fonts`, `permission_handler`, `url_launcher`, `intl` |

---

## Folder Structure

```text
lib/
├── main.dart            # App bootstrap, MultiProvider registration (34 providers), role routing
├── controller/          # 40 ChangeNotifier controllers (auth, bookings, invoices, admin, AI, shop, etc.)
├── model/               # 49 strongly-typed data models & JSON mappers
├── services/            # 32 services (ApiClient, REST services, TokenStorage, PdfExportService)
├── utils/               # 4 core utilities (ApiConstants, AppColors, PermissionGuard, LanguageDialog)
├── view/                # 80 screens spanning all 5 role portals
└── widgets/             # 10 shared components (liquid nav bars, voice sheet, modals, permission views)
```

---

## Getting Started

### Prerequisites
- Flutter SDK (compatible with Dart `^3.11.0`)
- Android Studio / Xcode / VS Code with Flutter & Dart extensions

### Setup & Run

```bash
# 1. Clone the repository
git clone https://github.com/ahir-arpit/Beltaleap.git
cd Beltaleap

# 2. Install Flutter dependencies
flutter pub get

# 3. Run on a connected device or emulator
flutter run
```

> **API Configuration:** Backend endpoints are centralized in [`lib/utils/api_constants.dart`](lib/utils/api_constants.dart). Update `ApiConstants.baseUrl` if connecting to a local or staging server.

---

## Author

**Arpit Yadav**
- GitHub: [@ahir-arpit](https://github.com/ahir-arpit)
- Repository: [Beltaleap](https://github.com/ahir-arpit/Beltaleap)

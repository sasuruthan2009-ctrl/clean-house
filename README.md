# Clean House

Privacy-first residential cleaning services booking platform.

## Project Overview

Clean House enables customers to browse residential cleaning services, check serviceability, book cleaning visits without persistent customer profiles or stored payment methods, and track dispatch status in real time. An accompanying web console provides operations teams with booking, service, package, team, payment, and reporting workflows.

## Architecture

- **Monorepo Layout:** Two Flutter applications (`customer_app` for Android/iOS, `admin_web` for Web) sharing domain models, environment config, logging, error types (`clean_house_core`), and Stitch-derived design tokens/components (`clean_house_design_system`).
- **Customer App (`apps/customer_app`):** Feature-first architecture with `presentation/`, `domain/`, and `data/` layers per feature, coordinated via `GoRouter` and `Riverpod`.
- **Admin Web (`apps/admin_web`):** Responsive operational `ShellRoute` with a persistent desktop sidebar (`>= 840px`), compact drawer navigation on smaller viewports, and modular admin pages.
- **Privacy-First Design:** Guest-booking model with ephemeral per-booking address/contact details and one-time payment transaction records—no persistent customer profiles, saved addresses, or stored card credentials.

## Technology Stack

- **Customer Application:** Flutter (Android / iOS)
- **Admin Dashboard:** Flutter Web
- **Backend:** Supabase (migrations & edge functions)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Navigation:** `go_router`
- **Models & Serialization:** `freezed` + `json_serializable`
- **Design System:** Material 3 themed with Stitch tokens (`Spline Sans`, `Plus Jakarta Sans`, `JetBrains Mono`)

## Repository Structure

```text
Clean-house/
├── apps/
│   ├── customer_app/            # Flutter Android/iOS customer app
│   └── admin_web/               # Flutter Web admin operations console
├── packages/
│   ├── clean_house_core/        # Shared Freezed models, config, errors, logging
│   └── clean_house_design_system/ # Stitch-derived colors, typography, spacing, theme, widgets
├── supabase/
│   ├── migrations/              # SQL schema migrations
│   └── functions/               # Supabase Edge Functions
├── docs/
│   └── ASSET_INVENTORY.md       # Stitch image-to-screen mapping
├── stitch-images/               # Extracted Stitch visual assets (unmodified)
├── .env.example                 # Environment variable template
└── README.md
```

## Prerequisites

- **Flutter SDK:** `>= 3.47.x` (Dart `>= 3.13.x`)
- **Git:** `>= 2.x`
- **Supabase CLI:** `>= 3.x` (for local Supabase migrations/functions)
- Android Studio / Xcode (for mobile builds) and Chrome (for Flutter Web)

## Flutter Setup Instructions

Fetch dependencies for all packages and apps from the repository root:

```bash
cd packages/clean_house_core && flutter pub get
cd ../clean_house_design_system && flutter pub get
cd ../../apps/customer_app && flutter pub get
cd ../admin_web && flutter pub get
```

If you modify Freezed or JSON models in `packages/clean_house_core`:

```bash
cd packages/clean_house_core
dart run build_runner build --delete-conflicting-outputs
```

## Environment Variable Configuration

Clean House reads configuration at compile time via `--dart-define` (never hardcode keys in source files or commit `.env`):

| Variable | Description | Required |
|---|---|---|
| `SUPABASE_URL` | Supabase project URL | When connecting to Supabase |
| `SUPABASE_ANON_KEY` | Supabase public anon key | When connecting to Supabase |
| `APP_ENV` | `development`, `staging`, or `production` | Optional (defaults to `development`) |

See [.env.example](.env.example). **Never** expose a Supabase `service_role` key in either Flutter application.

## Running the Applications

### Customer App (`apps/customer_app`)

```bash
cd apps/customer_app
flutter run \
  --dart-define=SUPABASE_URL=https://your-project-ref.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

*(Running `flutter run` without `--dart-define` boots cleanly in unconfigured/offline mode.)*

### Admin Web (`apps/admin_web`)

```bash
cd apps/admin_web
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://your-project-ref.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

## Supabase Setup Instructions

1. Link or start local Supabase from the repository root:
   ```bash
   supabase start
   ```
2. Apply migrations and confirmed catalog seed:
   ```bash
   supabase db reset
   ```
3. Admin authentication will use Supabase Auth with role-based authorization; never simulate production auth with hardcoded credentials.

## Profile, Theme & AI Chatbot Architecture

### Customer Profile Privacy Model
- Clean House defaults to **Guest Access** with no mandatory registration, no saved home addresses, and no stored payment credentials.
- Booking history in `/profile` is only queried when a customer has an authenticated Supabase session, scoped strictly to `auth.uid() = user_id` via Row-Level Security (`supabase/migrations/202612090001_initial_schema.sql`).

### Theme Architecture
- Shared `ThemePreferenceRepository` (`packages/clean_house_core`) persists `ThemeMode.light`, `ThemeMode.dark`, or `ThemeMode.system` via `SharedPreferences`.
- `themeModeProvider` (`apps/customer_app`) and `adminThemeModeProvider` (`apps/admin_web`) update `MaterialApp.router` live using Stitch-derived `ChTheme.light()` and `ChTheme.dark()`.

### AI Support Chatbot & Edge Function Deployment
- **Flow:** `ChatbotPage` -> `ChatRepository` -> `Supabase.instance.client.functions.invoke('clean-house-chat')` -> `supabase/functions/clean-house-chat/index.ts` -> Postgres RAG (`search_knowledge_base` over `services`, `packages`, `faqs`, `policies`) -> Groq Chat Completions API.
- **Knowledge Grounding:** Restricted to confirmed residential cleaning categories (`Regular Home`, `Deep`, `Kitchen`, `Bathroom`, `Sofa & Upholstery`, `Carpet & Rug`, `Window`, and `Service Packages`). Unconfirmed categories (such as Pest Control or AC Cleaning) and unauthorized booking lookups are explicitly refused.
- **AI Provider & Estimated Cost:** Configured for **Groq** (`openai/gpt-oss-20b` via `AI_PROVIDER_API_KEY` server-side secret, overridable with `AI_MODEL`). Groq provides ultra-low-latency inference with a free developer tier and low pay-as-you-go token pricing (~$0.075/1M input tokens, ~$0.30/1M output tokens).
- **Deploy Edge Function & Secrets:**
  ```bash
  supabase secrets set AI_PROVIDER_API_KEY=your-groq-api-key
  supabase functions deploy clean-house-chat
  ```
- **Known Limitations:** Without `SUPABASE_URL` and `SUPABASE_ANON_KEY` passed via `--dart-define` (and `AI_PROVIDER_API_KEY` set on Supabase), the chat UI displays a clear configuration error with retry support rather than faking responses.

## Testing Instructions

```bash
cd packages/clean_house_core && flutter test
cd ../../packages/clean_house_design_system && flutter test
cd ../../apps/customer_app && flutter test
cd ../admin_web && flutter test
```

## Development Conventions

- **Null safety & lints:** All packages and apps must pass `flutter analyze` with zero issues.
- **Design tokens:** Always use `ChTheme`, `ChColors`, `ChTypography`, `ChSpacing`, `ChRadius`, and shared components from `clean_house_design_system`.
- **Stitch assets:** Keep `stitch-images/` unmodified. Reference [docs/ASSET_INVENTORY.md](docs/ASSET_INVENTORY.md) for asset usage.
- **Verification:** Run `flutter analyze` and `flutter test` before committing changes.

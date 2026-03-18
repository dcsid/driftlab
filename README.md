# DriftLab

DriftLab is a production-style experimentation platform for Flutter apps. It combines a FastAPI/PostgreSQL control plane, a reusable Flutter SDK, a demo Flutter app, and a Next.js admin dashboard so teams can ship feature flags, A/B tests, remote config, event attribution, and simulated traffic from one system.

It is intentionally platform-first instead of app-only. The point is not just to show one Flutter UI with toggles; it is to show how multiple Flutter apps could integrate with a shared experimentation backend through a reusable SDK that handles config fetching, deterministic assignment, analytics enrichment, and local caching.

## Why DriftLab Exists

Mobile teams often hardcode experiments or rely on analytics tools that are not deeply integrated into the client runtime. DriftLab models the workflow a startup product team actually wants:

- define experiments remotely
- assign users deterministically
- gate UI and behavior from config
- collect experiment-aware analytics
- compare outcomes by variant
- roll out winners gradually
- turn risky features off instantly
- simulate realistic traffic before real users exist

This makes DriftLab strong as both a technical project and a recruiter demo because it covers backend systems, mobile SDK design, frontend control surfaces, and measurable product thinking.

## High-Level Architecture

DriftLab has four integrated parts:

1. `backend/`
   A FastAPI control plane backed by SQLAlchemy, Alembic, and PostgreSQL. It stores experiments, variants, feature flags, events, and simulation runs, serves remote config, ingests analytics, computes metrics, and powers the dashboard.
2. `flutter_sdk/`
   A reusable Flutter package that client apps embed. It initializes stable anonymous identity, fetches and caches config, computes deterministic assignments, exposes ergonomic flag and experiment APIs, enriches analytics events, and supports local overrides for debugging.
3. `demo_app/`
   A real Flutter app called `FocusLab` that integrates the SDK and demonstrates three experiments: onboarding flow, CTA copy, and premium prompt visibility. It also exposes a hidden debug menu for forcing variants and flags.
4. `dashboard/`
   A Next.js + Tailwind admin UI for viewing experiments, toggling flags, inspecting metrics, and running simulations.

## Why the Flutter SDK Is Central

The SDK is the product boundary between DriftLab and any Flutter client.

- Client apps should not reimplement hashing, rollout logic, or event enrichment themselves.
- The SDK owns stable local `user_id` generation and persistence.
- The SDK caches the last good config locally so apps still behave safely offline.
- The SDK enriches analytics events with assignments and config metadata automatically so backend metrics stay experiment-aware.
- The SDK exposes UI helpers like `DriftLabFeatureGate` and `DriftLabExperimentBuilder` so experiments feel natural in Flutter code.

## Deterministic Assignment and Rollouts

DriftLab uses one clean deterministic assignment implementation across the backend simulation engine and the Flutter SDK.

1. Hash `user_id + experiment_key + rollout`
2. Map the hash into a stable bucket
3. Compare the bucket to the experiment rollout percentage
4. If eligible, hash `user_id + experiment_key + variant`
5. Use the weighted bucket position to pick a variant

This gives stable assignments so the same user lands in the same variant for the same experiment unless the experiment definition changes.

## Why Config Is Cached Locally

Caching matters for mobile reliability.

- cold start with no network still has the last good config
- first launch with no cache falls back to safe defaults
- feature flags and experiments keep behaving consistently between refreshes
- the SDK can expose config immediately and refresh in the background

## How Analytics Attribution Works

When a Flutter app calls `DriftLab.trackEvent("task_created")`, the SDK automatically enriches the event with:

- `user_id`
- UTC timestamp
- current experiment assignments
- config version
- platform and app version metadata

This means the backend can compute metrics per variant without each feature author remembering to hand-wire attribution logic.

## Repository Structure

```text
driftlab/
  README.md
  .env.example
  docker-compose.yml
  Makefile
  backend/
    app/
      main.py
      analytics/
      api/routes/
      core/
      db/
      models/
      repositories/
      schemas/
      services/
      simulation/
    migrations/
    tests/
    requirements.txt
  dashboard/
    src/
      app/
      components/
      lib/
      types/
    package.json
    tsconfig.json
  flutter_sdk/
    lib/
      driftlab_sdk.dart
      src/
        analytics/
        assignment/
        config/
        experiments/
        flags/
        models/
        storage/
        utils/
        widgets/
    pubspec.yaml
  demo_app/
    lib/
      app.dart
      core/
      features/
      screens/
      widgets/
      main.dart
    pubspec.yaml
```

## Core Concepts

### Feature Flags

Feature flags are remote boolean or payload-backed switches. In DriftLab they support kill switches and gated UI. The demo app uses `premium_paywall_enabled` and `new_timer_enabled`.

### Experiments

Each experiment contains:

- unique key
- lifecycle status
- rollout percentage
- primary metric
- variant definitions and weights
- optional targeting metadata

### Events

Events include:

- `event_name`
- `user_id`
- timestamp
- freeform properties
- experiment assignment context
- platform and app version metadata

### Simulation

Simulation runs generate synthetic users, assign them deterministically, emit event sequences, and write summaries back to the database so the dashboard can show live-looking results without waiting for production traffic.

## Demo Experiments in the Flutter App

The demo app includes three concrete experiments driven by remote config:

1. `onboarding_flow`
   Variant A is a short 2-step onboarding, variant B is a guided multi-step flow. Primary metric: `onboarding_completed`.
2. `home_cta_copy`
   Variant A shows `Start Today`, variant B shows `Build My Plan`. Primary metric: `task_created`.
3. `premium_prompt_visibility`
   Variant A hides the upsell card, variant B shows a soft premium prompt. Primary metric: `premium_prompt_clicked`.

## Backend API Surface

Main endpoints:

- `GET /api/v1/config`
- `POST /api/v1/events`
- `GET /api/v1/experiments`
- `POST /api/v1/experiments`
- `GET /api/v1/experiments/{id}`
- `PUT /api/v1/experiments/{id}`
- `PATCH /api/v1/experiments/{id}/status`
- `GET /api/v1/experiments/{id}/metrics`
- `GET /api/v1/flags`
- `POST /api/v1/flags`
- `PUT /api/v1/flags/{id}`
- `GET /api/v1/overview`
- `GET /api/v1/simulations`
- `GET /api/v1/simulations/{id}`
- `POST /api/v1/simulations/run`

## Local Setup

### 1. Environment

```bash
cd driftlab
cp .env.example .env
```

### 2. Start PostgreSQL with Docker

```bash
docker compose up -d postgres
```

### 3. Run Backend

```bash
make backend-install
make backend-migrate
make backend-seed
make backend-dev
```

The API will be available at [http://localhost:8000/health](http://localhost:8000/health).

### 4. Run Dashboard

```bash
make dashboard-install
make dashboard-dev
```

The admin UI will be available at [http://localhost:3000](http://localhost:3000).

### 5. Run the Demo Flutter App

```bash
make demo-app-get
make demo-app-run
```

If you need a different backend host for a simulator or device:

```bash
cd demo_app
flutter run --dart-define=DRIFTLAB_API=http://<your-host>:8000
```

### 6. Install the Flutter SDK Package

Inside another Flutter app:

```yaml
dependencies:
  driftlab_sdk:
    path: ../path/to/driftlab/flutter_sdk
```

Initialize it at startup:

```dart
await DriftLab.instance.initialize(
  baseUrl: 'http://localhost:8000',
  appVersion: '1.0.0',
);
```

Use it in app code:

```dart
final enabled = DriftLab.instance.isFeatureEnabled('premium_paywall_enabled');
final variant = DriftLab.instance.getVariant('home_cta_copy');

await DriftLab.instance.trackEvent(
  'button_clicked',
  properties: {'screen': 'home'},
);
```

Or through widgets:

```dart
DriftLabFeatureGate(
  flagKey: 'premium_paywall_enabled',
  child: PremiumPromptCard(),
)
```

## Database Migrations

Alembic is configured in `backend/migrations/`.

Run the initial migration:

```bash
cd backend
alembic upgrade head
```

## Seeding Sample Data

The backend seeds three experiments and two feature flags on startup. You can also run the explicit seed command:

```bash
make backend-seed
```

## Running a Simulation

You can trigger simulation from the dashboard or via API:

```bash
curl -X POST http://localhost:8000/api/v1/simulations/run \
  -H "Content-Type: application/json" \
  -d '{
    "name": "demo-sim",
    "experiment_id": 1,
    "number_of_users": 500,
    "sessions_per_user": 2,
    "variant_conversion_probabilities": {"A": 0.28, "B": 0.42},
    "event_probabilities": {"button_clicked": 0.4, "session_started": 0.62},
    "seed": 42
  }'
```

## Recruiter Demo Walkthrough

An effective live demo flow:

1. Open the dashboard overview and show active experiments plus total events.
2. Open the experiment detail page and show rollout percentage, variants, and charts.
3. Launch the Flutter demo app and explain that it uses the reusable SDK.
4. Show whichever onboarding or CTA variant the current anonymous user was assigned.
5. Long-press into the hidden debug screen and force the opposite variant.
6. Return to the app and show the UI change instantly.
7. Trigger task creation, complete a focus session, and click the premium prompt.
8. Return to the debug screen and inspect the recent event stream with assignment context.
9. Run a simulation from the dashboard.
10. Refresh the experiment detail view and show updated metrics.

## Resume Positioning

Sample bullets:

- Built DriftLab, a Flutter experimentation platform with a reusable client SDK, remote config, feature flags, deterministic A/B assignment, and local config caching.
- Developed a FastAPI/PostgreSQL control plane for experiment management, event ingestion, rollout control, simulation runs, and variant-level metrics.
- Created a Next.js admin dashboard for managing flags and experiments, launching simulations, and visualizing conversion performance with Recharts.
- Implemented a polished Flutter demo app with experiment-aware onboarding, CTA, premium prompt, and a hidden debug console for variant and flag overrides.

## Testing and Verification

Backend coverage exists for:

- config endpoint
- event ingestion
- metrics calculation
- simulation endpoint

Run tests with:

```bash
cd backend
pytest -q
```

## Future Improvements

- add auth and multi-project tenancy
- add scheduled config publishing and experiment start dates
- add richer targeting rules and audience segments
- add assignment exposure events and guardrail metrics
- add Bayesian or sequential significance analysis
- support batch analytics queue persistence on device
- package the SDK with generated JSON serialization instead of checked-in generated stubs

## Notes

- The backend currently calls `create_all()` on startup for convenience in local demos, while Alembic remains the canonical migration path.
- The Flutter SDK is intentionally mobile-focused and uses local persistence plus deterministic hashing for stable user experience.
- The dashboard is lighter than the backend and SDK by design so the strongest signal remains the platform architecture and client integration model.

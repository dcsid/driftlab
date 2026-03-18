.PHONY: backend-install backend-dev backend-test backend-seed backend-migrate dashboard-install dashboard-dev dashboard-build flutter-sdk-get demo-app-get demo-app-run

backend-install:
	cd backend && python3 -m venv .venv && . .venv/bin/activate && pip install -r requirements.txt

backend-dev:
	cd backend && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

backend-test:
	cd backend && pytest -q

backend-migrate:
	cd backend && alembic upgrade head

backend-seed:
	cd backend && python -m app.db.seed

dashboard-install:
	cd dashboard && npm install

dashboard-dev:
	cd dashboard && npm run dev

dashboard-build:
	cd dashboard && npm run build

flutter-sdk-get:
	cd flutter_sdk && flutter pub get

demo-app-get:
	cd demo_app && flutter pub get

demo-app-run:
	cd demo_app && flutter run --dart-define=DRIFTLAB_API=http://localhost:8000

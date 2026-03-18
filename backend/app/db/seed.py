from app.db.init_db import seed_baseline_data
from app.db.session import SessionLocal


def main() -> None:
    db = SessionLocal()
    try:
        seed_baseline_data(db)
        print("Seeded DriftLab sample data.")
    finally:
        db.close()


if __name__ == "__main__":
    main()

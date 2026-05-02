from sqlalchemy.orm import Session
from app.db.session import SessionLocal
from app.models.user import User

def check_users():
    db: Session = SessionLocal()
    try:
        users = db.query(User).all()
        print(f"\n--- Users in PostgreSQL ({len(users)}) ---")
        for u in users:
            print(f"ID: {u.id}, Email: {u.email}, Name: {u.full_name}, Verified: {u.is_verified}, XP: {u.xp}, Gems: {u.gems}")
    except Exception as e:
        print(f"Error reading users: {e}")
    finally:
        db.close()

if __name__ == "__main__":
    check_users()

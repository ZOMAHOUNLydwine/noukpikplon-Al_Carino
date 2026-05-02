from sqlalchemy.orm import Session
from app.db.session import SessionLocal
from app.models.user import User
from app.core.security import get_password_hash, verify_password

def update_password(email: str, password: str):
    hashed_password = get_password_hash(password)
    db: Session = SessionLocal()
    try:
        user = db.query(User).filter(User.email == email).first()
        if user:
            user.hashed_password = hashed_password
            db.commit()
            print(f"Updated user {email} in PostgreSQL.")
            # Verify
            is_correct = verify_password(password, user.hashed_password)
            print(f"Verification test: {is_correct}")
        else:
            print(f"User {email} not found.")
    except Exception as e:
        print(f"Error: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    update_password("dalinigba@gmail.com", "CVR5002Ma@@@")

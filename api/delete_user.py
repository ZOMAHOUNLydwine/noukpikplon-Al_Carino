from sqlalchemy.orm import Session
from app.db.session import SessionLocal
from app.models.user import User
from app.models.otp import OTP

def delete_user(email: str):
    db: Session = SessionLocal()
    try:
        user = db.query(User).filter(User.email == email).first()
        if user:
            # Delete related OTPs
            db.query(OTP).filter(OTP.user_id == user.id).delete()
            # Delete User
            db.delete(user)
            db.commit()
            print(f"User {email} and their OTPs deleted from PostgreSQL.")
        else:
            print(f"User {email} not found.")
    except Exception as e:
        print(f"Error: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    delete_user("dalinigba@gmail.com")

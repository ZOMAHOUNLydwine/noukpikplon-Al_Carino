from app.db.session import SessionLocal
from app.models.user import User

def make_superuser(email: str):
    db = SessionLocal()
    try:
        user = db.query(User).filter(User.email == email).first()
        if user:
            user.is_superuser = True
            db.commit()
            print(f"User {email} is now a superuser.")
        else:
            print(f"User {email} not found.")
    finally:
        db.close()

if __name__ == "__main__":
    make_superuser("dalinigba@gmail.com")

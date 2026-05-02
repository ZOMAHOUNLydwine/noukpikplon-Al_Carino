from datetime import datetime, timedelta
from typing import Optional
from sqlalchemy.orm import Session
from app.models.otp import OTP

def create_otp(db: Session, *, user_id: int, code: str, type: str) -> OTP:
    expires_at = datetime.now() + timedelta(minutes=10)
    db_obj = OTP(
        user_id=user_id,
        code=code,
        type=type,
        expires_at=expires_at
    )
    db.add(db_obj)
    db.commit()
    db.refresh(db_obj)
    return db_obj

def get_valid_otp(db: Session, *, user_id: int, code: str, type: str) -> Optional[OTP]:
    return db.query(OTP).filter(
        OTP.user_id == user_id,
        OTP.code == code,
        OTP.type == type,
        OTP.expires_at > datetime.now()
    ).first()

def delete_user_otps(db: Session, *, user_id: int, type: str):
    db.query(OTP).filter(OTP.user_id == user_id, OTP.type == type).delete()
    db.commit()

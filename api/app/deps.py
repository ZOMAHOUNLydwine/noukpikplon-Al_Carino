from typing import Generator, Optional
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from jose import jwt
from pydantic import ValidationError
from sqlalchemy.orm import Session

from app import crud, models, schemas
from app.core import security
from app.core.config import settings
from app.db.session import SessionLocal

reusable_oauth2 = OAuth2PasswordBearer(
    tokenUrl=f"{settings.PROJECT_NAME}/api/v1/login/access-token"
)

def get_db() -> Generator:
    try:
        db = SessionLocal()
        yield db
    finally:
        db.close()

def get_current_user(
    db: Session = Depends(get_db), token: str = Depends(reusable_oauth2)
) -> models.user.User:
    try:
        payload = jwt.decode(
            token, settings.SECRET_KEY, algorithms=[security.ALGORITHM]
        )
        token_data = schemas.token.TokenPayload(**payload)
    except (jwt.JWTError, ValidationError):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Could not validate credentials",
        )
    user = db.query(models.user.User).filter(models.user.User.id == token_data.sub).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
        
    # Heart regeneration logic
    if user.hearts < 5:
        from datetime import datetime, timezone, timedelta
        now = datetime.now(timezone.utc)
        last_update = user.last_heart_update_at
        if last_update:
            if last_update.tzinfo is None:
                last_update = last_update.replace(tzinfo=timezone.utc)
            
            elapsed = now - last_update
            # 1 heart every 2 hours (7200 seconds)
            hearts_to_add = int(elapsed.total_seconds() // 7200)
            
            if hearts_to_add > 0:
                user.hearts = min(5, user.hearts + hearts_to_add)
                if user.hearts == 5:
                    user.last_heart_update_at = now
                else:
                    user.last_heart_update_at = last_update + timedelta(seconds=hearts_to_add * 7200)
                db.add(user)
                db.commit()
                db.refresh(user)
                
    return user

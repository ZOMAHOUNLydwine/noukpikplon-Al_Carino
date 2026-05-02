from datetime import timedelta
from typing import Any
from fastapi import APIRouter, Depends, HTTPException, Body
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from app import crud, schemas, deps
from app.core import security
from app.core.config import settings
from app.core.otp import generate_otp
from app.core.email import send_otp_email, send_reset_password_email

router = APIRouter()

@router.post("/login/access-token", response_model=schemas.Token)
def login_access_token(
    db: Session = Depends(deps.get_db), form_data: OAuth2PasswordRequestForm = Depends()
) -> Any:
    """
    OAuth2 compatible token login, get an access token for future requests
    """
    user = crud.crud_user.authenticate(
        db, email=form_data.username, password=form_data.password
    )
    if not user:
        raise HTTPException(status_code=400, detail="Email ou mot de passe incorrect")
    elif not user.is_active:
        raise HTTPException(status_code=400, detail="Utilisateur inactif")
    elif not user.is_verified:
        raise HTTPException(
            status_code=400, 
            detail="Compte non vérifié. Veuillez vérifier votre email."
        )
        
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    return {
        "access_token": security.create_access_token(
            user.id, expires_delta=access_token_expires
        ),
        "token_type": "bearer",
    }

@router.post("/register", response_model=schemas.User)
def register(
    *,
    db: Session = Depends(deps.get_db),
    user_in: schemas.UserCreate,
) -> Any:
    """
    Créer un nouvel utilisateur et envoyer un code OTP.
    """
    user = crud.crud_user.get_by_email(db, email=user_in.email)
    if user:
        if user.is_verified:
            raise HTTPException(status_code=400, detail="Cet utilisateur existe déjà.")
        else:
            # Re-envoyer le code si l'utilisateur existe mais n'est pas vérifié
            crud.crud_otp.delete_user_otps(db, user_id=user.id, type="registration")
            otp_code = generate_otp()
            crud.crud_otp.create_otp(db, user_id=user.id, code=otp_code, type="registration")
            send_otp_email(user.email, otp_code)
            return user

    user = crud.crud_user.create(db, obj_in=user_in)
    otp_code = generate_otp()
    from app.crud import crud_otp
    crud_otp.create_otp(db, user_id=user.id, code=otp_code, type="registration")
    send_otp_email(user.email, otp_code)
    return user

@router.post("/verify-otp")
def verify_otp(
    *,
    db: Session = Depends(deps.get_db),
    otp_in: schemas.OTPVerify,
) -> Any:
    """
    Vérifier le code OTP et activer le compte.
    """
    user = crud.crud_user.get_by_email(db, email=otp_in.email)
    if not user:
        raise HTTPException(status_code=404, detail="Utilisateur non trouvé.")
    
    from app.crud import crud_otp
    otp = crud_otp.get_valid_otp(db, user_id=user.id, code=otp_in.code, type="registration")
    if not otp:
        raise HTTPException(status_code=400, detail="Code invalide ou expiré.")
    
    crud.crud_user.update_is_verified(db, db_obj=user, is_verified=True)
    crud_otp.delete_user_otps(db, user_id=user.id, type="registration")
    
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    return {
        "message": "Compte vérifié avec succès.",
        "access_token": security.create_access_token(
            user.id, expires_delta=access_token_expires
        ),
        "token_type": "bearer",
    }

@router.post("/forgot-password")
def forgot_password(
    *,
    db: Session = Depends(deps.get_db),
    email_in: schemas.PasswordResetRequest,
) -> Any:
    """
    Envoyer un code OTP pour réinitialiser le mot de passe.
    """
    user = crud.crud_user.get_by_email(db, email=email_in.email)
    if not user:
        # On ne révèle pas si l'email existe pour des raisons de sécurité
        return {"message": "Si l'adresse email existe, un code a été envoyé."}
    
    from app.crud import crud_otp
    crud_otp.delete_user_otps(db, user_id=user.id, type="password_reset")
    otp_code = generate_otp()
    crud_otp.create_otp(db, user_id=user.id, code=otp_code, type="password_reset")
    send_reset_password_email(user.email, otp_code)
    
    return {"message": "Si l'adresse email existe, un code a été envoyé."}

@router.post("/reset-password")
def reset_password(
    *,
    db: Session = Depends(deps.get_db),
    reset_in: schemas.PasswordResetConfirm,
) -> Any:
    """
    Réinitialiser le mot de passe avec le code OTP.
    """
    user = crud.crud_user.get_by_email(db, email=reset_in.email)
    if not user:
        raise HTTPException(status_code=404, detail="Utilisateur non trouvé.")
    
    from app.crud import crud_otp
    otp = crud_otp.get_valid_otp(db, user_id=user.id, code=reset_in.code, type="password_reset")
    if not otp:
        raise HTTPException(status_code=400, detail="Code invalide ou expiré.")
    
    crud.crud_user.update_password(db, db_obj=user, new_password=reset_in.new_password)
    crud_otp.delete_user_otps(db, user_id=user.id, type="password_reset")
    
    return {"message": "Mot de passe réinitialisé avec succès."}

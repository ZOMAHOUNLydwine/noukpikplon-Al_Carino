from typing import Any, Optional, List
from fastapi import APIRouter, Depends, HTTPException, Body
from sqlalchemy.orm import Session
from app import crud, schemas, models, deps
from app.core.cloudinary import get_cloudinary_signature

router = APIRouter()

@router.get("/", response_model=List[schemas.User])
def read_users(
    db: Session = Depends(deps.get_db),
    skip: int = 0,
    limit: int = 100,
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer la liste des utilisateurs (Admin seulement).
    """
    if not current_user.is_superuser:
        raise HTTPException(
            status_code=400, detail="L'utilisateur n'a pas assez de privilèges"
        )
    users = crud.crud_user.get_multi(db, skip=skip, limit=limit)
    return users

@router.post("/", response_model=schemas.User)
def create_user(
    *,
    db: Session = Depends(deps.get_db),
    user_in: schemas.UserCreate,
) -> Any:
    """
    Créer un nouvel utilisateur.
    """
    user = crud.crud_user.get_by_email(db, email=user_in.email)
    if user:
        raise HTTPException(
            status_code=400,
            detail="Cet utilisateur existe déjà.",
        )
    return crud.crud_user.create(db, obj_in=user_in)

@router.get("/me", response_model=schemas.User)
def read_user_me(
    db: Session = Depends(deps.get_db),
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer l'utilisateur actuel.
    """
    return current_user

@router.post("/profile-image-signature")
def get_profile_image_signature(
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Générer une signature pour l'upload d'image de profil sur Cloudinary.
    """
    # On peut ajouter des paramètres comme folder ou public_id
    params = {
        "folder": "lingua/profiles",
        "public_id": f"user_{current_user.id}"
    }
    res = get_cloudinary_signature(params)
    res["public_id"] = params["public_id"]
    return res

@router.put("/me", response_model=schemas.User)
def update_user_me(
    *,
    db: Session = Depends(deps.get_db),
    user_in: schemas.UserUpdate,
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Mettre à jour ses propres informations.
    """
    user = crud.crud_user.update(db, db_obj=current_user, obj_in=user_in)
    return user

@router.patch("/me/profile-image", response_model=schemas.User)
def update_profile_image(
    *,
    db: Session = Depends(deps.get_db),
    current_user: models.user.User = Depends(deps.get_current_user),
    image_url: str = Body(..., embed=True),
) -> Any:
    """
    Mettre à jour l'URL de l'image de profil.
    """
    current_user.profile_image_url = image_url
    db.add(current_user)
    db.commit()
    db.refresh(current_user)
    return current_user

@router.post("/me/update-stats", response_model=schemas.User)
def update_user_stats(
    *,
    db: Session = Depends(deps.get_db),
    current_user: models.user.User = Depends(deps.get_current_user),
    hearts_delta: int = Body(0, embed=True),
    gems_delta: int = Body(0, embed=True),
    xp_delta: int = Body(0, embed=True),
) -> Any:
    """
    Mettre à jour les statistiques de l'utilisateur (vies, gemmes, xp).
    """
    old_hearts = current_user.hearts
    current_user.hearts = max(0, min(5, current_user.hearts + hearts_delta))
    current_user.gems = max(0, current_user.gems + gems_delta)
    current_user.xp += xp_delta
    
    if old_hearts == 5 and current_user.hearts < 5:
        from datetime import datetime, timezone
        current_user.last_heart_update_at = datetime.now(timezone.utc)
    elif current_user.hearts == 5:
        from datetime import datetime, timezone
        current_user.last_heart_update_at = datetime.now(timezone.utc) # Reset timer
    
    db.add(current_user)
    db.commit()
    db.refresh(current_user)
    return current_user

@router.post("/me/check-streak", response_model=schemas.User)
def check_streak(
    *,
    db: Session = Depends(deps.get_db),
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Vérifier et mettre à jour la série (streak) de l'utilisateur.
    """
    from datetime import datetime, date, timedelta
    
    today = date.today()
    last_update = current_user.updated_at.date() if current_user.updated_at else None
    
    if last_update == today:
        return current_user
        
    if last_update == today - timedelta(days=1):
        current_user.streak += 1
    elif last_update < today - timedelta(days=1):
        current_user.streak = 1 # Reset if missed a day, or keep at 1 if first activity today
    
    db.add(current_user)
    db.commit()
    db.refresh(current_user)
    return current_user

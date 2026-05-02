from typing import Any, List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from sqlalchemy import desc, or_
from app import schemas, models, deps

router = APIRouter()

@router.get("/leagues", response_model=List[schemas.user.League])
def read_leagues(
    db: Session = Depends(deps.get_db),
) -> Any:
    """
    Récupérer toutes les ligues.
    """
    return db.query(models.user.League).order_by(models.user.League.order).all()

@router.post("/leagues", response_model=schemas.user.League)
def create_league(
    *,
    db: Session = Depends(deps.get_db),
    league_in: schemas.user.LeagueBase,
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Créer une nouvelle ligue (Admin seulement).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    league = models.user.League(**league_in.dict())
    db.add(league)
    db.commit()
    db.refresh(league)
    return league

@router.put("/leagues/{league_id}", response_model=schemas.user.League)
def update_league(
    *,
    db: Session = Depends(deps.get_db),
    league_id: int,
    league_in: schemas.user.LeagueUpdate,
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Mettre à jour une ligue (Admin seulement).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    league = db.query(models.user.League).filter(models.user.League.id == league_id).first()
    if not league:
        raise HTTPException(status_code=404, detail="League not found")
    
    update_data = league_in.dict(exclude_unset=True)
    for field, value in update_data.items():
        setattr(league, field, value)
    
    db.add(league)
    db.commit()
    db.refresh(league)
    return league

@router.delete("/leagues/{league_id}")
def delete_league(
    league_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    league = db.query(models.user.League).filter(models.user.League.id == league_id).first()
    if not league:
        raise HTTPException(status_code=404, detail="League not found")
    db.delete(league)
    db.commit()
    return {"status": "success"}

@router.get("/leaderboard/global", response_model=List[schemas.user.LeaderboardEntry])
def get_global_leaderboard(
    db: Session = Depends(deps.get_db),
    limit: int = 50,
) -> Any:
    """
    Récupérer le classement mondial.
    """
    users = db.query(models.user.User).order_by(desc(models.user.User.xp)).limit(limit).all()
    
    result = []
    for i, user in enumerate(users):
        result.append(schemas.user.LeaderboardEntry(
            user_id=user.id,
            full_name=user.full_name or "Anonyme",
            profile_image_url=user.profile_image_url,
            xp=user.xp,
            rank=i + 1
        ))
    return result

@router.get("/leaderboard/friends", response_model=List[schemas.user.LeaderboardEntry])
def get_friends_leaderboard(
    db: Session = Depends(deps.get_db),
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer le classement parmi les amis.
    """
    # Find friends
    friend_ids = db.query(models.user.Friendship.friend_id)\
        .filter(models.user.Friendship.user_id == current_user.id).all()
    friend_ids = [f[0] for f in friend_ids]
    friend_ids.append(current_user.id) # Include self
    
    users = db.query(models.user.User)\
        .filter(models.user.User.id.in_(friend_ids))\
        .order_by(desc(models.user.User.xp)).all()
    
    result = []
    for i, user in enumerate(users):
        result.append(schemas.user.LeaderboardEntry(
            user_id=user.id,
            full_name=user.full_name or "Anonyme",
            profile_image_url=user.profile_image_url,
            xp=user.xp,
            rank=i + 1
        ))
    return result

@router.get("/friends/search", response_model=List[schemas.User])
def search_users(
    query: str,
    db: Session = Depends(deps.get_db),
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Rechercher des utilisateurs par nom ou email.
    """
    users = db.query(models.user.User).filter(
        or_(
            models.user.User.full_name.ilike(f"%{query}%"),
            models.user.User.email.ilike(f"%{query}%")
        )
    ).limit(10).all()
    return users

@router.post("/friends/add/{friend_id}")
def add_friend(
    friend_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.user.User = Depends(deps.get_current_user),
) -> Any:
    """
    Ajouter un ami.
    """
    if friend_id == current_user.id:
        raise HTTPException(status_code=400, detail="You cannot add yourself as friend")
        
    # Check if already friends
    existing = db.query(models.user.Friendship).filter(
        models.user.Friendship.user_id == current_user.id,
        models.user.Friendship.friend_id == friend_id
    ).first()
    
    if existing:
        return {"status": "already_friends"}
        
    friendship = models.user.Friendship(user_id=current_user.id, friend_id=friend_id)
    db.add(friendship)
    # For now, it's a "following" model, so friend doesn't have to accept
    # To make it mutual, we could add the reverse as well or wait for acceptance
    db.commit()
    return {"status": "success"}

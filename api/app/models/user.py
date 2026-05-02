from sqlalchemy import Column, Integer, String, Boolean, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.db.session import Base

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    full_name = Column(String, index=True)
    email = Column(String, unique=True, index=True, nullable=False)
    hashed_password = Column(String, nullable=False)
    is_active = Column(Boolean(), default=True)
    is_verified = Column(Boolean(), default=False)
    is_superuser = Column(Boolean(), default=False)
    profile_image_url = Column(String, nullable=True)
    
    # Stats
    xp: int = Column(Integer, default=0)
    gems: int = Column(Integer, default=10)
    game_level: int = Column(Integer, default=1)
    streak_days: int = Column(Integer, default=0)
    streak = Column(Integer, default=0)
    hearts = Column(Integer, default=5)
    last_heart_update_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # League
    league_id = Column(Integer, ForeignKey("leagues.id"), nullable=True)
    league = relationship("League", back_populates="users")
    
    # Preferences / Onboarding
    learning_language_id = Column(Integer, ForeignKey("languages.id"), nullable=True)
    current_level_id = Column(Integer, ForeignKey("proficiency_levels.id"), nullable=True)
    
    learning_language = relationship("Language")
    current_level = relationship("ProficiencyLevel")
    
    daily_goal = Column(String, nullable=True)
    daily_reminder_time = Column(String, nullable=True) # e.g. "08:00"
    notifications_enabled = Column(Boolean, default=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())

class League(Base):
    __tablename__ = "leagues"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True) # "Bronze", "Silver", etc.
    min_xp = Column(Integer, default=0)
    order = Column(Integer, default=0)
    icon_url = Column(String, nullable=True)
    
    users = relationship("User", back_populates="league")

class Friendship(Base):
    __tablename__ = "friendships"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    friend_id = Column(Integer, ForeignKey("users.id"))
    status = Column(String, default="accepted") # For now simplify to auto-accept or follow
    created_at = Column(DateTime(timezone=True), server_default=func.now())

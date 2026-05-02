from typing import Optional
from pydantic import BaseModel, EmailStr
from app.schemas.learning import Language, ProficiencyLevel

# Shared properties
class UserBase(BaseModel):
    email: Optional[EmailStr] = None
    is_active: Optional[bool] = True
    is_verified: bool = False
    is_superuser: bool = False
    full_name: Optional[str] = None
    profile_image_url: Optional[str] = None
    
    # Stats
    xp: int = 0
    gems: int = 10
    game_level: int = 1
    streak_days: int = 0
    streak: int = 0
    league_id: Optional[int] = None
    
    # Preferences / Onboarding
    learning_language_id: Optional[int] = None
    current_level_id: Optional[int] = None
    daily_goal: Optional[str] = None
    daily_reminder_time: Optional[str] = None
    notifications_enabled: bool = True

class LeagueBase(BaseModel):
    name: str
    min_xp: int = 0
    order: int = 0
    icon_url: Optional[str] = None

class League(LeagueBase):
    id: int
    class Config:
        from_attributes = True

class LeagueUpdate(BaseModel):
    name: Optional[str] = None
    min_xp: Optional[int] = None
    order: Optional[int] = None
    icon_url: Optional[str] = None

class LeaderboardEntry(BaseModel):
    user_id: int
    full_name: str
    profile_image_url: Optional[str] = None
    xp: int
    rank: int

# Properties to receive via API on creation
...

# Properties to receive via API on creation
class UserCreate(UserBase):
    email: EmailStr
    password: str

# Properties to receive via API on update
class UserUpdate(UserBase):
    password: Optional[str] = None

class UserInDBBase(UserBase):
    id: Optional[int] = None

    class Config:
        from_attributes = True

# Additional properties to return via API
class User(UserInDBBase):
    learning_language: Optional[Language] = None
    current_level: Optional[ProficiencyLevel] = None
    league: Optional[League] = None

# Additional properties stored in DB
class UserInDB(UserInDBBase):
    hashed_password: str

# Schema for OTP verification
class OTPVerify(BaseModel):
    email: EmailStr
    code: str

# Schema for Password Reset Request
class PasswordResetRequest(BaseModel):
    email: EmailStr

# Schema for Password Reset Confirm
class PasswordResetConfirm(BaseModel):
    email: EmailStr
    code: str
    new_password: str

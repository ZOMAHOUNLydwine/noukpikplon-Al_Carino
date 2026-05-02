from sqlalchemy import Column, Integer, String, ForeignKey, JSON, Boolean, Float, DateTime
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.db.session import Base

class Language(Base):
    __tablename__ = "languages"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, unique=True, index=True) # e.g. "Anglais", "Espagnol"
    code = Column(String, unique=True) # e.g. "en", "es"
    flag_url = Column(String) # URL or name of flag asset
    is_active = Column(Boolean, default=True)
    order = Column(Integer, default=0)

class ProficiencyLevel(Base):
    __tablename__ = "proficiency_levels"
    id = Column(Integer, primary_key=True, index=True)
    code = Column(String, unique=True, index=True) # "a1", "b2"
    name = Column(String) # "Débutant", "Intermédiaire"
    order = Column(Integer, default=0)

class Section(Base):
    __tablename__ = "sections"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    subtitle = Column(String)
    order = Column(Integer, default=0)
    
    language_id = Column(Integer, ForeignKey("languages.id"), nullable=True)
    level_id = Column(Integer, ForeignKey("proficiency_levels.id"), nullable=True)
    
    language = relationship("Language")
    level = relationship("ProficiencyLevel")
    lessons = relationship("Lesson", back_populates="section", cascade="all, delete-orphan")

class Lesson(Base):
    __tablename__ = "lessons"
    id = Column(Integer, primary_key=True, index=True)
    section_id = Column(Integer, ForeignKey("sections.id"))
    title = Column(String, index=True)
    type = Column(String) # 'vocabulary', 'grammar', 'checkpoint', 'bonus'
    icon_name = Column(String) # material icon name
    order = Column(Integer, default=0)
    xp_reward = Column(Integer, default=10)
    gems_reward = Column(Integer, default=5)
    is_level_up = Column(Boolean, default=False)
    
    section = relationship("Section", back_populates="lessons")
    exercises = relationship("Exercise", back_populates="lesson", cascade="all, delete-orphan")
    progress = relationship("UserProgress", back_populates="lesson", cascade="all, delete-orphan")

class PlacementTest(Base):
    __tablename__ = "placement_tests"
    id = Column(Integer, primary_key=True, index=True)
    language_id = Column(Integer, ForeignKey("languages.id"))
    title = Column(String)
    is_active = Column(Boolean, default=True)

    language = relationship("Language")
    exercises = relationship("Exercise", back_populates="placement_test")
    score_ranges = relationship("PlacementScoreRange", back_populates="placement_test", cascade="all, delete-orphan")

class PlacementScoreRange(Base):
    __tablename__ = "placement_score_ranges"
    id = Column(Integer, primary_key=True, index=True)
    placement_test_id = Column(Integer, ForeignKey("placement_tests.id"))
    min_score_percent = Column(Float)
    max_score_percent = Column(Float)
    level_id = Column(Integer, ForeignKey("proficiency_levels.id"))

    placement_test = relationship("PlacementTest", back_populates="score_ranges")
    level = relationship("ProficiencyLevel")

class Exercise(Base):
    __tablename__ = "exercises"
    id = Column(Integer, primary_key=True, index=True)
    lesson_id = Column(Integer, ForeignKey("lessons.id"), nullable=True)
    placement_test_id = Column(Integer, ForeignKey("placement_tests.id"), nullable=True)
    type = Column(String) # 'IMAGE_SELECT', 'TRANSLATE', 'LISTEN', 'SPEAK'
    question = Column(String)
    correct_answer = Column(String)
    options = Column(JSON) # JSON list or dict of choices
    audio_url = Column(String, nullable=True)
    image_url = Column(String, nullable=True)
    difficulty = Column(String, nullable=True) # e.g. "a1", "b2"
    order = Column(Integer, default=0)
    
    lesson = relationship("Lesson", back_populates="exercises")
    placement_test = relationship("PlacementTest", back_populates="exercises")

class UserProgress(Base):
    __tablename__ = "user_progress"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    lesson_id = Column(Integer, ForeignKey("lessons.id"))
    is_completed = Column(Boolean, default=False)
    score = Column(Float, default=0.0)
    attempts = Column(Integer, default=0)
    completed_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    lesson = relationship("Lesson", back_populates="progress")

class Flashcard(Base):
    __tablename__ = "flashcards"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    word = Column(String, index=True)
    phonetic = Column(String, nullable=True)
    translation = Column(String)
    example = Column(String)
    audio_url = Column(String, nullable=True)
    last_reviewed = Column(DateTime(timezone=True), onupdate=func.now())
    proficiency = Column(Integer, default=0) # 0 to 5

class ListeningExercise(Base):
    __tablename__ = "listening_exercises"
    id = Column(Integer, primary_key=True, index=True)
    audio_url = Column(String)
    transcript = Column(String)
    translation = Column(String)
    options = Column(JSON, nullable=True) # List of strings
    difficulty = Column(String) # 'a1', 'a2', etc.

class SpeakingExercise(Base):
    __tablename__ = "speaking_exercises"
    id = Column(Integer, primary_key=True, index=True)
    text_to_speak = Column(String)
    translation = Column(String)
    audio_reference_url = Column(String, nullable=True)
    difficulty = Column(String, nullable=True)

from typing import List, Optional, Any, Dict
from pydantic import BaseModel
from datetime import datetime

class ExerciseBase(BaseModel):
    type: str
    question: str
    correct_answer: str
    options: Optional[Any] = None
    audio_url: Optional[str] = None
    image_url: Optional[str] = None
    difficulty: Optional[str] = None
    order: int

class Exercise(ExerciseBase):
    id: int
    lesson_id: Optional[int] = None
    placement_test_id: Optional[int] = None

    class Config:
        from_attributes = True

class PlacementScoreRangeBase(BaseModel):
    min_score_percent: float
    max_score_percent: float
    level_id: int

class PlacementScoreRange(PlacementScoreRangeBase):
    id: int
    placement_test_id: int

    class Config:
        from_attributes = True

class PlacementTestBase(BaseModel):
    title: str
    is_active: bool = True
    language_id: int

class PlacementTest(PlacementTestBase):
    id: int
    exercises: List[Exercise] = []
    score_ranges: List[PlacementScoreRange] = []

    class Config:
        from_attributes = True

class LessonBase(BaseModel):
    title: str
    type: str
    icon_name: str
    order: int
    xp_reward: int
    gems_reward: int
    section_id: Optional[int] = None
    is_level_up: bool = False

class Lesson(LessonBase):
    id: int
    section_id: int
    exercises: List[Exercise] = []

    class Config:
        from_attributes = True

class SectionBase(BaseModel):
    title: str
    subtitle: str
    order: int
    language_id: Optional[int] = None
    level_id: Optional[int] = None

class Section(SectionBase):
    id: int
    lessons: List[Lesson] = []
    level: Optional["ProficiencyLevel"] = None

    class Config:
        from_attributes = True

class UserProgressBase(BaseModel):
    lesson_id: int
    is_completed: bool = False
    score: float = 0.0

class UserProgress(UserProgressBase):
    id: int
    user_id: int
    completed_at: Optional[datetime] = None

    class Config:
        from_attributes = True

class LessonCompletionResponse(BaseModel):
    progress: UserProgress
    leveled_up: bool = False
    new_game_level: int
    rank_up: bool = False
    xp_gained: int
    gems_gained: int

class LessonWithProgress(Lesson):
    is_completed: bool = False
    is_locked: bool = True

class FlashcardBase(BaseModel):
    word: str
    phonetic: Optional[str] = None
    translation: str
    example: Optional[str] = None
    audio_url: Optional[str] = None

class Flashcard(FlashcardBase):
    id: int
    user_id: int
    proficiency: int
    last_reviewed: Optional[datetime] = None

    class Config:
        from_attributes = True

class ListeningExerciseBase(BaseModel):
    audio_url: str
    transcript: str
    translation: str
    options: Optional[List[str]] = None
    difficulty: str

class ListeningExercise(ListeningExerciseBase):
    id: int

    class Config:
        from_attributes = True

class SpeakingExerciseBase(BaseModel):
    text_to_speak: str
    translation: str
    audio_reference_url: Optional[str] = None
    difficulty: Optional[str] = None

class SpeakingExercise(SpeakingExerciseBase):
    id: int

    class Config:
        from_attributes = True

class LanguageBase(BaseModel):
    name: str
    code: str
    flag_url: str
    is_active: bool = True
    order: int = 0

class Language(LanguageBase):
    id: int

    class Config:
        from_attributes = True

class ProficiencyLevelBase(BaseModel):
    code: str
    name: str
    order: int = 0

class ProficiencyLevel(ProficiencyLevelBase):
    id: int

    class Config:
        from_attributes = True

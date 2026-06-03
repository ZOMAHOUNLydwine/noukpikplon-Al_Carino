import math
import os
import shutil
import tempfile
from typing import Any, List, Optional
from fastapi import APIRouter, Depends, HTTPException, File, UploadFile
from sqlalchemy import func
from sqlalchemy.orm import Session
from app import crud, models, schemas, deps
from app.services.audio import AudioASRService, MMS_DIR

router = APIRouter()

def calculate_game_level(xp: int) -> int:
    """
    Calcule le niveau de jeu basé sur l'XP totale.
    XP pour niveau N = 100 * (N-1)^2
    """
    return math.floor(math.sqrt(xp / 100)) + 1

@router.get("/sections", response_model=List[schemas.learning.Section])
def read_sections(
    language_id: Optional[int] = None,
    level_id: Optional[int] = None,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer les sections. Si language_id/level_id fournis, on filtre dessus (Admin).
    Sinon, on filtre par la langue et le niveau de l'utilisateur actuel (Mobile).
    """
    query = db.query(models.learning.Section).join(models.learning.ProficiencyLevel)
    
    if language_id and level_id:
        query = query.filter(models.learning.Section.language_id == language_id)\
                     .filter(models.learning.Section.level_id == level_id)
    else:
        # User mode: Show everything up to their current level order
        user_level = db.query(models.learning.ProficiencyLevel).filter(models.learning.ProficiencyLevel.id == current_user.current_level_id).first()
        if user_level:
            query = query.filter(models.learning.Section.language_id == current_user.learning_language_id)\
                         .filter(models.learning.ProficiencyLevel.order <= user_level.order)
        else:
            # Fallback if no level set (show first level sections)
            min_order = db.query(func.min(models.learning.ProficiencyLevel.order)).scalar() or 0
            query = query.filter(models.learning.Section.language_id == current_user.learning_language_id)\
                         .filter(models.learning.ProficiencyLevel.order <= min_order)
                     
    sections = query.order_by(
        models.learning.ProficiencyLevel.order, 
        models.learning.Section.order
    ).all()
    return sections

@router.post("/sections", response_model=schemas.learning.Section)
def create_section(
    section_in: schemas.learning.SectionBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    section = models.learning.Section(**section_in.dict())
    db.add(section)
    db.commit()
    db.refresh(section)
    return section

@router.put("/sections/{section_id}", response_model=schemas.learning.Section)
def update_section(
    section_id: int,
    section_in: schemas.learning.SectionBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    section = db.query(models.learning.Section).filter(models.learning.Section.id == section_id).first()
    if not section:
        raise HTTPException(status_code=404, detail="Section not found")
    update_data = section_in.dict(exclude_unset=True)
    for field in update_data:
        setattr(section, field, update_data[field])
    db.add(section)
    db.commit()
    db.refresh(section)
    return section

@router.delete("/sections/{section_id}")
def delete_section(
    section_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    section = db.query(models.learning.Section).filter(models.learning.Section.id == section_id).first()
    if not section:
        raise HTTPException(status_code=404, detail="Section not found")
    db.delete(section)
    db.commit()
    return {"status": "success"}

@router.get("/sections/{section_id}/lessons", response_model=List[schemas.learning.LessonWithProgress])
def read_lessons_with_progress(
    section_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer les leçons d'une section avec l'état de progression de l'utilisateur.
    """
    lessons = db.query(models.learning.Lesson)\
        .filter(models.learning.Lesson.section_id == section_id)\
        .order_by(models.learning.Lesson.order).all()
    
    # Get user progress for these lessons
    user_progress = db.query(models.learning.UserProgress)\
        .filter(models.learning.UserProgress.user_id == current_user.id).all()
    
    completed_lesson_ids = {p.lesson_id for p in user_progress if p.is_completed}
    
    result = []
    # First lesson is unlocked by default if none completed in this section
    # Simplified logic: first lesson is unlocked, others locked unless previous is completed
    is_prev_completed = True # Assuming previous section finished or it's the first
    
    for i, lesson in enumerate(lessons):
        is_completed = lesson.id in completed_lesson_ids
        # A lesson is locked if the previous one is not completed
        is_locked = not is_prev_completed
        
        result.append(schemas.learning.LessonWithProgress(
            **schemas.learning.Lesson.from_orm(lesson).dict(),
            is_completed=is_completed,
            is_locked=is_locked
        ))
        is_prev_completed = is_completed
        
    return result

@router.get("/lessons/{lesson_id}/exercises", response_model=List[schemas.learning.Exercise])
def read_exercises(
    lesson_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer les exercices d'une leçon.
    """
    exercises = db.query(models.learning.Exercise)\
        .filter(models.learning.Exercise.lesson_id == lesson_id)\
        .order_by(models.learning.Exercise.order).all()
    return exercises

@router.post("/lessons", response_model=schemas.learning.Lesson)
def create_lesson(
    lesson_in: schemas.learning.LessonBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    lesson = models.learning.Lesson(**lesson_in.dict())
    db.add(lesson)
    db.commit()
    db.refresh(lesson)
    return lesson

@router.post("/sections/{section_id}/lessons", response_model=schemas.learning.Lesson)
def create_section_lesson(
    section_id: int,
    lesson_in: schemas.learning.LessonBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    lesson = models.learning.Lesson(**lesson_in.dict(exclude={"section_id"}), section_id=section_id)
    db.add(lesson)
    db.commit()
    db.refresh(lesson)
    return lesson


@router.put("/lessons/{lesson_id}", response_model=schemas.learning.Lesson)
def update_lesson(
    lesson_id: int,
    lesson_in: schemas.learning.LessonBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    lesson = db.query(models.learning.Lesson).filter(models.learning.Lesson.id == lesson_id).first()
    if not lesson:
        raise HTTPException(status_code=404, detail="Lesson not found")
    update_data = lesson_in.dict(exclude_unset=True)
    for field in update_data:
        setattr(lesson, field, update_data[field])
    db.add(lesson)
    db.commit()
    db.refresh(lesson)
    return lesson

@router.delete("/lessons/{lesson_id}")
def delete_lesson(
    lesson_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    lesson = db.query(models.learning.Lesson).filter(models.learning.Lesson.id == lesson_id).first()
    if not lesson:
        raise HTTPException(status_code=404, detail="Lesson not found")
    db.delete(lesson)
    db.commit()
    return {"status": "success"}

@router.post("/lessons/{lesson_id}/exercises", response_model=schemas.learning.Exercise)
def create_exercise(
    lesson_id: int,
    exercise_in: schemas.learning.ExerciseBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Créer un nouvel exercice pour une leçon (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    lesson = db.query(models.learning.Lesson).filter(models.learning.Lesson.id == lesson_id).first()
    if not lesson:
        raise HTTPException(status_code=404, detail="Lesson not found")
        
    exercise = models.learning.Exercise(**exercise_in.dict(), lesson_id=lesson_id)
    db.add(exercise)
    db.commit()
    db.refresh(exercise)
    return exercise

@router.post("/lessons/{lesson_id}/complete", response_model=schemas.learning.LessonCompletionResponse)
def complete_lesson(
    lesson_id: int,
    score: float,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Marquer une leçon comme terminée et attribuer les récompenses.
    """
    lesson = db.query(models.learning.Lesson).filter(models.learning.Lesson.id == lesson_id).first()
    if not lesson:
        raise HTTPException(status_code=404, detail="Leçon non trouvée")
    
    old_game_level = calculate_game_level(current_user.xp)
    leveled_up = False
    rank_up = False
    xp_gained = 0
    gems_gained = 0
    
    # Update or create progress
    progress = db.query(models.learning.UserProgress)\
        .filter(models.learning.UserProgress.user_id == current_user.id, 
                models.learning.UserProgress.lesson_id == lesson_id).first()
    
    if not progress:
        progress = models.learning.UserProgress(
            user_id=current_user.id,
            lesson_id=lesson_id,
            is_completed=True,
            score=score,
            attempts=1
        )
        db.add(progress)
        
        # Reward user (first time only)
        xp_gained = lesson.xp_reward
        gems_gained = lesson.gems_reward
        current_user.xp += xp_gained
        current_user.gems += gems_gained
        
        # Check for game level up
        new_game_level = calculate_game_level(current_user.xp)
        if new_game_level > old_game_level:
            current_user.game_level = new_game_level
            leveled_up = True
        
        # Streak update logic
        from datetime import date, timedelta
        today = date.today()
        last_activity = current_user.updated_at.date() if current_user.updated_at else None
        
        if last_activity == today - timedelta(days=1):
            current_user.streak += 1
        elif last_activity != today:
            current_user.streak = 1
            
        db.add(current_user)
    else:
        # User already completed or tried this lesson
        was_completed = progress.is_completed
        progress.is_completed = True
        progress.score = max(progress.score, score)
        progress.attempts += 1
        
        # If it's the first time completing (even if progress existed but was failed)
        if not was_completed:
            xp_gained = lesson.xp_reward
            gems_gained = lesson.gems_reward
            current_user.xp += xp_gained
            current_user.gems += gems_gained
            
            new_game_level = calculate_game_level(current_user.xp)
            if new_game_level > old_game_level:
                current_user.game_level = new_game_level
                leveled_up = True
            db.add(current_user)
            
        db.add(progress)
    
    db.commit()
    db.refresh(progress)

    # RANK UP LOGIC (A1 -> A2)
    if lesson.is_level_up and progress.is_completed:
        current_level = db.query(models.learning.ProficiencyLevel).filter(models.learning.ProficiencyLevel.id == current_user.current_level_id).first()
        if current_level:
            next_level = db.query(models.learning.ProficiencyLevel)\
                .filter(models.learning.ProficiencyLevel.order > current_level.order)\
                .order_by(models.learning.ProficiencyLevel.order).first()
            
            if next_level:
                current_user.current_level_id = next_level.id
                rank_up = True
                db.add(current_user)
                db.commit()
    
    return {
        "progress": progress,
        "leveled_up": leveled_up,
        "new_game_level": calculate_game_level(current_user.xp),
        "rank_up": rank_up,
        "xp_gained": xp_gained,
        "gems_gained": gems_gained
    }

@router.get("/placement-tests/{language_id}", response_model=schemas.learning.PlacementTest)
def read_placement_test(
    language_id: int,
    db: Session = Depends(deps.get_db)
):
    """
    Récupérer le test de placement actif pour une langue donnée.
    """
    test = db.query(models.learning.PlacementTest)\
        .filter(models.learning.PlacementTest.language_id == language_id)\
        .filter(models.learning.PlacementTest.is_active == True)\
        .first()
    if not test:
        raise HTTPException(status_code=404, detail="Aucun test de placement trouvé pour cette langue")
    return test

@router.post("/placement-tests/{test_id}/submit")
def submit_placement_test(
    test_id: int,
    score_percent: float,
    db: Session = Depends(deps.get_db),
    current_user: models.user.User = Depends(deps.get_current_user)
):
    """
    Soumettre le score du test et mettre à jour le niveau de l'utilisateur.
    """
    test = db.query(models.learning.PlacementTest).filter(models.learning.PlacementTest.id == test_id).first()
    if not test:
        raise HTTPException(status_code=404, detail="Test non trouvé")

    # Trouver le palier de score correspondant
    range_match = db.query(models.learning.PlacementScoreRange)\
        .filter(models.learning.PlacementScoreRange.placement_test_id == test_id)\
        .filter(models.learning.PlacementScoreRange.min_score_percent <= score_percent)\
        .filter(models.learning.PlacementScoreRange.max_score_percent >= score_percent)\
        .first()

    if not range_match:
        # Par défaut, on prend le niveau le plus bas si aucun range ne match
        first_level = db.query(models.learning.ProficiencyLevel).order_by(models.learning.ProficiencyLevel.order).first()
        level_id = first_level.id if first_level else None
    else:
        level_id = range_match.level_id

    if level_id:
        current_user.current_level_id = level_id
        db.add(current_user)
        db.commit()
        db.refresh(current_user)

    return {
        "success": True,
        "new_level_id": level_id,
        "score_percent": score_percent
    }

@router.post("/placement-tests", response_model=schemas.learning.PlacementTest)
def create_placement_test(
    test_in: schemas.learning.PlacementTestBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Créer un nouveau test de placement (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    test = models.learning.PlacementTest(**test_in.dict())
    db.add(test)
    db.commit()
    db.refresh(test)
    return test

@router.post("/placement-tests/{test_id}/ranges", response_model=schemas.learning.PlacementScoreRange)
def create_placement_range(
    test_id: int,
    range_in: schemas.learning.PlacementScoreRangeBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Ajouter un palier de score à un test (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    db_range = models.learning.PlacementScoreRange(**range_in.dict(), placement_test_id=test_id)
    db.add(db_range)
    db.commit()
    db.refresh(db_range)
    return db_range

@router.put("/placement-tests/ranges/{range_id}", response_model=schemas.learning.PlacementScoreRange)
def update_placement_range(
    range_id: int,
    range_in: schemas.learning.PlacementScoreRangeBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Mettre à jour un palier de score (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    db_range = db.query(models.learning.PlacementScoreRange).filter(models.learning.PlacementScoreRange.id == range_id).first()
    if not db_range:
        raise HTTPException(status_code=404, detail="Palier non trouvé")
    
    update_data = range_in.dict(exclude_unset=True)
    for field in update_data:
        setattr(db_range, field, update_data[field])
        
    db.add(db_range)
    db.commit()
    db.refresh(db_range)
    return db_range

@router.delete("/placement-tests/ranges/{range_id}")
def delete_placement_range(
    range_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Supprimer un palier de score (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    db_range = db.query(models.learning.PlacementScoreRange).filter(models.learning.PlacementScoreRange.id == range_id).first()
    if not db_range:
        raise HTTPException(status_code=404, detail="Palier non trouvé")
    
    db.delete(db_range)
    db.commit()
    return {"status": "success"}

@router.get("/practice/flashcards", response_model=List[schemas.learning.Flashcard])
def read_flashcards(
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer les flashcards (globales pour le moment).
    """
    flashcards = db.query(models.learning.Flashcard).all()
    return flashcards

@router.get("/practice/listening", response_model=List[schemas.learning.ListeningExercise])
def read_listening_exercises(
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer les exercices d'écoute.
    """
    exercises = db.query(models.learning.ListeningExercise).all()
    return exercises

@router.get("/practice/speaking", response_model=List[schemas.learning.SpeakingExercise])
def read_speaking_exercises(
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer les exercices d'expression.
    """
    exercises = db.query(models.learning.SpeakingExercise).all()
    return exercises

@router.get("/languages", response_model=List[schemas.learning.Language])
def read_languages(
    db: Session = Depends(deps.get_db),
) -> Any:
    """
    Récupérer les langues supportées (public).
    """
    languages = db.query(models.learning.Language).filter(models.learning.Language.is_active == True).order_by(models.learning.Language.order).all()
    return languages

@router.post("/languages", response_model=schemas.learning.Language)
def create_language(
    language_in: schemas.learning.LanguageBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Créer une nouvelle langue (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    language = models.learning.Language(**language_in.dict())
    db.add(language)
    db.commit()
    db.refresh(language)
    return language

@router.put("/languages/{language_id}", response_model=schemas.learning.Language)
def update_language(
    language_id: int,
    language_in: schemas.learning.LanguageBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Mettre à jour une langue (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    language = db.query(models.learning.Language).filter(models.learning.Language.id == language_id).first()
    if not language:
        raise HTTPException(status_code=404, detail="Langue non trouvée")
    
    update_data = language_in.dict(exclude_unset=True)
    for field in update_data:
        setattr(language, field, update_data[field])
        
    db.add(language)
    db.commit()
    db.refresh(language)
    return language

@router.delete("/languages/{language_id}", response_model=schemas.learning.Language)
def delete_language(
    language_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Supprimer une langue (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    language = db.query(models.learning.Language).filter(models.learning.Language.id == language_id).first()
    if not language:
        raise HTTPException(status_code=404, detail="Langue non trouvée")
    
    db.delete(language)
    db.commit()
    return language

@router.put("/exercises/{exercise_id}", response_model=schemas.learning.Exercise)
def update_exercise(
    exercise_id: int,
    exercise_in: schemas.learning.ExerciseBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Mettre à jour un exercice (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    exercise = db.query(models.learning.Exercise).filter(models.learning.Exercise.id == exercise_id).first()
    if not exercise:
        raise HTTPException(status_code=404, detail="Exercice non trouvé")
    
    update_data = exercise_in.dict(exclude_unset=True)
    for field in update_data:
        setattr(exercise, field, update_data[field])
        
    db.add(exercise)
    db.commit()
    db.refresh(exercise)
    return exercise

@router.delete("/exercises/{exercise_id}")
def delete_exercise(
    exercise_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    exercise = db.query(models.learning.Exercise).filter(models.learning.Exercise.id == exercise_id).first()
    if not exercise:
        raise HTTPException(status_code=404, detail="Exercice non trouvé")
    db.delete(exercise)
    db.commit()
    return {"status": "success"}

# --- Proficiency Levels CRUD ---

@router.get("/levels", response_model=List[schemas.learning.ProficiencyLevel])
def read_levels(
    db: Session = Depends(deps.get_db),
) -> Any:
    """
    Récupérer tous les niveaux de compétence.
    """
    levels = db.query(models.learning.ProficiencyLevel).order_by(models.learning.ProficiencyLevel.order).all()
    return levels

@router.post("/levels", response_model=schemas.learning.ProficiencyLevel)
def create_level(
    level_in: schemas.learning.ProficiencyLevelBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    level = models.learning.ProficiencyLevel(**level_in.dict())
    db.add(level)
    db.commit()
    db.refresh(level)
    return level

@router.put("/levels/{level_id}", response_model=schemas.learning.ProficiencyLevel)
def update_level(
    level_id: int,
    level_in: schemas.learning.ProficiencyLevelBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    level = db.query(models.learning.ProficiencyLevel).filter(models.learning.ProficiencyLevel.id == level_id).first()
    if not level:
        raise HTTPException(status_code=404, detail="Niveau non trouvé")
    update_data = level_in.dict(exclude_unset=True)
    for field in update_data:
        setattr(level, field, update_data[field])
    db.add(level)
    db.commit()
    db.refresh(level)
    return level

@router.delete("/levels/{level_id}")
def delete_level(
    level_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    level = db.query(models.learning.ProficiencyLevel).filter(models.learning.ProficiencyLevel.id == level_id).first()
    if not level:
        raise HTTPException(status_code=404, detail="Niveau non trouvé")
    db.delete(level)
    db.commit()
    return {"status": "success"}

# --- Practice Module Items CRUD ---

@router.get("/practice/flashcards", response_model=List[schemas.learning.Flashcard])
def read_flashcards(
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Récupérer les flashcards de l'utilisateur.
    """
    return db.query(models.learning.Flashcard).filter(models.learning.Flashcard.user_id == current_user.id).all()

@router.get("/practice/listening", response_model=List[schemas.learning.ListeningExercise])
def read_listening_exercises(
    difficulty: Optional[str] = None,
    db: Session = Depends(deps.get_db),
) -> Any:
    """
    Récupérer les exercices d'écoute, éventuellement filtrés par difficulté.
    """
    query = db.query(models.learning.ListeningExercise)
    if difficulty:
        query = query.filter(models.learning.ListeningExercise.difficulty == difficulty)
    return query.all()

@router.get("/practice/speaking", response_model=List[schemas.learning.SpeakingExercise])
def read_speaking_exercises(
    difficulty: Optional[str] = None,
    db: Session = Depends(deps.get_db),
) -> Any:
    """
    Récupérer les exercices d'expression orale, éventuellement filtrés par difficulté.
    """
    query = db.query(models.learning.SpeakingExercise)
    if difficulty:
        query = query.filter(models.learning.SpeakingExercise.difficulty == difficulty)
    return query.all()

@router.post("/practice/speaking/{exercise_id}/verify")
def verify_speaking_practice(
    exercise_id: int,
    file: UploadFile = File(...),
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Vérifie la prononciation de l'utilisateur pour un exercice de pratique libre.
    """
    exercise = db.query(models.learning.SpeakingExercise).filter(models.learning.SpeakingExercise.id == exercise_id).first()
    if not exercise:
        raise HTTPException(status_code=404, detail="Speaking exercise not found")
        
    suffix = os.path.splitext(file.filename)[1] if file.filename else ".wav"
    with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as temp_file:
        shutil.copyfileobj(file.file, temp_file)
        temp_path = temp_file.name
        
    try:
        lang_code = "fr"
        if current_user.learning_language_id:
            lang_obj = db.query(models.learning.Language).filter(models.learning.Language.id == current_user.learning_language_id).first()
            if lang_obj:
                lang_code = lang_obj.code
                
        transcription = ""
        is_fallback = False
        
        if lang_code in ["fon", "yor", "yo"] and not (os.path.exists(os.path.join(MMS_DIR, "config.json"))):
            is_fallback = True
        else:
            transcription = AudioASRService.transcribe(temp_path, lang_code)
            
        analysis = AudioASRService.analyze_pronunciation(
            transcription=transcription,
            expected=exercise.text_to_speak,
            is_fallback=is_fallback
        )
        
        audio_url = AudioASRService.upload_to_cloudinary(temp_path)
        
        return {
            "score": analysis["score"],
            "words": analysis["words"],
            "tip": analysis["tip"],
            "transcription": analysis["transcription"],
            "audio_url": audio_url
        }
    finally:
        if os.path.exists(temp_path):
            os.remove(temp_path)

@router.post("/exercises/{exercise_id}/verify-speaking")
def verify_speaking_lesson(
    exercise_id: int,
    file: UploadFile = File(...),
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Vérifie la prononciation pour un exercice type SPEAK dans une leçon normale.
    """
    exercise = db.query(models.learning.Exercise).filter(models.learning.Exercise.id == exercise_id).first()
    if not exercise:
        raise HTTPException(status_code=404, detail="Exercise not found")
        
    if exercise.type != "SPEAK":
        raise HTTPException(status_code=400, detail="Exercise is not of type SPEAK")
        
    suffix = os.path.splitext(file.filename)[1] if file.filename else ".wav"
    with tempfile.NamedTemporaryFile(delete=False, suffix=suffix) as temp_file:
        shutil.copyfileobj(file.file, temp_file)
        temp_path = temp_file.name
        
    try:
        lang_code = "fr"
        if exercise.lesson and exercise.lesson.section and exercise.lesson.section.language:
            lang_code = exercise.lesson.section.language.code
        elif current_user.learning_language_id:
            lang_obj = db.query(models.learning.Language).filter(models.learning.Language.id == current_user.learning_language_id).first()
            if lang_obj:
                lang_code = lang_obj.code
                
        transcription = ""
        is_fallback = False
        
        if lang_code in ["fon", "yor", "yo"] and not (os.path.exists(os.path.join(MMS_DIR, "config.json"))):
            is_fallback = True
        else:
            transcription = AudioASRService.transcribe(temp_path, lang_code)
            
        expected_text = exercise.correct_answer or exercise.question
        
        analysis = AudioASRService.analyze_pronunciation(
            transcription=transcription,
            expected=expected_text,
            is_fallback=is_fallback
        )
        
        audio_url = AudioASRService.upload_to_cloudinary(temp_path)
        
        return {
            "score": analysis["score"],
            "words": analysis["words"],
            "tip": analysis["tip"],
            "transcription": analysis["transcription"],
            "audio_url": audio_url,
            "is_correct": analysis["score"] >= 60
        }
    finally:
        if os.path.exists(temp_path):
            os.remove(temp_path)

@router.post("/practice/flashcards", response_model=schemas.learning.Flashcard)
def create_flashcard(
    item_in: schemas.learning.FlashcardBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    item = models.learning.Flashcard(**item_in.dict(), user_id=current_user.id)
    db.add(item)
    db.commit()
    db.refresh(item)
    return item

@router.put("/practice/flashcards/{id}", response_model=schemas.learning.Flashcard)
def update_flashcard(
    id: int,
    item_in: schemas.learning.FlashcardBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    item = db.query(models.learning.Flashcard).filter(models.learning.Flashcard.id == id, models.learning.Flashcard.user_id == current_user.id).first()
    if not item: raise HTTPException(status_code=404)
    for field, value in item_in.dict().items(): setattr(item, field, value)
    db.add(item)
    db.commit()
    db.refresh(item)
    return item

@router.delete("/practice/flashcards/{id}")
def delete_flashcard(id: int, db: Session = Depends(deps.get_db), current_user: models.User = Depends(deps.get_current_user)) -> Any:
    item = db.query(models.learning.Flashcard).filter(models.learning.Flashcard.id == id, models.learning.Flashcard.user_id == current_user.id).first()
    if not item: raise HTTPException(status_code=404)
    db.delete(item)
    db.commit()
    return {"status": "success"}

# Similar endpoints for Listening and Speaking...
@router.post("/practice/listening", response_model=schemas.learning.ListeningExercise)
def create_listening(item_in: schemas.learning.ListeningExerciseBase, db: Session = Depends(deps.get_db), current_user: models.User = Depends(deps.get_current_user)) -> Any:
    item = models.learning.ListeningExercise(**item_in.dict())
    db.add(item)
    db.commit()
    db.refresh(item)
    return item

@router.put("/practice/listening/{id}", response_model=schemas.learning.ListeningExercise)
def update_listening(id: int, item_in: schemas.learning.ListeningExerciseBase, db: Session = Depends(deps.get_db), current_user: models.User = Depends(deps.get_current_user)) -> Any:
    item = db.query(models.learning.ListeningExercise).filter(models.learning.ListeningExercise.id == id).first()
    if not item: raise HTTPException(status_code=404)
    for field, value in item_in.dict().items(): setattr(item, field, value)
    db.add(item)
    db.commit()
    db.refresh(item)
    return item

@router.delete("/practice/listening/{id}")
def delete_listening(id: int, db: Session = Depends(deps.get_db), current_user: models.User = Depends(deps.get_current_user)) -> Any:
    item = db.query(models.learning.ListeningExercise).filter(models.learning.ListeningExercise.id == id).first()
    if not item: raise HTTPException(status_code=404)
    db.delete(item)
    db.commit()
    return {"status": "success"}

@router.post("/practice/speaking", response_model=schemas.learning.SpeakingExercise)
def create_speaking(item_in: schemas.learning.SpeakingExerciseBase, db: Session = Depends(deps.get_db), current_user: models.User = Depends(deps.get_current_user)) -> Any:
    item = models.learning.SpeakingExercise(**item_in.dict())
    db.add(item)
    db.commit()
    db.refresh(item)
    return item

@router.put("/practice/speaking/{id}", response_model=schemas.learning.SpeakingExercise)
def update_speaking(id: int, item_in: schemas.learning.SpeakingExerciseBase, db: Session = Depends(deps.get_db), current_user: models.User = Depends(deps.get_current_user)) -> Any:
    item = db.query(models.learning.SpeakingExercise).filter(models.learning.SpeakingExercise.id == id).first()
    if not item: raise HTTPException(status_code=404)
    for field, value in item_in.dict().items(): setattr(item, field, value)
    db.add(item)
    db.commit()
    db.refresh(item)
    return item

@router.post("/placement-tests/{test_id}/exercises", response_model=schemas.learning.Exercise)
def create_placement_exercise(
    test_id: int,
    exercise_in: schemas.learning.ExerciseBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Créer un nouvel exercice et l'associer à un test de placement (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    exercise = models.learning.Exercise(**exercise_in.dict(), placement_test_id=test_id)
    db.add(exercise)
    db.commit()
    db.refresh(exercise)
    return exercise

@router.put("/placement-tests/exercises/{exercise_id}", response_model=schemas.learning.Exercise)
def update_placement_exercise(
    exercise_id: int,
    exercise_in: schemas.learning.ExerciseBase,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Mettre à jour un exercice de test de placement (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    exercise = db.query(models.learning.Exercise).filter(models.learning.Exercise.id == exercise_id).first()
    if not exercise:
        raise HTTPException(status_code=404, detail="Exercice non trouvé")
    
    update_data = exercise_in.dict(exclude_unset=True)
    for field in update_data:
        setattr(exercise, field, update_data[field])
        
    db.add(exercise)
    db.commit()
    db.refresh(exercise)
    return exercise

@router.delete("/placement-tests/exercises/{exercise_id}")
def delete_placement_exercise(
    exercise_id: int,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Supprimer un exercice de test de placement (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    exercise = db.query(models.learning.Exercise).filter(models.learning.Exercise.id == exercise_id).first()
    if not exercise:
        raise HTTPException(status_code=404, detail="Exercice non trouvé")
    
    db.delete(exercise)
    db.commit()
    return {"status": "success"}

@router.post("/placement-tests/{test_id}/link-exercises")
def link_exercises_to_test(
    test_id: int,
    exercise_ids: List[int],
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Associer une liste d'exercices à un test de placement (admin).
    """
    if not current_user.is_superuser:
        raise HTTPException(status_code=403, detail="Not enough permissions")
    
    db.query(models.learning.Exercise).filter(models.learning.Exercise.id.in_(exercise_ids))\
        .update({models.learning.Exercise.placement_test_id: test_id}, synchronize_session=False)
    
    db.commit()
    return {"status": "success"}

@router.delete("/practice/speaking/{id}")
def delete_speaking(id: int, db: Session = Depends(deps.get_db), current_user: models.User = Depends(deps.get_current_user)) -> Any:
    item = db.query(models.learning.SpeakingExercise).filter(models.learning.SpeakingExercise.id == id).first()
    if not item: raise HTTPException(status_code=404)
    db.delete(item)
    db.commit()
    return {"status": "success"}

@router.get("/placement-tests/{language_id}")
def get_placement_test(
    language_id: int,
    db: Session = Depends(deps.get_db),
) -> Any:
    """
    Récupérer le test de placement pour une langue donnée (Mobile).
    """
    test = db.query(models.learning.PlacementTest).filter(
        models.learning.PlacementTest.language_id == language_id,
        models.learning.PlacementTest.is_active == True
    ).first()
    
    if not test:
        raise HTTPException(status_code=404, detail="Test de placement non trouvé")
        
    return test

@router.post("/placement-tests/{test_id}/submit")
def submit_placement_test(
    test_id: int,
    score_percent: float,
    db: Session = Depends(deps.get_db),
    current_user: models.User = Depends(deps.get_current_user),
) -> Any:
    """
    Soumettre les résultats du test de placement et définir le niveau de l'utilisateur.
    """
    test = db.query(models.learning.PlacementTest).filter(models.learning.PlacementTest.id == test_id).first()
    if not test:
        raise HTTPException(status_code=404, detail="Test non trouvé")
        
    # Find the appropriate level based on score ranges
    ranges = db.query(models.learning.PlacementScoreRange).filter(
        models.learning.PlacementScoreRange.placement_test_id == test_id
    ).all()
    
    target_level_id = None
    for r in ranges:
        if r.min_score_percent <= score_percent <= r.max_score_percent:
            target_level_id = r.level_id
            break
            
    if not target_level_id:
        # Fallback to the lowest range or first level
        if ranges:
            target_level_id = min(ranges, key=lambda x: x.min_score_percent).level_id
            
    if target_level_id:
        current_user.current_level_id = target_level_id
        db.add(current_user)
        db.commit()
        db.refresh(current_user)
        
    level = db.query(models.learning.ProficiencyLevel).filter(models.learning.ProficiencyLevel.id == target_level_id).first()
    return {
        "message": "Résultats enregistrés",
        "score_percent": score_percent,
        "level": level
    }

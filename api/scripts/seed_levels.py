import sys
import os
from sqlalchemy.orm import Session

# Add the project root to sys.path
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.db.session import SessionLocal
from app.models.learning import ProficiencyLevel

def seed_levels():
    db = SessionLocal()
    try:
        # Check if levels exist
        if db.query(ProficiencyLevel).count() == 0:
            levels = [
                ProficiencyLevel(code="a1", name="Débutant", order=1),
                ProficiencyLevel(code="a2", name="Élémentaire", order=2),
                ProficiencyLevel(code="b1", name="Intermédiaire", order=3),
                ProficiencyLevel(code="b2", name="Intermédiaire Supérieur", order=4),
                ProficiencyLevel(code="c1", name="Avancé", order=5),
            ]
            db.add_all(levels)
            db.commit()
            print("Niveaux de compétence ajoutés avec succès.")
        else:
            print("Les niveaux de compétence existent déjà.")
    finally:
        db.close()

if __name__ == "__main__":
    seed_levels()

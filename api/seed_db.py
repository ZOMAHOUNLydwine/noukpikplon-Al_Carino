from sqlalchemy.orm import Session
from app.db.session import SessionLocal
from app.models.learning import Section, Lesson, Exercise, Language, ProficiencyLevel

def seed_data():
    db: Session = SessionLocal()
    try:
        # Check if already seeded
        if db.query(Section).first():
            print("Database already has data.")
            return

        # 1. Seed Languages
        print("Seeding Languages...")
        es = Language(name="Espagnol", code="es", flag_url="https://raw.githubusercontent.com/lipis/flag-icons/main/flags/4x3/es.svg", order=1)
        fr = Language(name="Français", code="fr", flag_url="https://raw.githubusercontent.com/lipis/flag-icons/main/flags/4x3/fr.svg", order=2)
        en = Language(name="Anglais", code="en", flag_url="https://raw.githubusercontent.com/lipis/flag-icons/main/flags/4x3/gb.svg", order=3)
        db.add_all([es, fr, en])
        db.flush()

        # 2. Seed Proficiency Levels
        print("Seeding Proficiency Levels...")
        a1 = ProficiencyLevel(code="a1", name="Débutant", order=1)
        a2 = ProficiencyLevel(code="a2", name="Élémentaire", order=2)
        b1 = ProficiencyLevel(code="b1", name="Intermédiaire", order=3)
        db.add_all([a1, a2, b1])
        db.flush()

        # 3. Create Sections for Spanish A1
        print("Seeding Spanish A1 Content...")
        section_es_a1 = Section(
            title="Introduction à l'Espagnol",
            subtitle="Les bases indispensables.",
            order=1,
            language_id=es.id,
            level_id=a1.id
        )
        db.add(section_es_a1)
        db.flush()

        l1_es = Lesson(
            section_id=section_es_a1.id,
            title="Premiers pas",
            type="vocabulary",
            icon_name="waving_hand",
            order=1
        )
        db.add(l1_es)
        db.flush()

        # 4. Create Sections for French A1
        print("Seeding French A1 Content...")
        section_fr_a1 = Section(
            title="Bases du Français",
            subtitle="Commencez votre voyage ici.",
            order=1,
            language_id=fr.id,
            level_id=a1.id
        )
        db.add(section_fr_a1)
        db.flush()

        l1_fr = Lesson(
            section_id=section_fr_a1.id,
            title="Salutations",
            type="vocabulary",
            icon_name="chat",
            order=1
        )
        db.add(l1_fr)
        db.flush()

        # 5. Create Exercises for French Lesson
        ex_fr = Exercise(
            lesson_id=l1_fr.id,
            type="IMAGE_SELECT",
            question="SÉLECTIONNEZ 'UN CHAT'",
            correct_answer="le chat",
            options=[
                {'word': 'le chien', 'image': 'https://placehold.co/200x200?text=Chien'},
                {'word': 'le chat', 'image': 'https://placehold.co/200x200?text=Chat'},
            ],
            order=1
        )
        db.add(ex_fr)

        db.commit()
        print("Seed completed successfully!")

    except Exception as e:
        print(f"Error seeding data: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    seed_data()

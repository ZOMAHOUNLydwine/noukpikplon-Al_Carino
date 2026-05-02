from app.db.session import SessionLocal
from app.models.learning import Language

db = SessionLocal()
try:
    if not db.query(Language).first():
        lang1 = Language(name="Espagnol", code="ES", flag_url="https://raw.githubusercontent.com/lipis/flag-icons/main/flags/4x3/es.svg", order=1)
        lang2 = Language(name="Français", code="FR", flag_url="https://raw.githubusercontent.com/lipis/flag-icons/main/flags/4x3/fr.svg", order=2)
        lang3 = Language(name="Japonais", code="JP", flag_url="https://raw.githubusercontent.com/lipis/flag-icons/main/flags/4x3/jp.svg", order=3)
        lang4 = Language(name="Allemand", code="DE", flag_url="https://raw.githubusercontent.com/lipis/flag-icons/main/flags/4x3/de.svg", order=4)
        db.add_all([lang1, lang2, lang3, lang4])
        db.commit()
        print("Languages seeded.")
    else:
        print("Languages already exist.")
except Exception as e:
    print(f"Error: {e}")
finally:
    db.close()

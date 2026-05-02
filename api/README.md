# Lingua API - Backend

Cette API est construite avec **FastAPI** et suit les meilleures pratiques de développement.

## Fonctionnalités implémentées
- Inscription des utilisateurs (`POST /api/v1/users/`)
- Connexion avec JWT (`POST /api/v1/login/access-token`)
- Gestion de la base de données avec SQLAlchemy
- Validation des données avec Pydantic

## Installation

1. **Créer un environnement virtuel** :
   ```bash
   python -m venv venv
   source venv/bin/activate  # Sur Windows: venv\Scripts\activate
   ```

2. **Installer les dépendances** :
   ```bash
   pip install -r requirements.txt
   ```

3. **Configurer les variables d'environnement** :
   Le fichier `.env` est déjà pré-configuré avec les accès à la base de données fournis. **Note : PostgreSQL est obligatoire (pas de SQLite).**

4. **Lancer l'application** :
   ```bash
   uvicorn app.main:app --reload
   ```

## Documentation
Une fois l'application lancée, accédez à :
- **Swagger UI** : http://127.0.0.1:8000/docs
- **ReDoc** : http://127.0.0.1:8000/redoc

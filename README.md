# 🌍 Nukpikplon

Nukpikplon est une plateforme d'apprentissage des langues riche en fonctionnalités et ludifiée, conçue pour rendre l'apprentissage des langues mondiales (français, espagnol, anglais, allemand, japonais) et des langues locales béninoises/africaines (telles que le **Fon** et le **Yoruba**) engageant, interactif et accessible. Inspirée par les applications modernes d'apprentissage comme Duolingo, Nukpikplon intègre un système d'évaluation automatique de la prononciation par reconnaissance vocale, des ligues d'utilisateurs, des tests de placement, des cartes mémoire (flashcards) basées sur la répétition espacée, et un tableau de bord d'administration dédié.

---

## 🏗️ Architecture du Système

Nukpikplon est structuré sous forme de monorepo composé de trois grandes parties :

```mermaid
graph TD
    User([Client Mobile Utilisateur]) -->|HTTP / Requêtes API| API[API Backend FastAPI]
    Admin([Client Web Admin]) -->|HTTP / Requêtes API| API
    
    subgraph Services Backend
        API -->|ORM / SQL| DB[(Base de données PostgreSQL)]
        API -->|Chargement paresseux ASR| Whisper[Moteur ASR Whisper <br/> Français, Espagnol, Anglais...]
        API -->|Chargement paresseux ASR| MetaMMS[Moteur ASR Meta MMS + Adaptateurs <br/> Fon, Yoruba]
        API -->|Stockage Audio| Cloudinary[Stockage Cloudinary]
        API -->|Envoi OTP & Reset| Brevo[API SMTP Brevo]
    end
```

1. **Backend (`api/`)** : Développé en **FastAPI** (Python). Gère l'état utilisateur, la ludification, et héberge le moteur de reconnaissance vocale locale (ASR) via des modèles spécialisés.
2. **Application Mobile (`lingua/`)** : Développée en **Flutter** (Dart) pour Android et iOS, offrant une interface soignée et un parcours d'apprentissage interactif.
3. **Tableau de bord d'administration (`admin/`)** : Développé en **React** + **Vite** + **TypeScript** + **Tailwind CSS**, permettant aux gestionnaires de configurer les cours, les exercices, les ligues et de suivre les statistiques d'utilisation.

---

## 🛠️ Stack Technique

| Composant | Technologie | Rôle |
| :--- | :--- | :--- |
| **API Backend** | [FastAPI](https://fastapi.tiangolo.com/) (Python 3.11) | API REST asynchrone performante. |
| **Accès Données & Migrations**| [SQLAlchemy](https://www.sqlalchemy.org/) & [Alembic](https://alembic.sqlalchemy.org/) | Modélisation des données et migrations de base sous PostgreSQL. |
| **Reconnaissance Vocale (ASR)**| [Faster-Whisper](https://github.com/SYSTRAN/faster-whisper) | Modèle Whisper optimisé en INT8 sur CPU pour les langues mondiales. |
| | [HuggingFace Transformers](https://huggingface.co/docs/transformers/index) | Modèle Meta MMS (Massively Multilingual Speech) pour les langues locales. |
| | [Cloudinary](https://cloudinary.com/) | Téléversement et archivage des fichiers audio prononcés par les utilisateurs. |
| **Envoi d'e-mails** | [Brevo (SMTP)](https://www.brevo.com/) | Gestion de l'envoi de codes OTP d'inscription et de réinitialisation. |
| **Client Mobile** | [Flutter](https://flutter.dev/) | Framework natif cross-platform (iOS, Android). |
| **Dashboard Admin** | [React 19](https://react.dev/), [Vite](https://vitejs.dev/) | Frontend SPA rapide, dynamique et réactif. |
| | [Tailwind CSS v4](https://tailwindcss.com/) | Framework CSS utilitaire. |
| | [Recharts](https://recharts.org/) | Graphiques interactifs et indicateurs de performance. |

---

## 🌟 Fonctionnalités Principales

- **Onboarding Personnalisé** : Création de profil, choix d'objectifs journaliers, et **Test de placement** optionnel associé aux niveaux du CECRL (A1, A2, B1) pour démarrer au niveau approprié.
- **Arbres d'Apprentissage** : Progression découpée en **Sections** et **Leçons** (Vocabulaire, Grammaire, Checkpoints et Bonus).
- **Variété d'Exercices** :
  - `IMAGE_SELECT` : Associer un mot à une image.
  - `TRANSLATE` : Exercices classiques de traduction écrite.
  - `LISTEN` : Transcription écrite d'un contenu audio.
  - `SPEAK` : Répétition orale et analyse de prononciation.
- **Vérification Orthographique et Phonétique Avancée** : Analyse des enregistrements audio des utilisateurs comparée à la phrase cible via un **algorithme d'alignement par programmation dynamique (Distance de Levenshtein)**. Il renvoie un score global et un retour mot-à-mot (corrects en vert, incorrects en rouge) avec des astuces personnalisées.
- **Ludification (Gamification)** :
  - **Vies (Hearts)** : Réserve de 5 cœurs. Une erreur consomme un cœur. Les cœurs se rechargent dans le temps ou s'achètent avec des gemmes.
  - **XP & Gemmes** : Récompenses d'apprentissage pour progresser et acheter des bonus.
  - **Séries (Streaks)** : Suivi de l'assiduité quotidienne avec mise à jour du compteur.
  - **Ligues (Bronze, Argent, Or...)** : Classements hebdomadaires compétitifs regroupant 30 utilisateurs selon l'XP accumulée.
- **Centre d'Entraînement (Practice Hub)** :
  - **Flashcards** : Outil de révision par répétition espacée.
  - **Sprint d'Écoute** : Séances intensives de compréhension orale.
  - **Atelier d'Élocution** : Exercices de prononciation ciblés pour parfaire son accent.
- **Console d'Administration** : Gestion des langues, ajout d'exercices, configuration des tests de placement, gestion des comptes utilisateurs et analyse d'activité.

---

## 📂 Structure du Projet

```text
noukpikplon-Al_Carino/
├── admin/                  # Dashboard d'administration React & Vite
│   ├── src/                # Code source de l'interface
│   │   ├── components/     # Composants partagés (Sidebar, ConfirmModal, MediaUpload)
│   │   ├── pages/          # Pages (Dashboard, ContentManagement, PlacementTests, Leagues)
│   │   └── data/           # Données simulées et configurations graphiques
│   └── package.json        # Dépendances Node.js du frontend
├── api/                    # API Backend FastAPI (Python)
│   ├── app/                # Code de l'application
│   │   ├── api/            # Routes API v1 (auth, users, learning, social, utils)
│   │   ├── core/           # Configuration globale, sécurité, Cloudinary, et e-mails Brevo
│   │   ├── db/             # Moteur SQLAlchemy et sessions de base de données
│   │   ├── models/         # Modèles SQLAlchemy (User, Language, Lesson, Exercise, etc.)
│   │   ├── schemas/        # Schémas Pydantic de validation des requêtes
│   │   └── services/       # Moteur audio et intégration ASR
│   ├── model/              # Cache local pour les modèles Whisper et MMS (ignoré par Git)
│   ├── requirements.txt    # Dépendances Python du backend
│   └── download_models.py  # Script de téléchargement ciblé des modèles ASR
├── lingua/                 # Application Mobile Flutter
│   ├── lib/                # Code source Dart
│   │   ├── core/           # Thème global et styles visuels
│   │   ├── screens/        # Écrans de l'application (Auth, Onboarding, Leçons, Hub, Stats)
│   │   ├── services/       # Connecteurs HTTP pour dialoguer avec l'API
│   │   └── widgets/        # Barres de navigation et éléments graphiques réutilisables
│   └── pubspec.yaml        # Fichier de configuration et dépendances Flutter
└── render.yaml             # Fichier de déploiement cloud (Render)
```

---

## 🚀 Installation et Lancement

### 1. Configuration du Backend (`api/`)

#### Prérequis
- **Python 3.11.x**
- Base de données **PostgreSQL** active (SQLite n'est pas supporté).

#### Procédure
1. Ouvrez un terminal dans le répertoire `api` et créez un environnement virtuel :
   ```bash
   cd api
   python -m venv venv
   source venv/bin/activate  # Sous Windows : venv\Scripts\activate
   ```
2. Installez les packages requis :
   ```bash
   pip install -r requirements.txt
   ```
3. Configurez vos variables d'environnement :
   Copiez `.env.example` vers un nouveau fichier `.env` et ajustez les clés de configuration :
   - `DATABASE_URL` : Chaîne de connexion PostgreSQL.
   - `SECRET_KEY` : Clé de chiffrement pour les jetons JWT.
   - `BREVO_API_KEY`, `EMAILS_FROM_EMAIL` : (Optionnel) Clés pour l'envoi de mails.
   - `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` : (Optionnel) Clés d'hébergement audio.

4. Téléchargez les modèles de reconnaissance vocale :
   Exécutez le script pour pré-charger localement Whisper et les adaptateurs Meta MMS spécifiques pour le Fon et le Yoruba (ceci évite le téléchargement des 1000+ adaptateurs de 15 Go+) :
   ```bash
   python download_models.py
   ```

5. Appliquez les migrations ou laissez l'application les créer au lancement :
   ```bash
   alembic upgrade head
   ```

6. Alimentez la base de données avec les langues et niveaux de base :
   ```bash
   python seed_languages.py
   python seed_db.py
   ```

7. Démarrez le serveur FastAPI :
   ```bash
   uvicorn app.main:app --reload
   ```
   - **Documentation interactive (Swagger UI)** : `http://127.0.0.1:8000/docs`
   - **Documentation alternative (ReDoc)** : `http://127.0.0.1:8000/redoc`

---

### 2. Configuration de l'Application Mobile (`lingua/`)

#### Prérequis
- **Flutter SDK** (supportant Dart `^3.8.1`)
- **Android SDK** (pour Android) ou **Xcode** (pour iOS - macOS requis).

#### Procédure
1. Entrez dans le dossier de l'application :
   ```bash
   cd lingua
   ```
2. Récupérez les dépendances :
   ```bash
   flutter pub get
   ```
3. Configurez l'adresse IP de votre serveur backend dans les fichiers de services comme [learning_service.dart](file:///C:/Projet/noukpikplon-Al_Carino/lingua/lib/services/learning_service.dart) et [auth_service.dart](file:///C:/Projet/noukpikplon-Al_Carino/lingua/lib/services/auth_service.dart) si vous testez en local (sinon, l'application pointe par défaut sur l'API de démonstration hébergée sur Render).
4. Lancez le projet sur un appareil ou simulateur connecté :
   ```bash
   flutter run
   ```

---

### 3. Configuration du Dashboard Admin (`admin/`)

#### Prérequis
- **Node.js** (v18+)
- **NPM** ou **Yarn**

#### Procédure
1. Allez dans le répertoire d'administration :
   ```bash
   cd admin
   ```
2. Installez les packages :
   ```bash
   npm install
   ```
3. (Facultatif) Configurez `VITE_API_URL` dans votre fichier `.env.local` si vous souhaitez utiliser une adresse API spécifique. Par défaut, le système bascule intelligemment sur `localhost:8000` si l'hôte est local, ou sur l'API en production sur Render.
4. Lancez le serveur local de développement :
   ```bash
   npm run dev
   ```
5. Accédez à l'adresse indiquée (généralement `http://localhost:3000`).

---

## ☁️ Déploiement

Le projet dispose d'une configuration prête à l'emploi pour **Render** via le fichier [render.yaml](file:///C:/Projet/noukpikplon-Al_Carino/render.yaml) situé à la racine :

- **Base de données** : Instance PostgreSQL nommée `lingua-db`.
- **Service Web API** : Déploie l'application `lingua-api` (environnement Python 3.11.8).
  - **Commande de build** : `pip install -r requirements.txt`
  - **Commande de démarrage** : `uvicorn app.main:app --host 0.0.0.0 --port $PORT`

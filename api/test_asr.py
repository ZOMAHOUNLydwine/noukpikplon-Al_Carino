import sys
import os

# Ajout du chemin racine pour les imports de l'application
script_dir = os.path.dirname(os.path.abspath(__file__))
sys.path.append(script_dir)

# Charger .env depuis le dossier racine du script pour éviter les erreurs Pydantic
env_path = os.path.join(script_dir, ".env")
if os.path.exists(env_path):
    with open(env_path, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line and not line.startswith("#") and "=" in line:
                key, val = line.split("=", 1)
                os.environ[key.strip()] = val.strip().strip('"').strip("'")

# Configuration de repli pour éviter les erreurs d'import de settings ou Cloudinary
if "CLOUDINARY_URL" not in os.environ:
    os.environ["CLOUDINARY_URL"] = "cloudinary://mock:mock@mock"


import numpy as np
import soundfile as sf
from app.services.audio import AudioASRService

def main():
    print("==================================================")
    print("[RUN] Lingua - Script de validation du moteur ASR")
    print("==================================================")
    
    # 1. Génération d'un fichier WAV de test temporaire (silence de 2 secondes à 16kHz)
    print("\n[STEP 1] Generation d'un fichier audio de test temporaire (silent WAV)...")
    temp_audio = "temp_test_silent.wav"
    silent_data = np.zeros(32000, dtype=np.float32)
    sf.write(temp_audio, silent_data, 16000)
    print("   [OK] Fichier audio temporaire genere.")

    try:
        # 2. Test du chargement et rééchantillonnage
        print("\n[STEP 2] Test de chargement et reechantillonnage...")
        audio_data = AudioASRService.load_and_resample(temp_audio)
        print(f"   [OK] Audio charge avec succes. Taille : {len(audio_data)} echantillons a 16000Hz")

        # 3. Test de la comparaison de prononciation (Alignement de Levenshtein)
        print("\n[STEP 3] Test de l'analyse de prononciation (Levenshtein)...")
        transcription = "bonjour tout le monde"
        expected = "Bonjour tout le monde"
        analysis = AudioASRService.analyze_pronunciation(transcription, expected)
        print("   [INFO] Resultats de l'analyse :")
        print(f"      - Score de precision : {analysis['score']}%")
        print(f"      - Conseil (tip) : {analysis['tip']}")
        print("      - Alignement mot-a-mot :")
        for w in analysis['words']:
            print(f"        * '{w['word']}' -> {w['status']}")

        # 4. Test du routage et de la transcription (Meta MMS avec simulation)
        print("\n[STEP 4] Test du routage vers Meta MMS (Fongbe)...")
        mms_trans = AudioASRService.transcribe(temp_audio, "fon")
        print(f"   [OK] Routage Meta MMS OK. Transcription retournee : '{mms_trans}'")
        mms_analysis = AudioASRService.analyze_pronunciation(mms_trans, "A b c d", is_fallback=(not mms_trans))
        print(f"   [INFO] Resultat analyse Fon : Score={mms_analysis['score']}%, Words={mms_analysis['words']}")

        # 5. Test du chargement et transcription via Whisper local
        print("\n[STEP 5] Test du chargement de Whisper local (large-v3-turbo)...")
        print("   [WARN] Le chargement initial du modele en INT8 sur CPU peut prendre quelques secondes...")
        whisper_trans = AudioASRService.transcribe(temp_audio, "fr")
        print(f"   [OK] Whisper ASR OK. Transcription retournee : '{whisper_trans}'")

    except Exception as e:
        print(f"\n[ERROR] Erreur rencontree lors du test : {e}")
        import traceback
        traceback.print_exc()
        
    finally:
        # Nettoyage
        if os.path.exists(temp_audio):
            os.remove(temp_audio)
            print("\n[CLEANUP] Nettoyage du fichier audio de test temporaire effectue.")
            
    print("\n==================================================")
    print("[FIN] Fin de la validation du moteur ASR !")
    print("==================================================")

if __name__ == "__main__":
    main()

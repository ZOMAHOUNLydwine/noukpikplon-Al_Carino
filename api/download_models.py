import os
import sys

# Répertoire cible pour stocker les modèles localement
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_DIR = os.path.join(BASE_DIR, "model")
WHISPER_DIR = os.path.join(MODEL_DIR, "whisper")
MMS_DIR = os.path.join(MODEL_DIR, "mms")

def create_directories():
    print("📁 Création des répertoires pour les modèles...")
    os.makedirs(WHISPER_DIR, exist_ok=True)
    os.makedirs(MMS_DIR, exist_ok=True)
    print(f"   - Whisper : {WHISPER_DIR}")
    print(f"   - Meta MMS : {MMS_DIR}\n")

def download_whisper():
    print("🎙️ Téléchargement du modèle Whisper Large V3 Turbo...")
    try:
        from huggingface_hub import snapshot_download
        from faster_whisper import WhisperModel
        
        print("   -> Téléchargement en cours avec barre de progression en temps réel...")
        # On utilise le dépôt de conversion CTranslate2 de référence pour large-v3-turbo
        snapshot_download(
            repo_id="deepdml/faster-whisper-large-v3-turbo-ct2",
            local_dir=WHISPER_DIR
        )
        print(f"\n✅ Whisper téléchargé avec succès dans : {WHISPER_DIR}\n")
        
        # Test de chargement rapide du modèle téléchargé
        print("🧪 Test de chargement de Whisper local...")
        model = WhisperModel(WHISPER_DIR, device="cpu", compute_type="int8")
        print("✅ Whisper chargé avec succès sur CPU en INT8 !\n")
        
    except ImportError:
        print("❌ Erreur : 'huggingface_hub' ou 'faster-whisper' n'est pas installé dans votre environnement Python.")
        print("💡 Veuillez exécuter : pip install huggingface_hub faster-whisper tqdm\n")
    except Exception as e:
        print(f"❌ Erreur lors du téléchargement de Whisper : {e}\n")

def download_mms():
    print("🌍 Téléchargement du modèle Meta MMS (Massively Multilingual Speech) pour les langues africaines...")
    try:
        from huggingface_hub import snapshot_download, hf_hub_download
        from transformers import Wav2Vec2ForCTC, AutoProcessor

        print("   -> Téléchargement du modèle de base MMS (sans les 1000+ adaptateurs)...")
        # On ignore tous les fichiers d'adaptateurs par défaut pour économiser plus de 15 Go d'espace disque !
        snapshot_download(
            repo_id="facebook/mms-1b-all",
            local_dir=MMS_DIR,
            ignore_patterns=["adapter.*"]
        )
        print("✅ Modèle de base Meta MMS téléchargé avec succès !")
        
        # Téléchargement exclusif des adaptateurs pour le Fon (fon) et le Yoruba (yor)
        print("\n🌍 Téléchargement ciblé des adaptateurs pour les langues africaines...")
        target_langs = ["fon", "yor"]
        for lang in target_langs:
            print(f"   -> Téléchargement de l'adaptateur pour : {lang.upper()}")
            try:
                hf_hub_download(
                    repo_id="facebook/mms-1b-all",
                    filename=f"adapter.{lang}.safetensors",
                    local_dir=MMS_DIR
                )
                print(f"      ✅ Adaptateur {lang.upper()} (.safetensors) téléchargé !")
            except Exception:
                try:
                    hf_hub_download(
                        repo_id="facebook/mms-1b-all",
                        filename=f"adapter.{lang}.bin",
                        local_dir=MMS_DIR
                    )
                    print(f"      ✅ Adaptateur {lang.upper()} (.bin) téléchargé !")
                except Exception as e:
                    print(f"      ⚠️ Adaptateur {lang.upper()} introuvable sur le hub : {e}")
        
        # Test de chargement local
        print("\n🧪 Test de chargement de Meta MMS local...")
        test_processor = AutoProcessor.from_pretrained(MMS_DIR)
        test_model = Wav2Vec2ForCTC.from_pretrained(MMS_DIR)
        print("✅ Meta MMS chargé localement avec succès !\n")
        
    except ImportError:
        print("❌ Erreur : 'transformers', 'torch' ou 'huggingface_hub' n'est pas installé dans votre environnement Python.")
        print("💡 Veuillez exécuter : pip install transformers torch huggingface_hub tqdm\n")
    except Exception as e:
        print(f"❌ Erreur lors du téléchargement de Meta MMS : {e}\n")

if __name__ == "__main__":
    print("==================================================")
    print("🚀 Lingua - Script de téléchargement des modèles ASR")
    print("==================================================")
    
    create_directories()
    download_whisper()
    download_mms()
    
    print("🎉 Tous les modèles sont prêts pour une utilisation locale et offline !")
    print("==================================================")

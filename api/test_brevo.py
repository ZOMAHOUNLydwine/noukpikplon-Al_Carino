import os
import sys

# Ajouter le répertoire courant au PYTHONPATH pour pouvoir importer 'app'
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from app.core.email import send_email

if __name__ == "__main__":
    email_to = "dalinigba@gmail.com"
    subject = "Nouveau test d'intégration Brevo API"
    body = "test"
    
    print(f"Envoi d'un email de test à {email_to}...")
    send_email(email_to, subject, body)
    print("Script terminé.")

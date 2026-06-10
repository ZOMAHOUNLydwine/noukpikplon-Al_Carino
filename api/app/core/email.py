import requests
from app.core.config import settings

def send_email(email_to: str, subject: str, body: str):
    """Envoie un email via l'API Brevo."""
    api_key = getattr(settings, "BREVO_API_KEY", None)

    if not api_key:
        print(f"DEBUG: Email non envoyé à {email_to} (Clé API Brevo non configurée)")
        print(f"Sujet: {subject}")
        print(f"Corps: {body}")
        return

    from_email = getattr(settings, "EMAILS_FROM_EMAIL", "contact@lingua.com")

    url = "https://api.brevo.com/v3/smtp/email"
    headers = {
        "accept": "application/json",
        "api-key": api_key,
        "content-type": "application/json"
    }
    
    payload = {
        "sender": {"email": from_email, "name": "Lingua"},
        "to": [{"email": email_to}],
        "subject": subject,
        "textContent": body
    }

    try:
        response = requests.post(url, json=payload, headers=headers)
        response.raise_for_status()
        print(f"Email envoyé avec succès à {email_to}")
    except requests.exceptions.RequestException as e:
        print(f"Erreur lors de l'envoi de l'email: {e}")
        if e.response is not None:
            print(f"Détails de l'erreur: {e.response.text}")

def send_otp_email(email_to: str, otp_code: str):
    subject = "Votre code de vérification Lingua"
    body = f"Bonjour,\n\nVotre code de vérification est : {otp_code}\n\nCe code expirera dans 10 minutes.\n\nL'équipe Lingua"
    send_email(email_to, subject, body)

def send_reset_password_email(email_to: str, otp_code: str):
    subject = "Réinitialisation de votre mot de passe Lingua"
    body = f"Bonjour,\n\nVous avez demandé la réinitialisation de votre mot de passe. Utilisez le code suivant : {otp_code}\n\nL'équipe Lingua"
    send_email(email_to, subject, body)

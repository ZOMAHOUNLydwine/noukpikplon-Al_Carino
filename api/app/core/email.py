import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from app.core.config import settings

def send_email(email_to: str, subject: str, body: str):
    """Envoie un email via SMTP."""
    # Ces variables doivent être définies dans le fichier .env
    smtp_host = getattr(settings, "SMTP_HOST", "smtp.gmail.com")
    smtp_port = getattr(settings, "SMTP_PORT", 587)
    smtp_user = getattr(settings, "SMTP_USER", None)
    smtp_pass = getattr(settings, "SMTP_PASS", None)

    if not smtp_user or not smtp_pass:
        print(f"DEBUG: Email non envoyé à {email_to} (SMTP non configuré)")
        print(f"Sujet: {subject}")
        print(f"Corps: {body}")
        return

    from_email = getattr(settings, "EMAILS_FROM_EMAIL", smtp_user)

    message = MIMEMultipart()
    message["From"] = from_email
    message["To"] = email_to
    message["Subject"] = subject
    message.attach(MIMEText(body, "plain"))

    try:
        if smtp_port == 465:
            with smtplib.SMTP_SSL(smtp_host, smtp_port) as server:
                server.login(smtp_user, smtp_pass)
                server.send_message(message)
        else:
            with smtplib.SMTP(smtp_host, smtp_port) as server:
                server.starttls()
                server.login(smtp_user, smtp_pass)
                server.send_message(message)
    except Exception as e:
        print(f"Erreur lors de l'envoi de l'email: {e}")

def send_otp_email(email_to: str, otp_code: str):
    subject = "Votre code de vérification Lingua"
    body = f"Bonjour,\n\nVotre code de vérification est : {otp_code}\n\nCe code expirera dans 10 minutes.\n\nL'équipe Lingua"
    send_email(email_to, subject, body)

def send_reset_password_email(email_to: str, otp_code: str):
    subject = "Réinitialisation de votre mot de passe Lingua"
    body = f"Bonjour,\n\nVous avez demandé la réinitialisation de votre mot de passe. Utilisez le code suivant : {otp_code}\n\nL'équipe Lingua"
    send_email(email_to, subject, body)

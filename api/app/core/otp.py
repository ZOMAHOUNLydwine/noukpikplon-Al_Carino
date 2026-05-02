import random
import string

def generate_otp(length: int = 6) -> str:
    """Génère un code OTP numérique de la longueur spécifiée."""
    return ''.join(random.choices(string.digits, k=length))

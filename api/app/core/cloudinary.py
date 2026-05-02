import time
import cloudinary
import cloudinary.utils
from app.core.config import settings

cloudinary.config(
    cloud_name=settings.CLOUDINARY_CLOUD_NAME,
    api_key=settings.CLOUDINARY_API_KEY,
    api_secret=settings.CLOUDINARY_API_SECRET
)

def get_cloudinary_signature(params: dict):
    """Génère une signature signée pour Cloudinary."""
    timestamp = int(time.time())
    params_to_sign = params.copy()
    params_to_sign["timestamp"] = timestamp
    
    signature = cloudinary.utils.api_sign_request(
        params_to_sign, 
        settings.CLOUDINARY_API_SECRET
    )
    
    return {
        "signature": signature,
        "timestamp": timestamp,
        "api_key": settings.CLOUDINARY_API_KEY,
        "cloud_name": settings.CLOUDINARY_CLOUD_NAME
    }

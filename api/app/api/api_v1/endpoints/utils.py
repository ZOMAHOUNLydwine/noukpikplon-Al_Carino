from fastapi import APIRouter, UploadFile, File, HTTPException
import cloudinary.uploader
from app.core.config import settings

router = APIRouter()

@router.post("/upload")
async def upload_file(file: UploadFile = File(...)):
    if not (file.content_type.startswith("image/") or file.content_type.startswith("audio/")):
        raise HTTPException(status_code=400, detail="File must be an image or audio")
    
    try:
        # Upload directly to cloudinary
        result = cloudinary.uploader.upload(
            file.file,
            folder="withlingua/admin",
            resource_type="auto"
        )
        return {"url": result.get("url")}
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Upload failed: {str(e)}")

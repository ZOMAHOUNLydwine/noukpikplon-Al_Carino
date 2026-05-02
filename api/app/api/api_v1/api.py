from fastapi import APIRouter
from app.api.api_v1.endpoints import auth, users, learning, utils, social

api_router = APIRouter()
api_router.include_router(auth.router, prefix="/auth", tags=["login"])
api_router.include_router(users.router, prefix="/users", tags=["users"])
api_router.include_router(learning.router, prefix="/learning", tags=["learning"])
api_router.include_router(social.router, prefix="/social", tags=["social"])
api_router.include_router(utils.router, prefix="/utils", tags=["utils"])

from typing import Annotated

from fastapi import APIRouter, Depends, status
from fastapi.security import OAuth2PasswordRequestForm

from app.api.deps import DbSession
from app.schemas.auth import LoginIn, TokenOut
from app.schemas.user import UserCreate, UserOut
from app.services.auth import AuthService

from .users import to_user_out

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/register", response_model=UserOut, status_code=status.HTTP_201_CREATED)
def register(data: UserCreate, db: DbSession):
    return to_user_out(AuthService(db).register(data))


@router.post("/login", response_model=TokenOut)
def login(data: LoginIn, db: DbSession):
    return TokenOut(access_token=AuthService(db).login(data.email, data.password))


@router.post(
    "/token",
    response_model=TokenOut,
    include_in_schema=True,
    summary="OAuth2 form login (used by the Swagger 'Authorize' button)",
)
def token(form: Annotated[OAuth2PasswordRequestForm, Depends()], db: DbSession):
    return TokenOut(access_token=AuthService(db).login(form.username, form.password))

from datetime import UTC, datetime

from fastapi import APIRouter

from app.api.deps import CurrentUser, DbSession
from app.models import User
from app.repositories.users import UserRepository
from app.schemas.user import UserOut, UserUpdate
from app.services.clinical import age_on, pregnancy_week

router = APIRouter(prefix="/users", tags=["users"])


def to_user_out(user: User) -> UserOut:
    today = datetime.now(UTC).date()
    return UserOut(
        id=user.id,
        full_name=user.full_name,
        email=user.email,
        birth_date=user.birth_date,
        pregnancy_start=user.pregnancy_start,
        role=user.role,
        created_at=user.created_at,
        age=age_on(user.birth_date, today),
        pregnancy_week=pregnancy_week(user.pregnancy_start, today),
    )


@router.get("/me", response_model=UserOut)
def me(user: CurrentUser):
    return to_user_out(user)


@router.put("/me", response_model=UserOut)
def update_me(data: UserUpdate, user: CurrentUser, db: DbSession):
    for field, value in data.model_dump(exclude_unset=True).items():
        if field == "full_name" and value is None:
            continue
        if field == "birth_date" and value is None:
            continue
        setattr(user, field, value)
    return to_user_out(UserRepository(db).save(user))

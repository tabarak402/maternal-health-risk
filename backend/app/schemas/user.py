from datetime import date, datetime

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator


def _check_birth(v: date) -> date:
    today = date.today()
    age = today.year - v.year
    if not 12 <= age <= 60:
        raise ValueError("age must be between 12 and 60")
    return v


def _check_pregnancy(v: date | None) -> date | None:
    if v is not None:
        days = (date.today() - v).days
        if not 0 <= days <= 45 * 7:
            raise ValueError("pregnancy start must be within the last 45 weeks")
    return v


class UserCreate(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    birth_date: date
    pregnancy_start: date | None = None

    _birth = field_validator("birth_date")(_check_birth)
    _preg = field_validator("pregnancy_start")(_check_pregnancy)


class UserUpdate(BaseModel):
    full_name: str | None = Field(default=None, min_length=2, max_length=100)
    birth_date: date | None = None
    pregnancy_start: date | None = None

    @field_validator("birth_date")
    @classmethod
    def _b(cls, v):
        return None if v is None else _check_birth(v)

    _preg = field_validator("pregnancy_start")(_check_pregnancy)


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    full_name: str
    email: EmailStr
    birth_date: date
    pregnancy_start: date | None
    role: str
    created_at: datetime
    age: int
    pregnancy_week: int | None

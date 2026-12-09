from pydantic import BaseModel


class ModelInfo(BaseModel):
    name: str
    display_name: str
    version: str
    trained_at: str
    is_active: bool
    test_metrics: dict
    cv_metrics: dict

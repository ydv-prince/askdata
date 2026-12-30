from pydantic import BaseModel, Field


class CategoryReturnRate(BaseModel):
    category: str
    returned_items: int = Field(ge=0)
    total_items: int = Field(ge=0)
    return_rate_pct: float = Field(ge=0, le=100)
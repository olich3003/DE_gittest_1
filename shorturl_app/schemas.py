from pydantic import BaseModel
from datetime import datetime

class ShortenRequest(BaseModel):
    url: str

class ShortenResponse(BaseModel):
    short_id: str
    short_url: str
    full_url: str

class URLStatsResponse(BaseModel):
    short_id: str
    full_url: str
    created_at: datetime
    click_count: int

class URLInfo(BaseModel):
    id: int
    short_id: str
    full_url: str
    created_at: datetime
    click_count: int

    class Config:
        from_attributes = True


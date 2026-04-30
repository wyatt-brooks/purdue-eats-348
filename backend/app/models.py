from pydantic import BaseModel, Field
from typing import Optional
from datetime import date, datetime

class CategoryOut(BaseModel):
    id: int
    name: str

class VenueIn(BaseModel):
    name: str
    address: str
    category_id: int
    phone: Optional[str] = None
    website: Optional[str] = None

class VenueOut(BaseModel):
    id: int
    name: str
    address: str
    category_id: int
    category_name: str
    phone: Optional[str] = None
    website: Optional[str] = None
    created_at: datetime

class ReviewIn(BaseModel):
    venue_id: int
    reviewer_name: str
    rating: int = Field(ge=1, le=5)
    body: Optional[str] = None
    visited_on: Optional[date] = None

class ReviewOut(BaseModel):
    id: int
    venue_id: int
    venue_name: str
    reviewer_name: str
    rating: int
    body: Optional[str] = None
    visited_on: Optional[date] = None
    created_at: datetime

class ReviewReport(BaseModel):
    reviews: list[ReviewOut]
    count: int
    avg_rating: Optional[float] = None
    min_rating: Optional[int] = None
    max_rating: Optional[int] = None

from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.database import get_pool
from app.routers import categories, venues, reviews

@asynccontextmanager
async def lifespan(app: FastAPI):
    get_pool() 
    yield

app = FastAPI(title="Purdue Eats API", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(categories.router, prefix="/categories", tags=["categories"])
app.include_router(venues.router, prefix="/venues", tags=["venues"])
app.include_router(reviews.router, prefix="/reviews", tags=["reviews"])

@app.get("/health")
def health():
    return {"ok": True}

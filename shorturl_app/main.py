from fastapi import FastAPI, Depends, HTTPException
from fastapi.responses import RedirectResponse
from sqlalchemy.orm import Session
from typing import List
from urllib.parse import urlparse
from database import init_db, get_db, ShortURL
from schemas import ShortenRequest, ShortenResponse, URLStatsResponse, URLInfo
from utils import generate_unique_short_id

app = FastAPI()
BASE_URL = "http://localhost:8001"

@app.on_event("startup")
def startup():
    init_db()

@app.get("/")
def root():
    return {"message": "ShortURL Service API"}

@app.post("/shorten", response_model=ShortenResponse, status_code=201)
def shorten_url(request: ShortenRequest, db: Session = Depends(get_db)):
    full_url = request.url.strip()
    if not full_url.startswith(("http://", "https://")):
        full_url = "https://" + full_url
    
    parsed = urlparse(full_url)
    if not parsed.netloc:
        raise HTTPException(status_code=400, detail="Invalid URL")
    
    existing = db.query(ShortURL).filter(ShortURL.full_url == full_url).first()
    if existing:
        return ShortenResponse(
            short_id=existing.short_id,
            short_url=f"{BASE_URL}/{existing.short_id}",
            full_url=existing.full_url
        )
    
    short_id = generate_unique_short_id(full_url, db)
    db_url = ShortURL(short_id=short_id, full_url=full_url)
    db.add(db_url)
    db.commit()
    db.refresh(db_url)
    
    return ShortenResponse(
        short_id=short_id,
        short_url=f"{BASE_URL}/{short_id}",
        full_url=full_url
    )

@app.get("/{short_id}")
def redirect_url(short_id: str, db: Session = Depends(get_db)):
    db_url = db.query(ShortURL).filter(ShortURL.short_id == short_id).first()
    if not db_url:
        raise HTTPException(status_code=404, detail="Short URL not found")
    db_url.click_count += 1
    db.commit()
    return RedirectResponse(url=db_url.full_url, status_code=307)

@app.get("/stats/{short_id}", response_model=URLStatsResponse)
def get_stats(short_id: str, db: Session = Depends(get_db)):
    db_url = db.query(ShortURL).filter(ShortURL.short_id == short_id).first()
    if not db_url:
        raise HTTPException(status_code=404, detail="Short URL not found")
    return URLStatsResponse(
        short_id=db_url.short_id,
        full_url=db_url.full_url,
        created_at=db_url.created_at,
        click_count=db_url.click_count
    )

@app.get("/all", response_model=List[URLInfo])
def get_all_urls(db: Session = Depends(get_db)):
    return db.query(ShortURL).order_by(ShortURL.created_at.desc()).all()


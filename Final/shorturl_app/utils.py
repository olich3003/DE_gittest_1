import hashlib
import string
import random

def generate_short_id(url: str, length: int = 6) -> str:
    url_hash = hashlib.md5(url.encode()).hexdigest()[:8]
    random_chars = ''.join(random.choices(string.ascii_letters + string.digits, k=length))
    combined = (url_hash + random_chars)[:length]
    return combined

def generate_unique_short_id(url: str, db, length: int = 6) -> str:
    from database import ShortURL
    existing = db.query(ShortURL).filter(ShortURL.full_url == url).first()
    if existing:
        return existing.short_id
    
    for _ in range(10):
        short_id = generate_short_id(url, length)
        existing = db.query(ShortURL).filter(ShortURL.short_id == short_id).first()
        if not existing:
            return short_id
    return generate_short_id(url, length + 2)


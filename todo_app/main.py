from fastapi import FastAPI, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import List, Optional
from database import init_db, get_db, TodoItem
from schemas import TodoItemCreate, TodoItemUpdate, TodoItemResponse, StatsResponse
from datetime import datetime

app = FastAPI()

@app.on_event("startup")
def startup():
    init_db()

@app.get("/")
def root():
    return {"message": "TODO Service API"}

@app.post("/items", response_model=TodoItemResponse, status_code=201)
def create_item(item: TodoItemCreate, db: Session = Depends(get_db)):
    db_item = TodoItem(
        title=item.title,
        description=item.description,
        completed=item.completed
    )
    db.add(db_item)
    db.commit()
    db.refresh(db_item)
    return db_item

@app.get("/items", response_model=List[TodoItemResponse])
def get_items(completed: Optional[bool] = Query(None), db: Session = Depends(get_db)):
    query = db.query(TodoItem)
    if completed is not None:
        query = query.filter(TodoItem.completed == completed)
    return query.all()

@app.get("/items/{item_id}", response_model=TodoItemResponse)
def get_item(item_id: int, db: Session = Depends(get_db)):
    item = db.query(TodoItem).filter(TodoItem.id == item_id).first()
    if not item:
        raise HTTPException(status_code=404, detail="Item not found")
    return item

@app.put("/items/{item_id}", response_model=TodoItemResponse)
def update_item(item_id: int, item_update: TodoItemUpdate, db: Session = Depends(get_db)):
    db_item = db.query(TodoItem).filter(TodoItem.id == item_id).first()
    if not db_item:
        raise HTTPException(status_code=404, detail="Item not found")
    
    if item_update.title is not None:
        db_item.title = item_update.title
    if item_update.description is not None:
        db_item.description = item_update.description
    if item_update.completed is not None:
        db_item.completed = item_update.completed
    
    db_item.updated_at = datetime.utcnow()
    db.commit()
    db.refresh(db_item)
    return db_item

@app.delete("/items/{item_id}", status_code=204)
def delete_item(item_id: int, db: Session = Depends(get_db)):
    db_item = db.query(TodoItem).filter(TodoItem.id == item_id).first()
    if not db_item:
        raise HTTPException(status_code=404, detail="Item not found")
    db.delete(db_item)
    db.commit()
    return None

@app.get("/items/stats", response_model=StatsResponse)
def get_stats(db: Session = Depends(get_db)):
    total = db.query(TodoItem).count()
    completed = db.query(TodoItem).filter(TodoItem.completed == True).count()
    pending = total - completed
    return StatsResponse(total=total, completed=completed, pending=pending)


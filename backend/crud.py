from sqlalchemy.orm import Session
from . import models, schemas
from .auth import get_password_hash

def get_user_by_email(db: Session, email: str):
    return db.query(models.User).filter(models.User.email == email).first()

def create_user(db: Session, user: schemas.UserCreate):
    hashed_password = get_password_hash(user.password)
    db_user = models.User(email=user.email, name=user.name, hashed_password=hashed_password)
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user


def create_bill(db: Session, raw_text: str, total_amount: float = None, tax: float = None, other_charges: float = None):
    db_bill = models.Bill(
        raw_text=raw_text,
        total_amount=total_amount,
        tax=tax,
        other_charges=other_charges
    )
    db.add(db_bill)
    db.commit()
    db.refresh(db_bill)
    return db_bill

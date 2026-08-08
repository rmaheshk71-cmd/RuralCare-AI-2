from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import List, Optional

from app.database.session import get_db
from app.models.models import Patient, User
from app.schemas.schemas import PatientCreate, PatientResponse
from app.routers.auth import get_current_user

router = APIRouter(prefix="/patients", tags=["patients"])

@router.post("/", response_model=PatientResponse)
def create_patient(
    patient_data: PatientCreate, 
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # Check if patient with same phone exists
    existing = db.query(Patient).filter(Patient.phone == patient_data.phone).first()
    if existing:
         raise HTTPException(status_code=400, detail="Patient with this phone number already registered")

    new_patient = Patient(
        name=patient_data.name,
        age=patient_data.age,
        gender=patient_data.gender,
        phone=patient_data.phone,
        village=patient_data.village,
        blood_group=patient_data.blood_group,
        weight=patient_data.weight,
        height=patient_data.height,
        medical_history=patient_data.medical_history,
        allergies=patient_data.allergies
    )
    db.add(new_patient)
    db.commit()
    db.refresh(new_patient)
    return new_patient

@router.get("/", response_model=List[PatientResponse])
def get_patients(
    search: Optional[str] = Query(None, description="Search by name or village"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    query = db.query(Patient)
    if search:
        query = query.filter(
            (Patient.name.ilike(f"%{search}%")) | 
            (Patient.village.ilike(f"%{search}%"))
        )
    return query.order_by(Patient.name.asc()).all()

@router.get("/{patient_id}", response_model=PatientResponse)
def get_patient(
    patient_id: int, 
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    patient = db.query(Patient).filter(Patient.id == patient_id).first()
    if not patient:
        raise HTTPException(status_code=404, detail="Patient not found")
    return patient

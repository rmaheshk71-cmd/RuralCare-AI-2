from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List, Optional
import json

from app.database.session import get_db
from app.models.models import TriageRecord, Patient, User
from app.schemas.schemas import TriageRecordCreate, TriageRecordResponse
from app.services.gemini_service import GeminiService
from app.routers.auth import get_current_user

router = APIRouter(prefix="/triage", tags=["triage"])

@router.post("/", response_model=TriageRecordResponse)
def create_triage_record(
    record_data: TriageRecordCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # Verify patient exists
    patient = db.query(Patient).filter(Patient.id == record_data.patient_id).first()
    if not patient:
        raise HTTPException(status_code=404, detail="Patient not found")

    # Run AI Analysis using Gemini
    ai_result = GeminiService.analyze_triage(
        symptoms=record_data.symptoms,
        temp=record_data.temperature,
        hr=record_data.heart_rate,
        bp=record_data.blood_pressure,
        o2=record_data.oxygen_level,
        is_pregnant=record_data.is_pregnant,
        history=patient.medical_history or "",
        medicines=record_data.current_medicines or "",
        api_key_override=record_data.api_key_override
    )

    # Save to SQLite DB
    new_record = TriageRecord(
        patient_id=record_data.patient_id,
        symptoms=json.dumps(record_data.symptoms),
        temperature=record_data.temperature,
        heart_rate=record_data.heart_rate,
        blood_pressure=record_data.blood_pressure,
        oxygen_level=record_data.oxygen_level,
        is_pregnant=record_data.is_pregnant,
        current_medicines=record_data.current_medicines,
        risk_level=ai_result.get("risk_level", "LOW"),
        disease_prediction=ai_result.get("disease_prediction", "Undetermined"),
        confidence=ai_result.get("confidence", 0.70),
        first_aid=ai_result.get("first_aid", "General rest"),
        recommended_tests=ai_result.get("recommended_tests", "None"),
        referral_required=ai_result.get("referral_required", False),
        explanation=ai_result.get("explanation", "")
    )

    db.add(new_record)
    db.commit()
    db.refresh(new_record)
    return new_record

@router.get("/patient/{patient_id}", response_model=List[TriageRecordResponse])
def get_patient_triage_history(
    patient_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    records = db.query(TriageRecord).filter(TriageRecord.patient_id == patient_id).order_by(TriageRecord.created_at.desc()).all()
    return records

@router.get("/statistics")
def get_dashboard_statistics(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """
    Returns aggregation stats for the Doctor Dashboard:
    - Total Patients registered
    - Count of Patient triage risk levels (LOW, MEDIUM, HIGH, CRITICAL)
    - Total Referrals
    - Recent triage reports
    """
    total_patients = db.query(Patient).count()
    
    # Risk distribution
    risk_counts = db.query(
        TriageRecord.risk_level, 
        func.count(TriageRecord.id)
    ).group_by(TriageRecord.risk_level).all()
    
    risk_dict = {"LOW": 0, "MEDIUM": 0, "HIGH": 0, "CRITICAL": 0}
    for risk, count in risk_counts:
        if risk in risk_dict:
            risk_dict[risk] = count

    # Referrals
    total_referrals = db.query(TriageRecord).filter(TriageRecord.referral_required == True).count()
    
    # High Risk Patients (HIGH or CRITICAL)
    high_risk_patients = db.query(TriageRecord).filter(
        TriageRecord.risk_level.in_(["HIGH", "CRITICAL"])
    ).count()

    # Recent list
    recent_records = db.query(TriageRecord).order_by(TriageRecord.created_at.desc()).limit(10).all()
    recent_list = []
    for r in recent_records:
        p = db.query(Patient).filter(Patient.id == r.patient_id).first()
        recent_list.append({
            "id": r.id,
            "patient_name": p.name if p else "Unknown",
            "risk_level": r.risk_level,
            "disease_prediction": r.disease_prediction,
            "referral_required": r.referral_required,
            "created_at": r.created_at.isoformat()
        })

    return {
        "total_patients": total_patients,
        "risk_distribution": risk_dict,
        "total_referrals": total_referrals,
        "high_risk_patients": high_risk_patients,
        "recent_triages": recent_list
    }

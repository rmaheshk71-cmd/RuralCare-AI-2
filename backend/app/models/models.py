from sqlalchemy import Column, Integer, String, Float, Boolean, ForeignKey, DateTime
from sqlalchemy.orm import relationship
import datetime
from app.database.session import Base

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True, index=True, nullable=False)
    password_hash = Column(String, nullable=False)
    role = Column(String, default="health_worker") # doctor or health_worker

class Patient(Base):
    __tablename__ = "patients"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True, nullable=False)
    age = Column(Integer, nullable=False)
    gender = Column(String, nullable=False)
    phone = Column(String, nullable=False)
    village = Column(String, nullable=False)
    blood_group = Column(String, nullable=True)
    weight = Column(Float, nullable=True)
    height = Column(Float, nullable=True)
    medical_history = Column(String, nullable=True)
    allergies = Column(String, nullable=True)
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

    triage_records = relationship("TriageRecord", back_populates="patient", cascade="all, delete-orphan")

class TriageRecord(Base):
    __tablename__ = "triage_records"

    id = Column(Integer, primary_key=True, index=True)
    patient_id = Column(Integer, ForeignKey("patients.id"), nullable=False)
    symptoms = Column(String, nullable=False) # JSON-serialized list of symptoms
    temperature = Column(Float, nullable=False)
    heart_rate = Column(Integer, nullable=False)
    blood_pressure = Column(String, nullable=False)
    oxygen_level = Column(Integer, nullable=False)
    is_pregnant = Column(Boolean, default=False)
    current_medicines = Column(String, nullable=True)
    
    # AI response columns
    risk_level = Column(String, nullable=False) # LOW, MEDIUM, HIGH, CRITICAL
    disease_prediction = Column(String, nullable=False)
    confidence = Column(Float, nullable=False)
    first_aid = Column(String, nullable=True)
    recommended_tests = Column(String, nullable=True)
    referral_required = Column(Boolean, default=False)
    explanation = Column(String, nullable=True)
    
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

    patient = relationship("Patient", back_populates="triage_records")

class Hospital(Base):
    __tablename__ = "hospitals"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True, nullable=False)
    latitude = Column(Float, nullable=False)
    longitude = Column(Float, nullable=False)
    contact_number = Column(String, nullable=False)
    facilities = Column(String, nullable=False) # JSON string of facilities
    total_beds = Column(Integer, default=0)
    available_beds = Column(Integer, default=0)

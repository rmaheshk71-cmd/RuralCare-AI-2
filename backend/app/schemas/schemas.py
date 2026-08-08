from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime

# Token Schemas
class Token(BaseModel):
    access_token: str
    token_type: str
    role: str

class TokenData(BaseModel):
    username: Optional[str] = None
    role: Optional[str] = None

# User Schemas
class UserBase(BaseModel):
    username: str

class UserCreate(UserBase):
    password: str
    role: Optional[str] = "health_worker" # doctor or health_worker

class UserLogin(UserBase):
    password: str

class UserResponse(UserBase):
    id: int
    role: str

    class Config:
        from_attributes = True

# Patient Schemas
class PatientBase(BaseModel):
    name: str
    age: int
    gender: str
    phone: str
    village: str
    blood_group: Optional[str] = None
    weight: Optional[float] = None
    height: Optional[float] = None
    medical_history: Optional[str] = None
    allergies: Optional[str] = None

class PatientCreate(PatientBase):
    pass

class PatientResponse(PatientBase):
    id: int
    created_at: datetime

    class Config:
        from_attributes = True

# Triage Schemas
class TriageRecordBase(BaseModel):
    symptoms: List[str]
    temperature: float
    heart_rate: int
    blood_pressure: str
    oxygen_level: int
    is_pregnant: Optional[bool] = False
    current_medicines: Optional[str] = None

class TriageRecordCreate(TriageRecordBase):
    patient_id: int
    api_key_override: Optional[str] = None

class TriageRecordResponse(BaseModel):
    id: int
    patient_id: int
    symptoms: str # returns raw JSON string or we convert in endpoint
    temperature: float
    heart_rate: int
    blood_pressure: str
    oxygen_level: int
    is_pregnant: bool
    current_medicines: Optional[str] = None
    risk_level: str
    disease_prediction: str
    confidence: float
    first_aid: Optional[str] = None
    recommended_tests: Optional[str] = None
    referral_required: bool
    explanation: Optional[str] = None
    created_at: datetime

    class Config:
        from_attributes = True

# Hospital Schemas
class HospitalBase(BaseModel):
    name: str
    latitude: float
    longitude: float
    contact_number: str
    facilities: str # List as JSON string
    total_beds: int
    available_beds: int

class HospitalResponse(HospitalBase):
    id: int

    class Config:
        from_attributes = True

class HospitalDistanceResponse(HospitalResponse):
    distance: float  # in kilometers
    travel_time: str # approximated

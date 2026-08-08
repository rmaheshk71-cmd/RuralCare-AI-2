from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker
from sqlalchemy.orm import Session
import os

DATABASE_URL = "sqlite:///./ruralcare.db"

engine = create_engine(
    DATABASE_URL, connect_args={"check_same_thread": False}
)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

def seed_db(db: Session):
    from app.models.models import User, Hospital, Patient
    from passlib.context import CryptContext

    pwd_context = CryptContext(schemes=["pbkdf2_sha256"], deprecated="auto")

    # Check if we already have users (don't reseed if populated)
    if db.query(User).first():
        return

    # Create dummy users
    hashed_doc = pwd_context.hash("password123")
    hashed_hw = pwd_context.hash("password123")
    hashed_pat = pwd_context.hash("password123")

    doctor = User(username="doctor1", password_hash=hashed_doc, role="doctor")
    worker = User(username="worker1", password_hash=hashed_hw, role="health_worker")
    patient = User(username="patient1", password_hash=hashed_pat, role="patient")
    
    db.add(doctor)
    db.add(worker)
    db.add(patient)

    # Seed dummy hospitals
    hospitals = [
        Hospital(
            name="Chaka Community Health Centre",
            latitude=25.3789,
            longitude=81.8321,
            contact_number="+91 98765 43210",
            facilities='["General Medicine", "Pediatrics", "Basic Emergency", "Maternity Lab"]',
            total_beds=30,
            available_beds=12
        ),
        Hospital(
            name="Naini District Hospital",
            latitude=25.4012,
            longitude=81.8590,
            contact_number="+91 98765 43211",
            facilities='["General Medicine", "Surgery", "ICU", "X-Ray", "Emergency Trauma"]',
            total_beds=100,
            available_beds=24
        ),
        Hospital(
            name="Prayagraj Super Specialty Referral Hospital",
            latitude=25.4484,
            longitude=81.8400,
            contact_number="+91 98765 43212",
            facilities='["Cardiology", "Neurology", "Advanced ICU", "Full Surgical Suites", "24/7 Emergency"]',
            total_beds=250,
            available_beds=45
        ),
        Hospital(
            name="Jasra Rural Health Clinic",
            latitude=25.2810,
            longitude=81.7650,
            contact_number="+91 98765 43213",
            facilities='["Outpatient Care", "Immunization", "First Aid", "Primary Pharmacy"]',
            total_beds=10,
            available_beds=3
        )
    ]
    for h in hospitals:
        db.add(h)

    # Seed dummy patients
    patients = [
        Patient(
            name="Ramesh Kumar",
            age=45,
            gender="Male",
            phone="9876500001",
            village="Dandi Village",
            blood_group="O+",
            weight=68.5,
            height=170.0,
            medical_history="Mild hypertension, occasional acid reflux",
            allergies="Penicillin"
        ),
        Patient(
            name="Sita Devi",
            age=28,
            gender="Female",
            phone="9876500002",
            village="Jasra Basti",
            blood_group="B+",
            weight=54.2,
            height=158.0,
            medical_history="Asthma, currently pregnant (2nd trimester)",
            allergies="Sulfa drugs"
        ),
        Patient(
            name="Amit Patel",
            age=62,
            gender="Male",
            phone="9876500003",
            village="Mangarh Village",
            blood_group="A-",
            weight=72.0,
            height=165.5,
            medical_history="Type 2 Diabetes, osteoarthritis",
            allergies="None"
        ),
        Patient(
            name="Kiran Singh",
            age=34,
            gender="Female",
            phone="9876500004",
            village="Naini Rural",
            blood_group="AB+",
            weight=59.0,
            height=160.0,
            medical_history="None",
            allergies="Dust, Pollen"
        )
    ]
    for p in patients:
        db.add(p)

    db.commit()

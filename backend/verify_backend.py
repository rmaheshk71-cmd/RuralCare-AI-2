import sys
import os

# Adjust path to import app correctly
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from app.database.session import SessionLocal, engine, Base, seed_db
from app.models.models import User, Hospital, Patient

def verify():
    print("--- RuralCare AI Database Verification ---")
    
    # Initialize SQLite database file & tables
    print("Step 1: Creating database schema tables...")
    Base.metadata.create_all(bind=engine)
    print("SQLite tables created successfully.")

    # Seeding database
    print("Step 2: Checking and executing database seeder...")
    db = SessionLocal()
    try:
        seed_db(db)
        
        # Verify seeding records
        users = db.query(User).all()
        hospitals = db.query(Hospital).all()
        patients = db.query(Patient).all()
        
        print("\nStep 3: Verification Report:")
        print(f"  - Total Auth Users seeded: {len(users)}")
        for u in users:
            print(f"    * Username: '{u.username}' (Role: {u.role})")
            
        print(f"  - Total Hospitals seeded: {len(hospitals)}")
        for h in hospitals:
            print(f"    * Hospital: '{h.name}' (Coordinates: {h.latitude}, {h.longitude})")
            
        print(f"  - Total Patients seeded: {len(patients)}")
        for p in patients:
            print(f"    * Patient: '{p.name}' (Village: {p.village})")
            
        if len(users) >= 2 and len(hospitals) >= 4 and len(patients) >= 4:
            print("\nDatabase verification check PASSED successfully.")
            return True
        else:
            print("\nVerification check FAILED: Record count mismatch.")
            return False
            
    except Exception as e:
        print(f"\nVerification encountered an error: {str(e)}")
        return False
    finally:
        db.close()

if __name__ == "__main__":
    success = verify()
    sys.exit(0 if success else 1)

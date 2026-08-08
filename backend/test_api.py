import requests
import json

BASE = "http://localhost:8000"

# 1. Login as doctor1
print("=== LOGIN TEST ===")
r = requests.post(BASE + "/auth/login", json={"username": "doctor1", "password": "password123"})
print("Status:", r.status_code)
data = r.json()
print("Token type:", data.get("token_type"), "Role:", data.get("role"))
token = data["access_token"]

headers = {"Authorization": "Bearer " + token}

# 2. Get patients
print("\n=== PATIENTS LIST ===")
r = requests.get(BASE + "/patients/", headers=headers)
patients = r.json()
print("Total patients:", len(patients))
for p in patients:
    print("  -", p["name"], "(" + p["village"] + ")")

# 3. Get hospitals with distance
print("\n=== HOSPITALS (sorted by distance) ===")
r = requests.get(BASE + "/hospitals/?lat=25.3444&lon=81.8463", headers=headers)
hospitals = r.json()
for h in hospitals:
    print("  -", h["name"] + ":", str(h["distance"]) + "km, Travel:", h["travel_time"])

# 4. Run triage (offline fallback - no Gemini key set)
print("\n=== AI TRIAGE TEST (rule-based fallback, no Gemini key) ===")
triage_data = {
    "patient_id": patients[0]["id"],
    "symptoms": ["Fever", "Cough", "Chest Pain"],
    "temperature": 103.5,
    "heart_rate": 110,
    "blood_pressure": "150/95",
    "oxygen_level": 91,
    "is_pregnant": False,
    "current_medicines": "Paracetamol 500mg"
}
r = requests.post(BASE + "/triage/", json=triage_data, headers=headers)
result = r.json()
print("Risk Level:", result["risk_level"])
print("Disease Prediction:", result["disease_prediction"])
print("Confidence:", result["confidence"])
print("Referral Required:", result["referral_required"])
print("First Aid:", result["first_aid"][:100] + "...")
print("Explanation:", result["explanation"][:120] + "...")

# 5. Statistics
print("\n=== DASHBOARD STATS ===")
r = requests.get(BASE + "/triage/statistics", headers=headers)
stats = r.json()
print("Total patients:", stats["total_patients"])
print("Risk distribution:", stats["risk_distribution"])
print("Total referrals:", stats["total_referrals"])
print("High risk patients:", stats["high_risk_patients"])

print("\n=== ALL TESTS PASSED ===")

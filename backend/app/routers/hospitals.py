from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
import math
from typing import List, Optional

from app.database.session import get_db
from app.models.models import Hospital, User
from app.schemas.schemas import HospitalDistanceResponse, HospitalResponse
from app.routers.auth import get_current_user

router = APIRouter(prefix="/hospitals", tags=["hospitals"])

def calculate_haversine(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    """
    Computes distance between two coordinates in kilometers.
    """
    # Earth radius in kilometers
    r = 6371.0
    
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    delta_phi = math.radians(lat2 - lat1)
    delta_lambda = math.radians(lon2 - lon1)
    
    a = (math.sin(delta_phi / 2.0) ** 2 +
         math.cos(phi1) * math.cos(phi2) * 
         (math.sin(delta_lambda / 2.0) ** 2))
         
    c = 2.0 * math.atan2(math.sqrt(a), math.sqrt(1.0 - a))
    return r * c

def estimate_travel_time(distance_km: float) -> str:
    """
    Approximates travel time on rural roads (averaging 30 km/h).
    """
    if distance_km < 1.0:
        return "2-5 mins (Quick drive / Walk)"
    total_minutes = int(distance_km * 2.0) # 2 mins per km (30 km/h)
    
    if total_minutes >= 60:
        hours = total_minutes // 60
        mins = total_minutes % 60
        if mins > 0:
            return f"{hours}h {mins}m (Vehicle)"
        return f"{hours}h (Vehicle)"
        
    return f"{total_minutes} mins (Vehicle)"

@router.get("/", response_model=List[HospitalDistanceResponse])
def get_hospitals_by_proximity(
    lat: Optional[float] = Query(None, description="Patient's current latitude"),
    lon: Optional[float] = Query(None, description="Patient's current longitude"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    hospitals = db.query(Hospital).all()
    results = []
    
    for h in hospitals:
        distance = 0.0
        travel_time = "Unknown"
        if lat is not None and lon is not None:
            distance = calculate_haversine(lat, lon, h.latitude, h.longitude)
            travel_time = estimate_travel_time(distance)
        
        results.append({
            "id": h.id,
            "name": h.name,
            "latitude": h.latitude,
            "longitude": h.longitude,
            "contact_number": h.contact_number,
            "facilities": h.facilities,
            "total_beds": h.total_beds,
            "available_beds": h.available_beds,
            "distance": round(distance, 2),
            "travel_time": travel_time
        })
        
    # Sort by distance if coordinates are supplied
    if lat is not None and lon is not None:
        results.sort(key=lambda x: x["distance"])
        
    return results

@router.get("/{hospital_id}", response_model=HospitalResponse)
def get_hospital(
    hospital_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    hospital = db.query(Hospital).filter(Hospital.id == hospital_id).first()
    if not hospital:
        raise HTTPException(status_code=404, detail="Hospital not found")
    return hospital

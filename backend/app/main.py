from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
import os

from app.database.session import engine, Base, SessionLocal, seed_db
from app.routers import auth, patients, triage, hospitals

# Create tables
Base.metadata.create_all(bind=engine)

# Seed database on start
db = SessionLocal()
try:
    seed_db(db)
finally:
    db.close()

app = FastAPI(
    title="RuralCare AI API",
    description="Backend API for RuralCare AI - AI-Powered Rural Healthcare Triage & Referral System",
    version="1.0.0"
)

# Enable CORS for Flutter integrations (Web, mobile emulators, local clients)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Register routers
app.include_router(auth.router)
app.include_router(patients.router)
app.include_router(triage.router)
app.include_router(hospitals.router)

from fastapi.staticfiles import StaticFiles
from fastapi.responses import FileResponse

@app.get("/")
def read_root():
    static_index = os.path.join(os.path.dirname(__file__), "static", "index.html")
    if os.path.exists(static_index):
        return FileResponse(static_index)
    return {
        "status": "online",
        "service": "RuralCare AI Backend API",
        "docs_url": "/docs",
        "version": "1.0.0"
    }

static_dir = os.path.join(os.path.dirname(__file__), "static")
if os.path.exists(static_dir):
    app.mount("/static", StaticFiles(directory=static_dir), name="static")


if __name__ == "__main__":
    import uvicorn
    # Allow running directly via python main.py
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)

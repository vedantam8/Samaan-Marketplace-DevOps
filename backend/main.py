from fastapi import FastAPI, HTTPException
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from database import engine
from auth import router as auth_router


app = FastAPI(
    title="Samaan API",
    description="Backend API for the Samaan marketplace",
    version="1.0.0"
)


# Include authentication endpoints
app.include_router(auth_router)


@app.get("/")
def home():
    return {
        "message": "Welcome to Samaan Marketplace",
        "status": "Backend is running"
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "application": "Samaan"
    }


@app.get("/health/database")
def database_health():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))

        return {
            "status": "healthy",
            "database": "connected"
        }

    except SQLAlchemyError:
        raise HTTPException(
            status_code=503,
            detail="Database connection failed"
        )

import os
import psycopg

from fastapi import FastAPI
from prometheus_fastapi_instrumentator import Instrumentator

app = FastAPI(title="Infrastructure Operations API")
Instrumentator().instrument(app).expose(app)


def get_connection():
    return psycopg.connect(
        host=os.getenv("DB_HOST", "database"),
        port=5432,
        dbname=os.getenv("DB_NAME", "infrastructure"),
        user=os.getenv("DB_USER", "infrauser"),
        password=os.getenv("DB_PASSWORD")
    )


@app.get("/")
def home():
    return {
        "message": "Infrastructure Operations Platform",
        "status": "running"
    }


@app.get("/health")
def health():
    return {
        "status": "healthy",
        "service": "python-api"
    }


@app.get("/db-health")
def database_health():
    try:
        with get_connection() as connection:
            with connection.cursor() as cursor:
                cursor.execute("SELECT 1")
                result = cursor.fetchone()

        return {
            "status": "healthy",
            "database": "connected",
            "result": result[0]
        }

    except Exception:
        return {
            "status": "unhealthy",
            "database": "unavailable"
        }

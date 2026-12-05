from contextlib import asynccontextmanager

from fastapi import FastAPI

from .db import pool


@asynccontextmanager
async def lifespan(app: FastAPI):
    pool.open()
    yield
    pool.close()


app = FastAPI(title="TfL Commuter & Campus Room Tracker", lifespan=lifespan)


@app.get("/health")
def health():
    with pool.connection() as conn:
        conn.execute("SELECT 1")
    return {"ok": True}


@app.get("/api/rooms")
def rooms():
    with pool.connection() as conn:
        cur = conn.execute("SELECT * FROM room_status ORDER BY building, name")
        return cur.fetchall()
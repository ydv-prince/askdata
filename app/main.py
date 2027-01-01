from contextlib import asynccontextmanager

from fastapi import FastAPI, Request

from app.db import create_pool


@asynccontextmanager
async def lifespan(app: FastAPI):
    app.state.pool = create_pool()
    app.state.pool.open(wait=True)
    print("====================DATABASE CONNECTION POOL STARTED===============")
    yield
    app.state.pool.close()
    print("====================DATABASE CONNECTION POOL CLOSED===============")


app = FastAPI(title="AskData", lifespan=lifespan)


from app.returns import router as returns_router

app.include_router(returns_router)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/health/db")
def health_db(request: Request):
    pool = request.app.state.pool
    with pool.connection() as conn:
        conn.execute("SELECT 1")
    return {"status": "ok", "database": "reachable"}
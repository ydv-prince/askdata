from fastapi import FastAPI

app = FastAPI(title="AskData")


@app.get("/health")
def health():
    return {"status": "ok"}
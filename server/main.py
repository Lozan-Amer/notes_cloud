# The secret lives ONLY here, on the server. The app never sees it.
import os

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

# 1. Read server/.env into the environment variables of this process
load_dotenv(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".env"))
# 2. Take the secret from the environment. It is NOT written in the code.
AI_API_KEY = os.environ.get("AI_API_KEY", "")

app = FastAPI(title="Tirgul 8: the secret stays on the server", docs_url="/docs")
app.add_middleware(
    CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"]
)


class Ask(BaseModel):
    text: str


def call_ai(text: str, key: str) -> str:
    # DEMO: a real server sends `text` to the AI provider here,
    # with `key` in a request header. The answer comes back to the server.
    words = text.split()
    return " ".join(words[:5]) + (" ..." if len(words) > 5 else "")


@app.get("/")
def home():
    # Tells only IF there is a key. Never returns the key itself.
    return {"status": "ok", "has_key": bool(AI_API_KEY)}


@app.post("/ai/summary")
def summary(ask: Ask):
    if not AI_API_KEY:
        raise HTTPException(status_code=500, detail="AI_API_KEY is missing on the server")
    return {"summary": call_ai(ask.text, AI_API_KEY)}
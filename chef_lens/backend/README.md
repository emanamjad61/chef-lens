# ChefLens Backend

FastAPI backend for ChefLens auth, recipe generation, and saved recipes.

## Run locally

```sh
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload
```

Set `OPENAI_API_KEY` in `.env` before generating recipes.

The API runs at `http://127.0.0.1:8000`.

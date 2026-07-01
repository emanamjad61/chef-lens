# ChefLens

ChefLens is a Flutter Web app with a FastAPI backend for authentication, recipe generation, and saved recipes.

## Backend

```sh
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
```

Set `OPENAI_API_KEY` in `backend/.env`, then run:

```sh
uvicorn app.main:app --reload
```

The backend runs at `http://127.0.0.1:8000`.

## Flutter Web

From the project root:

```sh
flutter pub get
flutter run -d web-server --web-port=3000 --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Open the Flutter URL printed by the command.

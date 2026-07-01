#!/bin/sh
# Terminal 1: backend (FastAPI + OpenAI)
# cd chef_lens/backend
# source .venv/bin/activate
# uvicorn app.main:app --reload --host 127.0.0.1 --port 8000

# Terminal 2: iOS Simulator + Flutter app
# cd chef_lens
# xcrun simctl boot DE7106FA-3A17-4D90-A6EA-A5EE82247FF0 || true
# open -a Simulator
# flutter pub get
# flutter run -d DE7106FA-3A17-4D90-A6EA-A5EE82247FF0 --dart-define=API_BASE_URL=http://127.0.0.1:8000

# On a physical phone, replace 127.0.0.1 with your Mac's LAN IP and start the
# backend with: uvicorn app.main:app --host 0.0.0.0 --port 8000

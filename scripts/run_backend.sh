#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../backend"
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
if [ ! -f .env ]; then cp .env.example .env; echo "Edit backend/.env with Supabase configuration before using auth."; fi
flask --app run.py run --debug --host 0.0.0.0

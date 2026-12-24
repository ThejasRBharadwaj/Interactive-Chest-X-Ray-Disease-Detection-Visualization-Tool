# Testing

Backend: `cd backend && pip install -r requirements.txt && pytest -q`.

Tests currently cover health, login input validation, upload signature/extension checks, progression arithmetic edge cases, and severity-unavailable behavior. They do not replace live Supabase/RLS integration tests or Android instrumentation tests. Do not mark unrun integration/build tests as passing.

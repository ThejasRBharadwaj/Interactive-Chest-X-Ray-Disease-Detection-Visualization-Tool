# API overview

Base URL: `http://127.0.0.1:5000` for local backend.

- `GET /health`
- `POST /api/auth/register` JSON `{email,password,role?}` (role may be patient or doctor; doctor requires approval)
- `POST /api/auth/login` JSON `{email,password}`
- `POST /api/auth/logout` bearer token
- `GET /api/auth/me` bearer token
- `GET /api/profile` bearer token
- `POST /api/xrays` multipart form field `file` (patient only)
- `GET /api/xrays` (patient only; persistence TODO)
- `POST /api/xrays/{id}/analyze` (patient only; currently synthetic mock response in development)
- `GET /api/analyses/{id}/gradcam` (currently unavailable until a compatible model is installed)
- Patient history/progression, doctor, and admin endpoints are scaffolded; routes explicitly return empty, unavailable, or not-implemented responses where persistence/authorization integrations remain incomplete.

All authenticated endpoints require `Authorization: Bearer <Supabase access token>`. Do not use production credentials in local demos.

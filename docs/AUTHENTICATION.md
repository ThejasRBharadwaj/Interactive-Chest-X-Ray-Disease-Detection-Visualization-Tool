# Authentication

Supabase Auth is the single identity provider. Register/login calls are forwarded to Supabase Auth REST endpoints. Protected Flask routes verify the token by requesting `/auth/v1/user` with the bearer token; role is read from `public.profiles` using the backend service role when configured, never from request JSON or client JWT claims alone.

A trigger creates profiles with role `patient` only. Doctor registration creates a pending verification record; an admin approval workflow must be completed before granting doctor privileges. Do not promote roles from user-editable metadata.

For production, configure email verification, token lifetimes, rate limiting, HTTPS, account recovery, and refresh-token handling. The current logout endpoint calls Supabase logout and tells the client to clear its local session.

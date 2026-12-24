# Architecture

Android (Kotlin/Compose; Java interoperability) calls Flask over HTTPS. Flask verifies Supabase Auth access tokens, resolves application roles from `profiles`, validates uploads, and coordinates an isolated AI provider. Supabase PostgreSQL stores metadata and Supabase Storage stores private artifacts.

The AI provider contract is in `backend/app/ai/provider.py`. The current mock returns constant synthetic values independent of the image and must never be represented as a real prediction. The final model can be multiclass or multilabel; the adapter must declare the task type and label mapping.

## Trust boundaries
- Android holds only public Supabase configuration and user session tokens.
- Supabase service-role credentials remain server-side only.
- Backend routes enforce access controls even when a service role bypasses RLS.
- Storage buckets are private.

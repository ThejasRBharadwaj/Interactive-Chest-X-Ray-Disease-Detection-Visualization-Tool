# Security and medical limitations

- Never commit `.env`, service-role keys, signing secrets, tokens, or patient images.
- Use HTTPS outside local development.
- Use private Supabase buckets and signed URLs with short expiry.
- Verify Supabase tokens server-side and enforce role/record-level authorization on every route.
- Do not allow self-service admin promotion; doctor accounts require verification.
- Validate upload signatures and impose size/page limits. Add malware scanning and additional PDF hardening before production.
- Avoid logging passwords, tokens, image contents, or unnecessary health information.
- Audit patient record access and establish retention/deletion policies.
- Mock results are synthetic and not medical advice. Grad-CAM is not proof of lesion localization. Score changes are not disease progression percentages. Severity remains unavailable without validated data/model.
- This starter is not clinically validated or suitable for diagnostic use.

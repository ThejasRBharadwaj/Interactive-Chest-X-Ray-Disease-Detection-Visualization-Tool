# Database

Apply SQL migrations in `supabase/migrations/` in numerical order. The schema contains profile/role metadata, doctor verification, patient-doctor relationships, uploads, model versions, analyses, predictions, visualizations, reports, clinician notes, recommendations, comparisons, audit events and login events.

RLS policies are defense-in-depth. The Flask backend must enforce authorization before any service-role database operation. Storage buckets are private; object paths should be `<patient-auth-uuid>/<generated-object-id>`. Review policies in a staging project before storing real medical data.

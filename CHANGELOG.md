# Changelog

## 2026-12-27 — GoModel 0.2.15

- Image `enterpilot/gomodel:0.2.9` → `0.2.15` (six upstream releases). The wrapper, variables, volume and healthcheck are unchanged.
- Upstream security fixes in the range: a key's user-path access scope is now enforced on batch input files, on file references in model calls and on realtime call attaches; every admin route requires a permission; URL query secrets are redacted in every logged header.
- `/`, `/admin` and `/admin/` now redirect to the dashboard instead of answering 401. Every API route still needs a key.
- GoModel no longer writes a line per request to stdout. Set `ACCESS_LOG_ENABLED=true` to see them in the deploy log again; the dashboard's request log is unaffected.
- New optional settings: `API_KEY_DELETION_POLICY`, `api_access` on keys and user paths, `USAGE_STREAM_DISCONNECT_GRACE`, a proxy per provider API key. New: `/v1/moderations`, AI/ML API, Atlara and NVIDIA NIM providers.

### Upgrading from 0.2.9

Back up the volume, redeploy, and watch the first start. The database gains a few columns at first start (`users.api_access`, `provider_credentials.api_key_proxy_urls`, two `usage` routing columns), so do not go back to 0.2.9 without restoring the backup. Upstream notes that a database created before 0.2.15 keeps `auto_vacuum` off: retention deletes free pages for reuse but the file does not shrink until `gomodel storage vacuum` is run with the gateway stopped. New databases shrink on their own.

### Rehearsal on Railway (2026-12-27)

Two scratch projects made by one-clicking the published template, with an OpenAI-compatible stub service standing in for a provider.

- **In place.** On 0.2.9: provider saved in the dashboard API, a managed key created, two chat completions and one streamed completion sent with that key (request log 6 entries, usage 2). The service was then moved to the update branch. `/version` reported 0.2.15; the saved provider was still healthy, which means its encrypted credential still decrypts; the managed key still listed models and completed chat, streaming and embeddings calls; the request log and usage kept the earlier entries and counted the new ones (11 and 3).
- **Fresh.** The 0.2.9 deployment the template starts with was replaced before it ran (no runtime log), so 0.2.15 created the database. Same exercise: provider added, managed key created, chat, streaming and embeddings calls answered, request log and usage recorded.
- **Access, both projects.** Without a key: `/health`, `/health/ready`, `/version` and `/admin/dashboard` answer 200, `/` and `/admin` answer 302 to the dashboard, and `/v1/models`, `/v1/chat/completions`, the admin API, `/mcp`, `/metrics` and `/p/*` answer 401. A wrong key gets 401. A managed key gets 403 on the admin API.
- Healthcheck `/health/ready` passed on every deployment.

## 2026-12-03 — first release

- One service, `gomodel`, from `enterpilot/gomodel:0.2.9` (released 2026-12-03), run as root so it can write the root-owned Railway volume.
- SQLite and media on a 1 GB volume at `/app/data`; PID file in `/tmp`.
- Generated `GOMODEL_MASTER_KEY` and `GOMODEL_ENCRYPTION_KEY` (48 characters each). Zero inputs at deploy; providers are added in the dashboard.
- Healthcheck `/health/ready`, restart policy always.

### Upgrading an existing deployment

Back up the volume (service → Volume → Backups), bump the image tag in your copy of the repo or redeploy from this one, and watch the first boot's logs. Downgrades are not supported once a newer version has migrated the database.

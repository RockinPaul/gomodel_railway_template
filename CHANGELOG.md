# Changelog

## 2026-12-03 — first release

- One service, `gomodel`, from `enterpilot/gomodel:0.2.9` (released 2026-12-03), run as root so it can write the root-owned Railway volume.
- SQLite and media on a 1 GB volume at `/app/data`; PID file in `/tmp`.
- Generated `GOMODEL_MASTER_KEY` and `GOMODEL_ENCRYPTION_KEY` (48 characters each). Zero inputs at deploy; providers are added in the dashboard.
- Healthcheck `/health/ready`, restart policy always.

### Upgrading an existing deployment

Back up the volume (service → Volume → Backups), bump the image tag in your copy of the repo or redeploy from this one, and watch the first boot's logs. Downgrades are not supported once a newer version has migrated the database.

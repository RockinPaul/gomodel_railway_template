# GoModel on Railway

A one-click [Railway](https://railway.com) template for [GoModel](https://github.com/ENTERPILOT/GoModel), the open-source AI gateway (OpenAI- and Anthropic-compatible, 20+ providers, admin dashboard, usage and cost tracking, budgets, managed keys, MCP gateway).

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/gomodel-ai-gateway)

## What it deploys

| Service | Runs | Source |
|---|---|---|
| `gomodel` | GoModel 0.2.9, port 8080, SQLite on a volume | this repo's `Dockerfile` (`FROM enterpilot/gomodel:0.2.9`) |

Volume: `/app/data`, 1 GB (`gomodel.db`, `media/`). Healthcheck: `/health/ready`. Restart policy: always.

## First login

1. In Railway, open the `gomodel` service → **Variables** and copy `GOMODEL_MASTER_KEY`.
2. Open `https://YOUR-DOMAIN/admin/dashboard` and sign in with it.
3. Add your providers (OpenAI, Anthropic, Gemini, OpenRouter, …) in the dashboard. Credentials saved there are encrypted with `GOMODEL_ENCRYPTION_KEY`.
4. Create managed API keys for your apps and agents; keep the master key for administration.

Call the gateway like the OpenAI API:

```bash
curl https://YOUR-DOMAIN/v1/models -H "Authorization: Bearer YOUR-KEY"
```

## Variables

| Variable | Default | Purpose |
|---|---|---|
| `GOMODEL_MASTER_KEY` | `${{secret(48)}}` | Admin credential. Without it every route except `/health*` answers 401. |
| `GOMODEL_ENCRYPTION_KEY` | `${{secret(48)}}` | Encrypts dashboard-saved provider credentials. Never change it after saving credentials. |

Set in the image (`Dockerfile`): `SQLITE_PATH=/app/data/gomodel.db`, `MEDIA_STORAGE_PATH=/app/data/media`, `PID_FILE=/tmp/gomodel.pid`. Everything else is an upstream default; any setting from GoModel's [`.env.template`](https://github.com/ENTERPILOT/GoModel/blob/v0.2.9/.env.template) can be added as a service variable (for example `OPENAI_API_KEY`, `LOGGING_LOG_BODIES=false`, `METRICS_ENABLED=true`).

## How it fits together

- **Root inside the container.** The upstream image is distroless and runs as uid 65532; Railway volumes are root-owned and the image has no shell to chown them, so the wrapper sets `USER 0:0`.
- **PID file off the volume** (`/tmp`), so a crashed run never leaves a stale pid file that blocks the next start.
- **Bind:** GoModel listens on `[::]:8080`, which serves both IPv4 and IPv6 (Railway's public edge and private network).
- **Client IPs:** the gateway sees Railway's edge as the peer. To log real client addresses, set `SERVER_TRUSTED_PROXIES` to the edge's network once you know it; until then rate-limit keys are per edge address, not per client.
- **Not included:** Postgres/MongoDB storage, Redis caching, Prometheus. Add them as Railway services and set the upstream variables.

## Upgrading

Bump the tag in `Dockerfile` (upstream releases about weekly), read the [release notes](https://github.com/ENTERPILOT/GoModel/releases), back up the volume, redeploy. SQLite migrations run at start; downgrading is not supported.

## Files

- `Dockerfile` — the pinned image plus three settings.
- `TEMPLATE_OVERVIEW.md` — the Railway marketplace page.
- `CHANGELOG.md` — template releases.
- `docs/logo.png` — card image (GoModel's logo, rendered from upstream's `docs/logo.svg`).

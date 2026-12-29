# ${{ values.name }}

${{ values.description }}

Part of the `${{ values.project }}` project, owned by `${{ values.project }}-team`. CI files under `.github/` are owned by `platform-team`.

## Run locally

```bash
npm ci
npm run dev      # http://localhost:8080, restarts when a file changes
npm test
```

## API

| Method | Path | Response |
|---|---|---|
| `GET` | `/` | Name and running version |
| `GET` | `/healthz` | `200` while the process is up (liveness and readiness probes) |

`docs/openapi.yaml` describes the API and is shown in the portal. Change it together with `src/app.js`.

## Configuration

| Variable | Default | Meaning |
|---|---|---|
| `PORT` | `8080` | HTTP port |
| `APP_VERSION` | set at build time | `X.Y.Z` for a release, `main-<short sha>` for a main build |

When the code reads a new variable, add it to this table. To set one in an environment, use **Change environment variables**, under **Links** on this service's page in the portal.

## Build and release

- Pull request: tests, and an image build that fails on a [critical vulnerability with a fix](https://github.com/atkaridarshan-org/ci-workflows#when-a-vulnerability-blocks-a-build).
- Merge to `main`: publishes the signed image `${{ values.name }}:main-<short sha>`, for dev.
- Tag `vX.Y.Z`: publishes `${{ values.name }}:X.Y.Z`, for staging and prod.

```bash
git tag v1.0.0 && git push origin v1.0.0
```

Which version runs where is decided in `platform-gitops`, under `apps/${{ values.project }}/<environment>/${{ values.name }}/`.

## What the template chose

- No dependencies: it uses Node's own HTTP server and test runner. Add a framework when the service needs one.
- The image runs as uid 1000 and starts `node` directly, so it receives SIGTERM and stops quickly.
- Logs are JSON lines in the [org's log format](https://github.com/atkaridarshan-org/.github/blob/main/docs/logging.md), so the shared dashboards work without extra setup. Health checks are not logged.
- `catalog-info.yaml` puts the service in the developer portal, and `docs/` becomes its Docs tab.

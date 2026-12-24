---
type: runbook
title: Deploy sociallogin to Azure with sidecars
description: How the two containers run in one Web App, how to create the Web App and how to publish a version.
tags: [azure, app-service, sidecar, ci-cd]
timestamp: 2026-12-24
---

# Deploy sociallogin to Azure with sidecars

Azure retires Docker Compose on App Service on 31 March 2027. This app uses sidecar containers instead ([dev-standards 0004](https://github.com/alvarohc777/dev-standards/blob/master/decisions/0004-single-container-on-app-service.md) and [0015](https://github.com/alvarohc777/dev-standards/blob/master/decisions/0015-one-web-app-per-service-one-origin.md)).

```mermaid
---
title: One Web App, two containers that share localhost
---
flowchart LR
  B[Browser] -->|HTTPS| A[App Service]
  A -->|"port 80"| F["frontend (main)<br/>nginx + SPA"]
  F -->|"localhost:8000"| D["backend (sidecar)<br/>Django"]
  D -->|TLS| P[(PostgreSQL)]
```

- Containers in one Web App share `localhost`. Each container needs its own port.
- `deploy/sitecontainers.json` describes the containers. The workflow adds the image tag.
- The frontend container does not get the App Settings, so it cannot read the secrets.
- The backend runs the migrations each time it starts (`BACKEND/start.sh`).
- Migrations at start are safe with one instance. Before you scale out, move them to a separate job.

## Create the Web App (one time)

Do these steps in order. The names of the App Settings are in `.env.example`.

1. Create an empty PostgreSQL database and a database user for this app only.
2. Create the Web App in the shared plan:

   ```bash
   az webapp create -g <resource-group> -p <plan> -n sociallogin-v2 --sitecontainers-app
   az webapp update -g <resource-group> -n sociallogin-v2 --https-only true
   ```

3. Add the App Settings in the portal: Web App → Environment variables. Generate `SECRET_KEY` with `openssl rand -base64 48`.
4. In Google Cloud Console, add this redirect URI to the OAuth client: `https://<host>/accounts/google/login/callback/`.
5. Create the deploy identity and the GitHub secrets: steps 4 and 5 of [connect-repo-to-azure](https://github.com/alvarohc777/dev-standards/blob/master/runbooks/connect-repo-to-azure.md).
6. In GitHub, open the packages `sociallogin.backend` and `sociallogin.frontend`. Give this repository the role Write in "Manage Actions access". The packages must be public.
7. Publish a version (next section).
8. Log in to `/admin/`, then delete the setting `DJANGO_SUPERUSER_PASSWORD`.

If the Web App has another host name, change `FRONTEND_URL`, `AZURE_WEBAPP_NAME` in the workflow and the addresses in `FRONTEND/index.html`.

## Publish a version

```bash
git tag -a vX.Y.Z -m "<summary>"
git push origin vX.Y.Z
```

Rollback: GitHub → Actions → "Build, publish and deploy" → Run workflow → an earlier tag.

Do not add a Social Application for Google in the admin. The credentials come from the App Settings, and both together break the login.

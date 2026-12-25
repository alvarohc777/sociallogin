---
type: runbook
title: Deploy sociallogin to Azure with sidecars
description: How the two containers run in one Web App, how to move the Web App from Docker Compose and how to publish a version.
tags: [azure, app-service, sidecar, ci-cd]
timestamp: 2026-12-25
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

## Move the Web App from Docker Compose to sidecars (one time)

The Web App `sociallogin` keeps its name and address. Do not use `az webapp sitecontainers convert`: it copies the three old containers, and two of them listen on port 80.

Do these steps in order. Run the commands in WSL, in the same terminal.

1. Save the current configuration. The file holds passwords: keep it out of git and chats.

   ```bash
   RG=$(az webapp list --query "[?name=='sociallogin'].resourceGroup | [0]" -o tsv)
   (umask 077; az webapp config show -g "$RG" -n sociallogin --query linuxFxVersion -o tsv > ~/sociallogin-compose-backup.txt)
   ```

2. Add the App Settings in the portal: Web App → Environment variables. The names are in `.env.example`. Copy the `POSTGRES_*` values and `SECRET_KEY` from the old Compose configuration.
   - If the database has a Social Application for Google, leave out `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` for now. Both together break the login.
   - `DJANGO_SUPERUSER_USERNAME` must be a new name if the database already has users.
3. Turn on HTTPS only: `az webapp update -g "$RG" -n sociallogin --https-only true`.
4. Create the deploy identity and the GitHub secrets: steps 4 and 5 of [connect-repo-to-azure](https://github.com/alvarohc777/dev-standards/blob/master/runbooks/connect-repo-to-azure.md).
5. In GitHub, open the packages `sociallogin.backend` and `sociallogin.frontend`. Give this repository the role Write in "Manage Actions access". The packages must be public.
6. Publish a version (next section). The workflow adds the two containers and changes the mode to sidecars. The site is down for a few minutes.
7. Log in to `/admin/`, then delete the setting `DJANGO_SUPERUSER_PASSWORD`.
8. If the database has a Social Application for Google: delete it in the admin, then add `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` to the App Settings.

The redirect URI in Google Cloud Console is `https://sociallogin.azurewebsites.net/accounts/google/login/callback/`.

### Go back to Docker Compose

This works until Azure retires Compose. The migrations of the new version stay in the database.

```bash
az webapp config set -g "$RG" -n sociallogin --linux-fx-version "$(cat ~/sociallogin-compose-backup.txt)" --output none
az webapp sitecontainers delete -g "$RG" -n sociallogin --container-name backend
az webapp sitecontainers delete -g "$RG" -n sociallogin --container-name frontend
az webapp restart -g "$RG" -n sociallogin
```

## Publish a version

```bash
git tag -a vX.Y.Z -m "<summary>"
git push origin vX.Y.Z
```

Rollback: GitHub → Actions → "Build, publish and deploy" → Run workflow → an earlier tag.

After the move, do not add a Social Application for Google in the admin. The credentials come from the App Settings, and both together break the login.

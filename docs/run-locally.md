---
type: runbook
title: Run sociallogin on this computer
description: Start the production containers with Docker Compose and test the Google login on localhost.
tags: [docker, local, oauth]
timestamp: 2026-12-25
---

# Run sociallogin on this computer

`compose.local.yml` builds the same two containers as production and adds an empty PostgreSQL.

1. In Google Cloud Console, open the OAuth client and add:
   - Authorized JavaScript origin: `http://localhost:8080`
   - Authorized redirect URI: `http://localhost:8080/accounts/google/login/callback/`
2. Create `.env` in the root of the repository. Git ignores it.

   ```bash
   (umask 077; nano .env)
   ```

   ```
   GOOGLE_CLIENT_ID=CHANGE_ME
   GOOGLE_CLIENT_SECRET=CHANGE_ME
   ```

3. Start the app: `docker compose -f compose.local.yml up --build`
4. Open `http://localhost:8080/login`. Use `localhost`, not `127.0.0.1`: Google compares the address exactly.

The local admin is `http://localhost:8080/admin/`, user `admin`, password `local-only`. This password works only on this computer.

After a change in `.env`, stop with Ctrl+C and start again. Stop and keep the data: `docker compose -f compose.local.yml down`. Add `-v` to delete the local database too.

# Lab: Multi-container Applications with Compose

## Outcomes
- Build and update a multi-container `compose.yaml` using `podman compose` / `podman-compose`:
  - Bind mounts (`:Z`)
  - Environment variables (`QUOTES_SERVICE`)
  - Isolated Podman networks (`backend-net`, `frontend-net`)
  - Published ports (`3000:8080`)

## Instructions
`do188 start compose-lab` stages `/home/student/DO188/labs/compose-lab/compose.yaml` (with `name: compose-lab` — keep `name: compose-lab` intact!) and mock stubs under `wiremock/stubs/{mappings,__files}`.

Complete `/home/student/DO188/labs/compose-lab/compose.yaml`:
1. **`quotes-provider`** (`localhost/mock-wiremock:1.0`):
   - Bind-mount `./wiremock/stubs` to `/home/wiremock:Z`
   - Connected **only** to `backend-net`
2. **`quotes-api`** (`localhost/podman-quotesapi-compose:1.0`):
   - Environment: `QUOTES_SERVICE=http://quotes-provider:8080`
   - Connected to **both** `backend-net` and `frontend-net`
3. **`quotes-ui`** (`localhost/podman-quotes-ui:1.0`):
   - Publish `3000:8080`
   - Connected **only** to `frontend-net` (isolated from `quotes-provider`!)
4. Start the stack with `podman compose up -d` and verify:
   - `curl -fsS http://localhost:3000/api/quotes` returns the mocked quote from `wiremock/stubs/__files/quote.json`.

## Finish
```bash
cd ~ && do188 finish compose-lab
```

# devops-build

React app (pre-built, in `build/`) served by Nginx in Docker, built and deployed by Jenkins to AWS EC2.

| File | Purpose |
|---|---|
| `Dockerfile` | Nginx image serving `build/` on port 80 |
| `nginx.conf` | SPA routing (refresh on any route works) |
| `docker-compose.yml` | Runs the image as `react-app` on port 80 |
| `build.sh` | Builds the image; pushes `dev` branch to `<user>/dev`, `master` to `<user>/prod` |
| `deploy.sh` | Pulls/runs the prod image on the server with docker compose |
| `server-setup.sh` | One-time EC2 setup: swap, Docker, Jenkins, Uptime Kuma |
| `Jenkins-execute-shell.txt` | The Jenkins "Execute shell" build step |

## Pipeline
- Push to `dev` → Jenkins builds and pushes image to Docker Hub `dev` (public).
- Merge `dev` → `master` → Jenkins pushes to Docker Hub `prod` (private) and deploys on port 80.

## Monitoring
Uptime Kuma (open source) on port 3001 checks the site every 60s and sends a Telegram alert when it goes down.

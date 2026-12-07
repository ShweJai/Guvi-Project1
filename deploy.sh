#!/bin/bash
# Run an image on this server on port 80 with docker compose.
#   bash deploy.sh                      -> $DOCKER_USER/prod:latest
#   bash deploy.sh user/prod:42         -> that exact image
set -euo pipefail
: "${DOCKER_USER:?DOCKER_USER is not set}"
export IMAGE="${1:-$DOCKER_USER/prod:latest}"

echo "Deploying $IMAGE"
docker compose up -d --force-recreate --remove-orphans
docker image prune -f
docker ps --filter name=react-app

# Health check: fail the build if the site is not answering
for i in $(seq 1 10); do
  if curl -fsS -o /dev/null http://localhost/; then echo "Site is up on port 80"; exit 0; fi
  sleep 3
done
echo "Site did not come up on port 80" >&2
exit 1

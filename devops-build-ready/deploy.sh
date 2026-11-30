#!/bin/bash
# Run the production image on this server (port 80) with docker compose.
set -e
: "${DOCKER_USER:?DOCKER_USER is not set}"
export IMAGE="${1:-$DOCKER_USER/prod:latest}"
echo "Deploying $IMAGE"
docker compose up -d --force-recreate
docker image prune -f
docker ps --filter name=react-app

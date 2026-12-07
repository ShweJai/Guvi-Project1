#!/bin/bash
# Build the Docker image and push it to Docker Hub.
#   dev branch    -> $DOCKER_USER/dev  (public repo)
#   master branch -> $DOCKER_USER/prod (private repo)
# Docker Hub login: if DOCKER_PASS is set it is used, otherwise the existing
# `docker login` of the user running this script (the jenkins user on the server).
set -euo pipefail
: "${DOCKER_USER:?DOCKER_USER is not set}"

BRANCH="${GIT_BRANCH:-$(git rev-parse --abbrev-ref HEAD)}"
BRANCH="${BRANCH#origin/}"
if [ "$BRANCH" = "master" ]; then REPO="prod"; else REPO="dev"; fi
TAG="${BUILD_NUMBER:-latest}"
IMAGE="$DOCKER_USER/$REPO"

echo "Branch: $BRANCH  ->  image: $IMAGE:$TAG"
docker build -t "$IMAGE:$TAG" -t "$IMAGE:latest" .

if [ -n "${DOCKER_PASS:-}" ]; then
  echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin
fi
docker push "$IMAGE:$TAG"
docker push "$IMAGE:latest"

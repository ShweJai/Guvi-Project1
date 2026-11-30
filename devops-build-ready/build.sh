#!/bin/bash
# Build the Docker image and push it to Docker Hub.
# dev branch -> USER/dev (public)   |   master branch -> USER/prod (private)
set -e
: "${DOCKER_USER:?DOCKER_USER is not set}"
: "${DOCKER_PASS:?DOCKER_PASS is not set}"
BRANCH="${GIT_BRANCH:-$(git rev-parse --abbrev-ref HEAD)}"
BRANCH="${BRANCH#origin/}"
if [ "$BRANCH" = "master" ]; then REPO="prod"; else REPO="dev"; fi
TAG="${BUILD_NUMBER:-latest}"
IMAGE="$DOCKER_USER/$REPO"
echo "Branch: $BRANCH  ->  image: $IMAGE:$TAG"
docker build -t "$IMAGE:$TAG" -t "$IMAGE:latest" .
echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin
docker push "$IMAGE:$TAG"
docker push "$IMAGE:latest"

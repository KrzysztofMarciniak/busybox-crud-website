#!/bin/sh
set -e

IMAGE_NAME="website"
CONTAINER_NAME="mysite"
HOST_PORT=80
CONTAINER_PORT=80

# Build the Docker image
docker build -t "$IMAGE_NAME" .

# Remove old container if exists
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}\$"; then
    docker rm -f "$CONTAINER_NAME"
fi

# Run the container detached with NET_ADMIN
docker run -d \
    --name "$CONTAINER_NAME" \
    -p "$HOST_PORT:$CONTAINER_PORT" \
    --cap-add NET_ADMIN \
    "$IMAGE_NAME"


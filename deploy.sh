#!/bin/sh
# Usage: deploy.sh <environment> <host-port> <version>
# Replaces the running container; rolls back if the new one is unhealthy.
set -eu
ENV=$1; PORT=$2; VERSION=$3
NAME="shop-api-$ENV"

start() {
  docker rm -f "$NAME" >/dev/null 2>&1 || true
  docker run -d --name "$NAME" -p "$PORT:5000" \
    -e APP_ENV="$ENV" -e APP_VERSION="$1" "shop-api:$1" >/dev/null
}

healthy() {
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    docker exec "$NAME" python -c \
      "import urllib.request as u; u.urlopen('http://localhost:5000/health', timeout=2)" \
      >/dev/null 2>&1 && return 0
    sleep 1
  done
  return 1
}

# Remember the version running now (empty on the first deployment)
IMAGE=$(docker inspect -f '{{.Config.Image}}' "$NAME" 2>/dev/null || true)
PREVIOUS=${IMAGE#shop-api:}

echo "Deploying $VERSION to $ENV (currently: ${PREVIOUS:-none})"
if start "$VERSION" && healthy; then
  echo "OK: $ENV is running $VERSION at http://localhost:$PORT"
  exit 0
fi

echo "FAILED: $VERSION is unhealthy in $ENV"
docker logs "$NAME" 2>&1 | tail -20 || true
if [ -n "$PREVIOUS" ]; then
  echo "Rolling back to $PREVIOUS"
  start "$PREVIOUS"
  healthy && echo "Rollback OK" || echo "Rollback FAILED"
fi
exit 1

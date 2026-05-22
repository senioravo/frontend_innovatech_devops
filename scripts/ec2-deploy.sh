#!/usr/bin/env bash
# Ejecutado en la instancia EC2 (frontend público) vía SSH desde GitHub Actions.
set -euo pipefail

IMAGE_URI="${1:?IMAGE_URI requerido}"
CONTAINER_NAME="${2:-frontend-despacho}"
HOST_PORT="${3:-80}"
AWS_REGION="${AWS_REGION:-us-east-1}"

ECR_REGISTRY="${IMAGE_URI%%/*}"

echo "==> Login ECR en EC2..."
if [ -z "${AWS_ACCESS_KEY_ID:-}" ] || [ -z "${AWS_SECRET_ACCESS_KEY:-}" ]; then
  echo "ERROR: Faltan AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY en la EC2 (el workflow debe exportarlas)." >&2
  exit 1
fi
export AWS_DEFAULT_REGION="${AWS_REGION}"
aws ecr get-login-password --region "$AWS_REGION" \
  | docker login --username AWS --password-stdin "$ECR_REGISTRY"

echo "==> Descargando imagen $IMAGE_URI"
docker pull "$IMAGE_URI"

echo "==> Reemplazando contenedor $CONTAINER_NAME"
docker stop "$CONTAINER_NAME" 2>/dev/null || true
docker rm "$CONTAINER_NAME" 2>/dev/null || true

docker run -d \
  --name "$CONTAINER_NAME" \
  --restart unless-stopped \
  -p "${HOST_PORT}:8080" \
  "$IMAGE_URI"

docker image prune -f
echo "==> Despliegue completado: http://<EC2-public-ip>:${HOST_PORT}"

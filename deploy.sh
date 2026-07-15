#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:-}" 
VERSION="${2:-}" 
IMAGE_REGISTRY="${3:-}" 
LOG_FILE="${LOG_FILE:-./logs/deploy.log}"
RELEASE_NAME="${RELEASE_NAME:-health-api}"
NAMESPACE="${NAMESPACE:-default}"
HELM_CHART="${HELM_CHART:-./helm/backend}"

mkdir -p "$(dirname "$LOG_FILE")"
: > "$LOG_FILE"

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

cleanup() {
  local exit_code=$?
  if [[ $exit_code -ne 0 ]]; then
    log "Deployment failed. Rolling back previous release if present."
    if helm status "$RELEASE_NAME" -n "$NAMESPACE" >/dev/null 2>&1; then
      helm rollback "$RELEASE_NAME" "$NAMESPACE" --wait --timeout 5m >/dev/null 2>&1 || true
    fi
  fi
  exit "$exit_code"
}
trap cleanup EXIT

validate_input() {
  if [[ -z "$ENVIRONMENT" || -z "$VERSION" || -z "$IMAGE_REGISTRY" ]]; then
    log "Usage: ./deploy.sh <environment> <version> <image_registry>"
    exit 1
  fi
  if ! command -v kubectl >/dev/null 2>&1; then
    log "kubectl is required"
    exit 1
  fi
  if ! command -v helm >/dev/null 2>&1; then
    log "helm is required"
    exit 1
  fi
  if [[ "$ENVIRONMENT" != "dev" && "$ENVIRONMENT" != "staging" && "$ENVIRONMENT" != "prod" ]]; then
    log "Environment must be one of: dev, staging, prod"
    exit 1
  fi
}

preflight() {
  log "Validating Helm chart"
  helm lint "$HELM_CHART" >/dev/null
  kubectl config current-context >/dev/null
}

deploy() {
  log "Deploying version $VERSION to $ENVIRONMENT"
  helm upgrade --install "$RELEASE_NAME" "$HELM_CHART" \
    --namespace "$NAMESPACE" \
    --create-namespace \
    --set image.repository="$IMAGE_REGISTRY" \
    --set image.tag="$VERSION" \
    --set environment="$ENVIRONMENT" \
    --wait --timeout 10m
}

validate_input
preflight
deploy
log "Deployment completed successfully"

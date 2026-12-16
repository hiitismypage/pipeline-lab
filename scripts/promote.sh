#!/usr/bin/env bash
set -euo pipefail

readonly REGISTRY="localhost:8081"
readonly IMAGE="pipeline-lab"
readonly GHCR_OWNER="hiitismypage"
readonly STAGING_REPO="docker-staging-local"
readonly RELEASE_REPO="docker-release-local"

usage() {
  echo "usage: $(basename "$0") <version>"
  echo "pushes the image to staging and promotes a copy to release"
}

check_tools() {
  local tool
  for tool in docker jf; do
    if ! command -v "$tool" >/dev/null; then
      echo "error: $tool not found" >&2
      exit 2
    fi
  done
}

main() {
  if [[ $# -ne 1 ]]; then
    usage >&2
    exit 1
  fi
  if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    usage
    exit 0
  fi

  local version="$1"
  local source_image="${REGISTRY}/docker/${GHCR_OWNER}/${IMAGE}:${version}"
  local staging_image="${REGISTRY}/${STAGING_REPO}/${IMAGE}:${version}"

  check_tools
  docker pull --platform linux/amd64 "$source_image"
  docker tag "$source_image" "$staging_image"
  docker push "$staging_image"
  jf rt docker-promote "$IMAGE" "$STAGING_REPO" "$RELEASE_REPO" \
    --source-tag="$version" --copy=true
}

main "$@"

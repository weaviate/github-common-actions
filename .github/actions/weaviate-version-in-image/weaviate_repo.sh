#!/usr/bin/env bash
# Prints the Docker Hub repo that has a Weaviate image tag:
#
#   weaviate_repo.sh 1.41.0               prints semitechnologies/weaviate
#   weaviate_repo.sh 1.42.0-dev-61bce21   prints semitechnologies/weaviate-dev
#
# Releases are in semitechnologies/weaviate, branch and PR images in weaviate-dev. Branch
# and PR images from before weaviate-dev existed are only in the release repo, so a tag
# that weaviate-dev does not have falls back to it. For a tag that is not a release,
# WEAVIATE_REPO overrides the lookup.
set -euo pipefail

tag="${1:?usage: weaviate_repo.sh <image tag>}"
release_tag='^(latest|[0-9]+\.[0-9]+\.[0-9]+(-(alpha|beta|rc)\.?[0-9]+)?)$'

if [[ "$tag" =~ $release_tag ]]; then
  echo "semitechnologies/weaviate"
  exit 0
fi
if [ -n "${WEAVIATE_REPO:-}" ]; then
  echo "$WEAVIATE_REPO"
  exit 0
fi

url="https://hub.docker.com/v2/repositories/semitechnologies/weaviate-dev/tags/$tag"
status=$(curl -s -o /dev/null -w '%{http_code}' --retry 5 --retry-delay 2 --retry-all-errors --max-time 20 "$url") || true
case "$status" in
  200) echo "semitechnologies/weaviate-dev" ;;
  404) echo "semitechnologies/weaviate" ;;
  *)
    # Guessing here could test an old image, such as the last nightly of the release repo.
    echo "Cannot tell which repo has $tag: HTTP $status from $url" >&2
    exit 1
    ;;
esac

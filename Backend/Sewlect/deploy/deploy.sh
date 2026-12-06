#!/usr/bin/env bash
set -euo pipefail

readonly COMPOSE_FILE=compose.prod.yaml
readonly ENV_FILE=.env.prod
readonly TAG_FILE=.deployed-tag
readonly TAG_PATTERN='^[0-9a-f]{40}$'

cd "$(dirname "$0")"

if [[ $# -ne 1 || ! $1 =~ $TAG_PATTERN ]]; then
    echo "Usage: $0 <tag>: the tag must be a 40-character lowercase commit sha" >&2
    exit 2
fi
readonly new_tag=$1

compose() {
    local tag=$1
    shift
    SEWLECT_IMAGE_TAG=$tag docker compose -f "$COMPOSE_FILE" --env-file "$ENV_FILE" "$@"
}

bring_up() {
    local tag=$1
    compose "$tag" pull app && compose "$tag" up -d --wait --wait-timeout 300
}

previous_tag=""
if [[ -f $TAG_FILE ]]; then
    previous_tag=$(<"$TAG_FILE")
    if [[ ! $previous_tag =~ $TAG_PATTERN ]]; then
        echo "Ignoring $TAG_FILE: '$previous_tag' is not a commit sha" >&2
        previous_tag=""
    fi
fi

echo "Deploying $new_tag"
if bring_up "$new_tag"; then
    echo "$new_tag" >"$TAG_FILE"
    docker image prune -f
    echo "Deployed $new_tag"
    exit 0
fi

echo "Deploy of $new_tag failed. Last 100 lines of the app log:" >&2
compose "$new_tag" logs --no-color --tail 100 app >&2 || true

if [[ -z $previous_tag || $previous_tag == "$new_tag" ]]; then
    echo "No previous deployment to roll back to" >&2
    exit 1
fi

echo "Rolling back to $previous_tag" >&2
if bring_up "$previous_tag"; then
    echo "Rolled back to $previous_tag; $new_tag is not deployed" >&2
else
    echo "Rollback to $previous_tag failed too; check docker compose ps and the logs" >&2
fi
exit 1

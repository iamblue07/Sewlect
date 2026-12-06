#!/usr/bin/env bash
set -euo pipefail

readonly COMPOSE_FILE=compose.prod.yaml
readonly ENV_FILE=.env.prod
readonly TAG_FILE=.deployed-tag
readonly BACKUP_DIR=backups
readonly RETENTION=7d

cd "$(dirname "$0")"

image_tag=unused
if [[ -f $TAG_FILE ]]; then
    image_tag=$(<"$TAG_FILE")
fi

compose() {
    SEWLECT_IMAGE_TAG=$image_tag docker compose -f "$COMPOSE_FILE" --env-file "$ENV_FILE" "$@"
}

rclone_run() {
    compose --profile backup run --rm --no-TTY --user "$(id -u):$(id -g)" backup -q "$@"
}

interpolated=$(compose config --environment)

env_value() {
    sed -n "s/^$1=//p" <<<"$interpolated" | tail -n 1
}

missing=()
for key in BACKUP_R2_BUCKET BACKUP_R2_ACCESS_KEY_ID BACKUP_R2_SECRET_ACCESS_KEY R2_S3_API; do
    if [[ -z $(env_value "$key") ]]; then
        missing+=("$key")
    fi
done
if ((${#missing[@]} > 0)); then
    echo "Backup not run: ${missing[*]} empty in $ENV_FILE" >&2
    exit 1
fi
bucket=$(env_value BACKUP_R2_BUCKET)
db_user=$(env_value DB_USER)
db_name=$(env_value DB_NAME)

mkdir -p "$BACKUP_DIR"
name="sewlect-$(date -u +%Y%m%dT%H%M%SZ).dump"
file="$BACKUP_DIR/$name"
trap 'rm -f "$file"' EXIT

compose exec -T postgres pg_dump -Fc -U "$db_user" -d "$db_name" >"$file"

if [[ ! -s $file ]]; then
    echo "Backup not uploaded: $name is empty" >&2
    exit 1
fi
if ! contents=$(compose exec -T postgres pg_restore --list <"$file"); then
    echo "Backup not uploaded: pg_restore cannot read $name" >&2
    exit 1
fi
if ! grep -q 'TABLE DATA public products ' <<<"$contents"; then
    echo "Backup not uploaded: $name has no products data" >&2
    exit 1
fi

size=$(numfmt --to=iec "$(stat -c %s "$file")")
rclone_run copyto "/backups/$name" "r2:$bucket/$name"
rm -f "$file"
rclone_run delete --min-age "$RETENTION" "r2:$bucket"

echo "Uploaded $name ($size) to $bucket; deleted backups older than $RETENTION"

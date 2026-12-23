#!/bin/sh
# Agent が起動する。S3 の鍵が入れ替わると、Litestream ごと再起動する。
set -eu
export SSL_CERT_FILE=/etc/openbao/vikunja-trust.crt
CASDOOR_NB_ADDR="$RCLONE_NB_ADDR" NBTCP_TLS_NAME=rclone.netbird.cloud NBTCP_TLS_CA="$SSL_CERT_FILE" nbtcp --check
# 復元元が無いときは失敗して止まる（空の DB で起動しない）
litestream restore -config /etc/litestream.yml -if-db-not-exists "$VIKUNJA_DATABASE_PATH"
exec litestream replicate -config /etc/litestream.yml -exec /app/gate

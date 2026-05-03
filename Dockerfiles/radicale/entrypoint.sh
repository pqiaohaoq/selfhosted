#!/bin/sh
set -e

chown -R radicale:radicale /data

su-exec radicale:radicale htpasswd -BbC 12 -c /data/users "${RADICALE_USERNAME}" "${RADICALE_PASSWORD}"

cat > /tmp/radicale_config <<EOF
[server]
hosts = 0.0.0.0:5232

[auth]
type = htpasswd
htpasswd_filename = /data/users
htpasswd_encryption = bcrypt

[storage]
filesystem_folder = /data/collections

[web]
type = ${RADICALE_WEB_TYPE:-internal}

[rights]
type = ${RADICALE_RIGHTS_TYPE:-owner_only}
EOF

exec su-exec radicale:radicale "$@" --config /tmp/radicale_config

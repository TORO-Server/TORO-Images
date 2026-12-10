#!/bin/bash
# avahi-daemon の試験: 試験用の名前の設定で起動し、起動の完了まで進むこと
# 本番の avahi-daemon は管理者権限で動く (名前の広告に要る) ため、この試験も管理者権限で動かす
set -euo pipefail
image=$1
work=$(mktemp -d)
trap 'docker rm -f smoke-avahi >/dev/null 2>&1 || true' EXIT
cat > "$work/avahi-daemon.conf" <<'EOF'
[server]
host-name=smoke
domain-name=local
enable-dbus=no
use-ipv4=yes
use-ipv6=yes

[wide-area]
enable-wide-area=no

[publish]
publish-addresses=yes
publish-hinfo=no
publish-workstation=no
publish-domain=no

[reflector]
enable-reflector=no
EOF
docker run -d --name smoke-avahi -v "$work/avahi-daemon.conf:/etc/avahi/avahi-daemon.conf:ro" "$image"
for _ in $(seq 1 30); do
    if docker logs smoke-avahi 2>&1 | grep -q 'Server startup complete'; then break; fi
    sleep 1
done
docker logs smoke-avahi 2>&1 | tail -n 5
docker logs smoke-avahi 2>&1 | grep -q 'Host name is smoke.local'
test "$(docker inspect -f '{{.State.Running}}' smoke-avahi)" = true
echo "avahi OK"

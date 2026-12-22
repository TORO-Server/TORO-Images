# LAN の中への名前の広告 (mDNS) に使う avahi-daemon。公式のイメージが無いため、Ubuntu の公式のパッケージをそのまま使う
FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd
LABEL org.opencontainers.image.source=https://github.com/TORO-Server/TORO-Images
# 0.8-13ubuntu6.3 より古い版には CVE-2024-52616 と CVE-2026-59987 の修正が無い。古い版が入ったら作るのを止める
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends avahi-daemon \
 && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' avahi-daemon)" ge 0.8-13ubuntu6.3 \
 && rm -rf /var/lib/apt/lists/*
# 広告する名前などの設定は、このイメージには入れない。使う側が /etc/avahi/avahi-daemon.conf を差し込む
CMD ["avahi-daemon", "--no-drop-root", "--no-chroot", "-f", "/etc/avahi/avahi-daemon.conf"]

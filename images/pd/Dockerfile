# PD。公式の pd-server だけを、シェルの無いイメージに載せる (pd-ctl と pd-recover は入れない。要るときは公式のイメージで動かす)。
# tikv / tidb と同じ版にする。上げ方は images/README.md
FROM pingcap/pd:v7.5.8@sha256:a8e77aba96f6fa30381f71858559a6e67d35ae998feecff96dcef8662f552e17 AS upstream

FROM debian:13-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979 AS strip
RUN apt-get update && apt-get install -y --no-install-recommends binutils
COPY --from=upstream /pd-server /pd-server
# デバッグ情報だけを落とす (関数の名前は残すので、スタックトレースは読める)
RUN strip --strip-debug /pd-server

# glibc が要る (cgo)。OpenSSL は使わない
FROM gcr.io/distroless/base-nossl-debian13:nonroot@sha256:a6d287ece9070d33e24682f426e24c95f3ee30ca5a5ffc0826d6be87aba0441b
LABEL org.opencontainers.image.source=https://github.com/TORO-Server/TORO-Images
# 土台の既定は /home/nonroot (持ち主だけが入れる)。どの uid で動かしてもよいように、作業場所は / にする
WORKDIR /
COPY --from=strip /pd-server /pd-server
EXPOSE 2379 2380
ENTRYPOINT ["/pd-server"]

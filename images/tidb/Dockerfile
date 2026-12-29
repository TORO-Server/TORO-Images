# TiDB。公式の実行ファイルだけを、シェルの無いイメージに載せる (公式は Rocky Linux と dnf で 230 MB を足している)。
# pd / tikv と同じ版にする。上げ方は images/README.md
FROM pingcap/tidb:v7.5.8@sha256:e0e06d0ba946966eedfaf704b1cb56cf12767c41e8894592f2a53bc5e1eb28f4 AS upstream

FROM debian:13-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979 AS strip
RUN apt-get update && apt-get install -y --no-install-recommends binutils
COPY --from=upstream /tidb-server /tidb-server
# デバッグ情報だけを落とす (関数の名前は残すので、スタックトレースは読める)
RUN strip --strip-debug /tidb-server

# glibc が要る (cgo)。OpenSSL は使わない
FROM gcr.io/distroless/base-nossl-debian13:nonroot@sha256:a6d287ece9070d33e24682f426e24c95f3ee30ca5a5ffc0826d6be87aba0441b
LABEL org.opencontainers.image.source=https://github.com/TORO-Server/TORO-Images
# 土台の既定は /home/nonroot (持ち主だけが入れる)。どの uid で動かしてもよいように、作業場所は / にする
WORKDIR /
COPY --from=strip /tidb-server /tidb-server
EXPOSE 4000
ENTRYPOINT ["/tidb-server"]

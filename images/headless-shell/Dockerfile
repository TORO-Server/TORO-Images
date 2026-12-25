# crime-buster が地図を撮るための Chromium (headless-shell)。公式のイメージから、動かすのに要るものだけを取り出す。
# 秘密も Docker のソケットも持たせない。外へつながらない内部のネットワークだけに置く (サンドボックスが使えないので、閉じ込めはコンテナで行う)
FROM chromedp/headless-shell:160.0.8195.19@sha256:d37e2e4618c3c2616e71c17a22df2689c5c22ce526972fb759b60d009251832b AS upstream
RUN set -eu; \
    mkdir -p /out/headless-shell; \
    cd /headless-shell; \
    cp -a headless-shell headless_command_resources.pak headless_lib_data.pak headless_lib_strings.pak \
       libEGL.so libGLESv2.so libvk_swiftshader.so libvulkan.so.1 vk_swiftshader_icd.json /out/headless-shell/; \
    cd /; \
    for p in libnspr4 libnss3 libexpat1 libsqlite3-0; do \
      dpkg -L "$p" | grep '\.so' | while read -r f; do [ -f "$f" ] && cp -a --parents "$f" /out/; done; \
    done; \
    cp -a --parents etc/fonts usr/share/fonts /out/

FROM golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
COPY headless-shell/run.go /src/run.go
COPY probe/probe.go /src/probe.go
RUN cd /src && CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o /chrome-run run.go \
 && CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o /probe probe.go

FROM gcr.io/distroless/cc-debian13:nonroot@sha256:147226966a55b5d45e282d5c504872f2b0abcc2ef2a3a7eba44f8e175f872bdd
LABEL org.opencontainers.image.source=https://github.com/TORO-Server/TORO-Images
# 土台の既定は /home/nonroot (持ち主だけが入れる)。どの uid で動かしてもよいように、作業場所は / にする
WORKDIR /
COPY --from=upstream /out/ /
COPY --from=build /chrome-run /chrome-run
COPY --from=build /probe /probe
ENV HOME=/tmp
EXPOSE 9222
HEALTHCHECK --interval=30s --timeout=4s --start-period=10s --retries=3 CMD ["/probe", "http://127.0.0.1:9223/json/version"]
ENTRYPOINT ["/chrome-run"]

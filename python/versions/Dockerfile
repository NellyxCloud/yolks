ARG         PYTHON_TAG=3.12-slim-bookworm
FROM        --platform=$TARGETOS/$TARGETARCH python:${PYTHON_TAG}

LABEL       author="Michael Parker" maintainer="Nellyx"
LABEL       org.opencontainers.image.source="https://github.com/NellyxCloud/yolks"
LABEL       org.opencontainers.image.licenses=MIT

RUN         apt update \
            && apt -y install git gcc g++ ca-certificates dnsutils curl iproute2 ffmpeg procps tini \
            && useradd -m -d /home/container container

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL  SIGINT

COPY        --chown=container:container ./entrypoint.sh /entrypoint.sh
RUN         chmod +x /entrypoint.sh
ENTRYPOINT  ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]

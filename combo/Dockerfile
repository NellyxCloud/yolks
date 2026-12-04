FROM        --platform=$TARGETOS/$TARGETARCH python:3.12-slim-bookworm

LABEL       author="Michael Parker" maintainer="Nellyx"
LABEL       org.opencontainers.image.source="https://github.com/NellyxCloud/yolks"
LABEL       org.opencontainers.image.licenses=MIT

# Node LTS copied from the official image instead of a tarball: both images are
# bookworm, so the binary links against the glibc already present.
COPY        --from=node:26-bookworm-slim /usr/local /usr/local

RUN         apt update \
            && apt -y install git gcc g++ ca-certificates dnsutils curl iproute2 ffmpeg procps tini unzip \
            && useradd -m -d /home/container container

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL  SIGINT

COPY        --chown=container:container ./entrypoint.sh /entrypoint.sh
RUN         chmod +x /entrypoint.sh
ENTRYPOINT  ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]

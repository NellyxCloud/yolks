ARG         NODE_TAG=22-bookworm-slim
FROM        --platform=$TARGETOS/$TARGETARCH node:${NODE_TAG}

LABEL       author="Michael Parker" maintainer="Nellyx"
LABEL       org.opencontainers.image.source="https://github.com/NellyxCloud/yolks"
LABEL       org.opencontainers.image.licenses=MIT

# No `npm install -g npm@latest`: each Node line ships the npm it supports, and
# the newest npm refuses to run on the older ones.
RUN         apt update \
            && apt -y install \
                ffmpeg iproute2 git sqlite3 libsqlite3-dev python3 python3-dev \
                ca-certificates dnsutils tzdata zip tar curl build-essential \
                libtool iputils-ping libnss3 tini \
            && useradd -m -d /home/container container

# The 5/19 egg startup compares MAIN_FILE against the literal "*.js", so every
# server on it runs /usr/local/bin/ts-node, not node. Upstream ships these
# globally and the servers exist today because of it; dropping them would kill
# those servers on the next restart.
RUN         npm install --global ts-node typescript tsx

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL  SIGINT

COPY        --chown=container:container ./entrypoint.sh /entrypoint.sh
RUN         chmod +x /entrypoint.sh
ENTRYPOINT  ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]

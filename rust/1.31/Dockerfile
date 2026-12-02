FROM        --platform=$TARGETOS/$TARGETARCH debian:12-slim

LABEL       author="Nellyx" maintainer="Nellyx"
LABEL       org.opencontainers.image.source="https://github.com/NellyxCloud/yolks"
LABEL       org.opencontainers.image.licenses=MIT

# Upstream dropped this directory and its `rust:1.31-slim` base sits on an
# archived Debian release, so apt fails there. Installing the toolchain through
# rustup on a current base keeps what the tag promises (Rust 1.31.0) buildable.
ENV         DEBIAN_FRONTEND=noninteractive \
            RUSTUP_HOME=/usr/local/rustup \
            CARGO_HOME=/usr/local/cargo \
            PATH=/usr/local/cargo/bin:$PATH

RUN         apt-get update \
            && apt-get install -y --no-install-recommends \
                ca-certificates curl gcc libc6-dev pkg-config git dnsutils iproute2 tini \
            && curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
                | sh -s -- -y --profile minimal --default-toolchain 1.31.0 --no-modify-path \
            && chmod -R a+w /usr/local/cargo /usr/local/rustup \
            && useradd -m -d /home/container -s /bin/bash container \
            && rm -rf /var/lib/apt/lists/*

USER        container
ENV         USER=container HOME=/home/container

WORKDIR     /home/container

STOPSIGNAL  SIGINT

COPY        --chown=container:container ./../entrypoint.sh /entrypoint.sh
RUN         chmod +x /entrypoint.sh
ENTRYPOINT  ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]

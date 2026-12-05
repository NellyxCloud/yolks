FROM        --platform=$TARGETOS/$TARGETARCH ghcr.io/nellyxcloud/yolks:debian

LABEL       author="Torsten Widmann" maintainer="Nellyx"
LABEL       org.opencontainers.image.source="https://github.com/NellyxCloud/yolks"
LABEL       org.opencontainers.image.licenses=MIT

ENV         DEBIAN_FRONTEND=noninteractive

# `-c 8.0` tracks the channel instead of a pinned patch: upstream scraped the
# download page and the 7.0 build broke whenever Microsoft edited the HTML.
RUN         apt update -y \
            && apt install -y apt-transport-https wget curl iproute2 libgdiplus tini \
            && wget https://dot.net/v1/dotnet-install.sh \
            && chmod +x dotnet-install.sh \
            && ./dotnet-install.sh -i /usr/share -c 8.0 \
            && ln -s /usr/share/dotnet /usr/bin/dotnet \
            && rm dotnet-install.sh

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL SIGINT

COPY        --chown=container:container ./../entrypoint.sh /entrypoint.sh
RUN         chmod +x /entrypoint.sh
ENTRYPOINT  ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]

FROM        --platform=$TARGETOS/$TARGETARCH ghcr.io/nellyxcloud/yolks:debian

LABEL       author="Torsten Widmann" maintainer="Nellyx"

ENV         DEBIAN_FRONTEND=noninteractive

# Pinned on purpose: upstream scraped the download page for the newest 7.0 SDK,
# which breaks whenever Microsoft edits the HTML. .NET 7 is EOL, so this is its
# last SDK.
RUN         apt update -y \
            && apt install -y apt-transport-https wget curl iproute2 libgdiplus tini \
            && wget https://dot.net/v1/dotnet-install.sh \
            && chmod +x dotnet-install.sh \
            && ./dotnet-install.sh -i /usr/share -v 7.0.410 \
            && ln -s /usr/share/dotnet /usr/bin/dotnet \
            && rm dotnet-install.sh

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

STOPSIGNAL SIGINT

COPY        --chown=container:container ./../entrypoint.sh /entrypoint.sh
RUN         chmod +x /entrypoint.sh
ENTRYPOINT    ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]

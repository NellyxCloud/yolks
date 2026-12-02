FROM        --platform=$TARGETOS/$TARGETARCH node:12-bullseye-slim

LABEL       author="Michael Parker" maintainer="Nellyx"

# add container user and set stop signal
RUN         useradd -m -d /home/container container
STOPSIGNAL  SIGINT

# Bullseye moved to archive.debian.org, so the sources the base image ships
# answer 404 and every apt install fails. The archive Release files are expired,
# which is what trusted=yes is for.
RUN         sed -i \
                -e 's|deb.debian.org/debian|archive.debian.org/debian|g' \
                -e 's|security.debian.org/debian-security|archive.debian.org/debian-security|g' \
                -e '/bullseye-updates/d' \
                -e 's|^deb |deb [trusted=yes] |' \
                /etc/apt/sources.list

RUN         apt update \
            && apt -y install \
                ffmpeg \
                iproute2 \
                git \
                sqlite3 \
                libsqlite3-dev \
                python3 \
                python3-dev \
                ca-certificates \
                dnsutils \
                tzdata \
                zip \
                tar \
                curl \
                build-essential \
                libtool \
                iputils-ping \
                libnss3 \
                tini

RUN         npm install --global npm@8.19.4 typescript@4.9.5 ts-node@10.9.2 @types/node@12

USER        container
ENV         USER=container HOME=/home/container
WORKDIR     /home/container

COPY        --chown=container:container ./../entrypoint.sh /entrypoint.sh
RUN         chmod +x /entrypoint.sh
ENTRYPOINT    ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]
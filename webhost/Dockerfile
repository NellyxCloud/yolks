FROM        --platform=$TARGETOS/$TARGETARCH nginx:mainline-trixie

LABEL       author="Michael Parker" maintainer="Nellyx"
LABEL       org.opencontainers.image.source="https://github.com/NellyxCloud/yolks"
LABEL       org.opencontainers.image.licenses=MIT

# trixie ships PHP 8.4 and this base tracks nginx mainline, so a rebuild picks
# up both without touching this file.
RUN         apt-get update \
            && apt-get install -y --no-install-recommends \
                php8.4-fpm php8.4-cli php8.4-mbstring php8.4-xml php8.4-curl \
                php8.4-zip php8.4-gd php8.4-sqlite3 php8.4-intl php8.4-bcmath \
                php8.4-mysql composer iproute2 tini curl git unzip ca-certificates \
            && rm -rf /var/lib/apt/lists/* \
            && printf 'upload_max_filesize = 512M\npost_max_size = 512M\n' > /etc/php/8.4/fpm/conf.d/99-nellyx.ini \
            && useradd -m -d /home/container -s /bin/bash container

COPY        --chown=root:root ./entrypoint.sh /entrypoint.sh
COPY        --chown=root:root ./composer-deps.sh /composer-deps.sh
RUN         chmod +x /entrypoint.sh /composer-deps.sh

WORKDIR     /home/container
STOPSIGNAL  SIGINT
ENTRYPOINT  ["/usr/bin/tini", "-g", "--"]
CMD         ["/entrypoint.sh"]

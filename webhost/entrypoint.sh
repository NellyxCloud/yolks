#!/bin/bash
cd /home/container || exit 1

# Make internal Docker IP address available to processes.
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP

PORT="${SERVER_PORT:-80}"
ROOT="${DOCUMENT_ROOT:-/home/container}"

# ROOT and the TLS paths are written into nginx.conf. A newline, a semicolon or
# a quote would close the directive and let a user inject config, so only a
# plain path survives.
plain_path() {
    [[ $1 =~ ^[A-Za-z0-9/._-]+$ ]]
}

case "$ROOT" in
    /home/container|/home/container/*) plain_path "$ROOT" || ROOT=/home/container ;;
    *) ROOT=/home/container ;;
esac
[ -d "$ROOT" ] || ROOT=/home/container

# Wings mounts the root filesystem read-only and only /tmp writable, so every
# file nginx and php-fpm write at runtime lives here. nginx is started with
# -c $RUN/nginx.conf below.
RUN=/tmp/nellyx-webhost
rm -rf "$RUN"
mkdir -p "$RUN"/client_body "$RUN"/proxy "$RUN"/fastcgi "$RUN"/uwsgi "$RUN"/scgi "$RUN"/sessions

if [ -n "${SSL_CERT:-}" ] && [ -n "${SSL_KEY:-}" ] && plain_path "$SSL_CERT" && plain_path "$SSL_KEY" && [ -f "$SSL_CERT" ] && [ -f "$SSL_KEY" ]; then
    LISTEN="listen $PORT ssl;"
    TLS="http2 on;
    ssl_certificate $SSL_CERT;
    ssl_certificate_key $SSL_KEY;
    ssl_protocols TLSv1.2 TLSv1.3;"
else
    LISTEN="listen $PORT;"
    TLS=""
fi

# Under Wings the container already runs as the node user; only when started as
# root (plain docker run) do the workers have to be dropped explicitly.
FPM_ARGS=()
if [ "$(id -u)" = "0" ]; then
    NGINX_USER="user container;"
    FPM_USER="user = container
group = container"
    # A node with Wings' rootless mode sets container_uid 0 and mounts its own
    # /etc/passwd, so `container` resolves to uid 0 here. php-fpm exits with
    # "please specify user and group other than root" unless -R is passed; the
    # container is already root, so this does not widen what it can do.
    if [ "$(id -u container 2>/dev/null)" = "0" ]; then
        FPM_ARGS+=(-R)
    fi
else
    NGINX_USER=""
    FPM_USER=""
fi

cat > "$RUN/php-fpm.conf" <<EOF
[global]
error_log = /proc/self/fd/2
daemonize = no

[www]
$FPM_USER
listen = $RUN/php-fpm.sock
listen.mode = 0666
pm = dynamic
pm.max_children = 8
pm.start_servers = 2
pm.min_spare_servers = 1
pm.max_spare_servers = 3
php_admin_value[error_log] = /proc/self/fd/2
php_admin_flag[log_errors] = on
php_value[session.save_path] = $RUN/sessions
php_value[upload_tmp_dir] = /tmp
EOF

cat > "$RUN/nginx.conf" <<EOF
$NGINX_USER
pid $RUN/nginx.pid;
error_log /dev/stderr warn;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    access_log /dev/stdout;
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    server_tokens off;
    client_max_body_size 512m;

    gzip on;
    gzip_vary on;
    gzip_comp_level 5;
    gzip_min_length 256;
    gzip_proxied any;
    gzip_types text/plain text/css text/xml application/json application/javascript application/xml+rss application/atom+xml image/svg+xml;

    client_body_temp_path $RUN/client_body;
    proxy_temp_path $RUN/proxy;
    fastcgi_temp_path $RUN/fastcgi;
    uwsgi_temp_path $RUN/uwsgi;
    scgi_temp_path $RUN/scgi;

    server {
        $LISTEN
        $TLS
        server_name _;
        root $ROOT;
        index index.php index.html index.htm;

        add_header X-Content-Type-Options nosniff always;
        add_header X-Frame-Options SAMEORIGIN always;
        add_header Referrer-Policy strict-origin-when-cross-origin always;

        # The server root is the webroot, so dotfiles (.env, .git) must not be
        # downloadable.
        location ~ /\. {
            deny all;
        }

        # A certificate or key left in the webroot would be served as a file.
        location ~* \.(?:pem|key|crt)$ {
            deny all;
        }

        location ~* \.(?:css|js|mjs|jpg|jpeg|png|gif|webp|avif|svg|ico|woff2?|ttf|eot)$ {
            expires 30d;
            access_log off;
            try_files \$uri =404;
        }

        location / {
            try_files \$uri \$uri/ /index.php?\$query_string;
        }

        location ~ \.php\$ {
            include /etc/nginx/fastcgi_params;
            fastcgi_pass unix:$RUN/php-fpm.sock;
            fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
            fastcgi_param SERVER_PORT $PORT;
            fastcgi_param HTTPS \$https if_not_empty;
        }
    }
}
EOF

php-fpm8.4 "${FPM_ARGS[@]}" -y "$RUN/php-fpm.conf" &

# nginx answers 502 until the socket exists, and on a loaded node php-fpm takes
# a few seconds to bind it.
for _ in $(seq 1 30); do
    [ -S "$RUN/php-fpm.sock" ] && break
    sleep 0.5
done
[ -S "$RUN/php-fpm.sock" ] || echo "php-fpm did not start, requests will answer 502" >&2

# Dependencies are installed once by the egg's install script, but the panel can
# ask for more on start through ADDITIONAL_COMPOSER_MODULES / FORCE_INSTALL.
# A broken package reports here instead of keeping nginx from booting.
/composer-deps.sh "$ROOT" || echo "composer install failed, serving the current vendor/" >&2

# The startup command is fixed by this image. The egg's startup field is
# informational: running STARTUP here would let a user open a shell in the panel
# console by setting /bin/bash or /bin/ash.
printf "\033[1m\033[33mnodo@nellyx~ \033[0m"
echo "nginx -c $RUN/nginx.conf -g 'daemon off;'"
echo "ready"
exec nginx -c "$RUN/nginx.conf" -g 'daemon off;'

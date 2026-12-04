#!/bin/bash
cd /home/container || exit 1

# Make internal Docker IP address available to processes.
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP

PORT="${SERVER_PORT:-80}"
ROOT="${DOCUMENT_ROOT:-/home/container/public}"
[ -d "$ROOT" ] || ROOT=/home/container

# Wings mounts the root filesystem read-only and only /tmp writable, so every
# file nginx and php-fpm write at runtime lives here. The egg's startup points
# nginx at $RUN/nginx.conf.
RUN=/tmp/nellyx-webhost
rm -rf "$RUN"
mkdir -p "$RUN"/client_body "$RUN"/proxy "$RUN"/fastcgi "$RUN"/uwsgi "$RUN"/scgi "$RUN"/sessions

cat > "$RUN/php-fpm.conf" <<EOF
[global]
error_log = /proc/self/fd/2
daemonize = no

[www]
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
    keepalive_timeout 65;
    client_max_body_size 512m;
    client_body_temp_path $RUN/client_body;
    proxy_temp_path $RUN/proxy;
    fastcgi_temp_path $RUN/fastcgi;
    uwsgi_temp_path $RUN/uwsgi;
    scgi_temp_path $RUN/scgi;

    server {
        listen $PORT;
        server_name _;
        root $ROOT;
        index index.php index.html index.htm;

        location / {
            try_files \$uri \$uri/ /index.php?\$query_string;
        }

        location ~ \.php\$ {
            include /etc/nginx/fastcgi_params;
            fastcgi_pass unix:$RUN/php-fpm.sock;
            fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
            fastcgi_param SERVER_PORT $PORT;
        }
    }
}
EOF

php-fpm8.4 -y "$RUN/php-fpm.conf" &

# nginx answers 502 until the socket exists, and on a loaded node php-fpm takes
# a few seconds to bind it.
for _ in $(seq 1 30); do
    [ -S "$RUN/php-fpm.sock" ] && break
    sleep 0.5
done

# Convert all of the "{{VARIABLE}}" parts of the command into the expected shell
# variable format of "${VARIABLE}" before evaluating the string and automatically
# replacing the values.
PARSED=$(echo "$STARTUP" | sed -e 's/{{/${/g' -e 's/}}/}/g')

printf "\033[1m\033[33mnodo@nellyx~ \033[0m"
echo "$PARSED"
echo "ready"
# shellcheck disable=SC2086
eval "$PARSED"

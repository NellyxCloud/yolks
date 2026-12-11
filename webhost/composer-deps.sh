#!/bin/bash
# Installs Composer dependencies for the app in $1.
#
# Called from the egg's install script (a failure must fail the install) and from
# the runtime entrypoint (a failure must not stop the site from booting), so it
# exits non-zero and lets the caller decide what to do with it.
set -u
app="${1:?usage: composer-deps.sh <app-dir>}"
cd "$app" || exit 1

[ -f composer.json ] || exit 0

# Root is the normal user inside these containers (Wings' install container, and
# nodes configured with container_uid 0), and COMPOSER_HOME defaults to /root,
# which is read-only under Wings. The cache must not land in the webroot either.
export COMPOSER_ALLOW_SUPERUSER=1
export COMPOSER_HOME="${COMPOSER_HOME:-/tmp/composer}"
mkdir -p "$COMPOSER_HOME"

force="${FORCE_INSTALL:-0}"
modules="${ADDITIONAL_COMPOSER_MODULES:-}"
modules="${modules//,/ }"

declared() {
    php -r '
        $j = json_decode(file_get_contents("composer.json"), true);
        exit(isset($j["require"][$argv[1]]) || isset($j["require-dev"][$argv[1]]) ? 0 : 1);
    ' "$1"
}

# Only packages that composer.json does not declare yet are required, so a boot
# with the variable already applied does not touch the network.
for module in $modules; do
    declared "$module" && continue
    composer require --no-interaction --no-progress --no-ansi "$module" || exit 1
done

# The panel renders this as a switch and sends 1/0; the other spellings are for
# people setting it by hand through the API or the container environment.
case "${force,,}" in
    1|true|yes)
        composer install --no-interaction --no-progress --no-ansi || exit 1
        ;;
    *)
        if [ ! -d vendor ]; then
            composer install --no-interaction --no-progress --no-ansi || exit 1
        fi
        ;;
esac

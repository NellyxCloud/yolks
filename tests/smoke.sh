#!/bin/sh
# Runs the demo of one language against a published yolks image, the same way
# Wings does: the image's own entrypoint evaluates STARTUP inside
# /home/container. A tag without a demo fails loudly instead of passing.
set -eu

tag="${1:?usage: smoke.sh <tag> [image]}"
image="${2:-ghcr.io/nellyxcloud/yolks:$tag}"

case "$tag" in
	nodejs_*|node_lts_python_3.12) lang=node ;;
	bun_*) lang=bun ;;
	python_*) lang=python ;;
	java_*) lang=java ;;
	rust_*) lang=rust ;;
	dotnet_*) lang=dotnet ;;
	webhost) lang=webhost ;;
	*) echo "no demo for $tag" >&2; exit 1 ;;
esac

case "$lang" in
	node)    start='node server.js'; port=3000 ;;
	bun)     start='bun server.ts'; port=3000 ;;
	python)  start='python server.py'; port=8000 ;;
	java)    start='java Server.java'; port=8080 ;;
	rust)    start='rustc server.rs -o /tmp/demo && /tmp/demo'; port=8080 ;;
	dotnet)  start='dotnet run --project .'; port=8080 ;;
	webhost) start='true'; port=8080 ;;
esac

# The demo is copied out of the checkout: dotnet writes bin/obj next to the
# project and the image runs as an unprivileged user, so the mount must be
# writable by it.
tmpdir="$(mktemp -d)"
name="yolks-smoke-$tag"
cleanup() {
	docker rm -f "$name" >/dev/null 2>&1 || true
	# The container creates files as its own uid, so it is the one that has to
	# delete them; rm on the host fails when the CI runner is not root.
	docker run --rm --entrypoint sh -v "$tmpdir:/w" "$image" \
		-c 'rm -rf /w/* /w/.[!.]*' >/dev/null 2>&1 || true
	rmdir "$tmpdir" 2>/dev/null || true
}
trap cleanup EXIT

docker rm -f "$name" >/dev/null 2>&1 || true
cp -r "$(dirname "$0")/demos/$lang/." "$tmpdir"
chmod -R a+rwX "$tmpdir"

docker run -d --name "$name" \
	-v "$tmpdir:/home/container" \
	-e "STARTUP=$start" \
	-e "PORT=$port" \
	-e "SERVER_PORT=$port" \
	-p "127.0.0.1:$port:$port" \
	"$image" >/dev/null

for _ in $(seq 1 120); do
	if body=$(curl -fsS "http://127.0.0.1:$port/health" 2>/dev/null); then
		if echo "$body" | grep -Eq "\"runtime\"[[:space:]]*:[[:space:]]*\"$lang\""; then
			echo "$tag responde /health como $lang"
			exit 0
		fi
		echo "$tag respondió /health con algo inesperado: $body" >&2
		exit 1
	fi
	sleep 1
done

echo "$tag no respondió en :$port/health; log del contenedor:" >&2
docker logs "$name" >&2
exit 1

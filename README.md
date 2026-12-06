# yolks

Runtime images for Nellyx game servers. Fork of [pelican-eggs/yolks](https://github.com/pelican-eggs/yolks)
(originally `parkervcp/yolks`), reduced to the tags our egg catalog actually uses
and published to our own registry so the catalog never depends on a third-party
namespace that can disappear.

Images: `ghcr.io/nellyxcloud/yolks:<tag>`

| Tag | Used by |
| - | - |
| `java_25` | every Minecraft egg (Vanilla, Paper, Purpur, Fabric, Quilt, Sponge, NeoForge, Forge…) |
| `debian` | Go, generic Debian-based eggs, and `dotnet_7` as its base |
| `nodejs_18` `nodejs_20` `nodejs_22` `nodejs_24` `nodejs_26` | Node LTS, picked per egg |
| `python_3.7` … `python_3.15` | Python, picked per egg |
| `node_lts_python_3.12` | Node 26 LTS + Python 3.12 in one image |
| `webhost` | nginx mainline + PHP 8.4 (own egg, `eggs/webhost.json`) |
| `rust_latest` | Rust, `stable` toolchain |
| `rust_1.31` | legacy, kept for servers pinned to it |
| `nodejs_12` | legacy, kept for servers pinned to it |
| `bun_canary` `bun_latest` | Bun, channel picked per egg |
| `voice_mumble` | Mumble |
| `dotnet_7` `dotnet_8` | Vintage Story, picked per egg |

The eggs our panel actually runs live in `eggs/prod/` (see its README). They are
the production eggs with `docker_images` repointed here, nothing else.

The versioned Node and Python tags share one Dockerfile per family and take the
upstream base as a build argument, so adding a version is a matrix line, not a
copied directory. `nodejs_12` stays separate because it needs the archived
Debian bullseye sources.

## Runtime contract

Eggs depend on these and they must not change:

- user `container` (uid 1000, home `/home/container`)
- `WORKDIR /home/container`
- entrypoint at `/entrypoint.sh`, launched through `tini`
- `STARTUP` parsed from `{{VARIABLE}}` to `${VARIABLE}`
- `INTERNAL_IP` exported before the command runs

Renaming these breaks every server already installed. Branding lives in the
entrypoint prompt (`nodo@nellyx~`) and the OCI labels, nothing else.

## Not the runtime catalog

This repository is not what `NellyxAgent` runs. Application runtimes (Node, Bun,
Python, Deno, Go, PHP, static) live in
[`NellyxCloud/runtimes`](https://github.com/NellyxCloud/runtimes) and follow a
different contract: uid 1000, `/home/nellyx/app`, `PORT`, `INSTALL_COMMAND`.
Mixing the two breaks the service — an image from here has no
`nellyx-entrypoint` and never reads `PORT`.

## Builds

`.github/workflows/images.yml` builds and pushes on every change to a tag
directory and rebuilds everything weekly (Mondays 04:00 UTC) so base-image
security updates land without a commit. `debian` builds first because
`dotnet_7` and `dotnet_8` build from it.

`.github/workflows/webhost.yml` is separate and runs daily: the image follows
`nginx:mainline-trixie` and Debian trixie's `php8.4-*` packages, so every
rebuild is a security update.

## webhost

`ghcr.io/nellyxcloud/yolks:webhost` runs nginx mainline and PHP 8.4 FPM in one
container. Wings mounts the root filesystem read-only, so on boot
`/entrypoint.sh` generates the vhost, the php-fpm pool and every temp path under
`/tmp/nellyx-webhost` — outside the server folder, so the file manager never
shows them — starts php-fpm and execs nginx.

The startup command is fixed by the image and `STARTUP` is not evaluated. The
egg's startup field is informational: a user who sets `/bin/bash` or `/bin/ash`
there gets the same nginx as everyone else, not a shell in the panel console.

The server root is the webroot: uploaded files land where nginx serves them, and
`DOCUMENT_ROOT` (Startup tab) points it at a subfolder when the app needs one.
Dotfiles and `*.pem` / `*.key` / `*.crt` are refused, static assets get gzip and
a 30-day cache, and setting `SSL_CERT` + `SSL_KEY` switches the listener to
HTTPS with http2. The egg in `eggs/webhost.json` is the matching contract.

Multi-arch: `linux/amd64` and `linux/arm64`.

## Licence

MIT, see [LICENSE.md](LICENSE.md). The Dockerfiles and entrypoints are the work
of the original yolks authors; the `author` labels and the copyright headers in
the entrypoints are kept as attribution.

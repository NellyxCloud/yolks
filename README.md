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
| `nodejs_12` | Node.JS |
| `nodejs_18` `nodejs_20` `nodejs_22` `nodejs_24` `nodejs_26` | Node LTS, picked per egg |
| `python_3.7` … `python_3.15` | Python, picked per egg |
| `node_lts_python_3.12` | Node 26 LTS + Python 3.12 in one image |
| `webhost` | nginx mainline + PHP 8.4 (own egg, `eggs/webhost.json`) |
| `rust_1.31` | Rust |
| `bun_canary` | Bun |
| `voice_mumble` | Mumble |
| `dotnet_7` | Vintage Story |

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

## Builds

`.github/workflows/images.yml` builds and pushes on every change to a tag
directory and rebuilds everything weekly (Mondays 04:00 UTC) so base-image
security updates land without a commit. `debian` builds first because
`dotnet_7` builds from it.

`.github/workflows/webhost.yml` is separate and runs daily: the image follows
`nginx:mainline-trixie` and Debian trixie's `php8.4-*` packages, so every
rebuild is a security update.

## webhost

`ghcr.io/nellyxcloud/yolks:webhost` runs nginx mainline and PHP 8.4 FPM in one
container. Wings mounts the root filesystem read-only, so on boot
`/entrypoint.sh` generates the vhost, the php-fpm pool and every temp path under
`/tmp/nellyx-webhost`, serves `$DOCUMENT_ROOT` (default
`/home/container/public`, falling back to `/home/container`), starts php-fpm and
then evaluates `STARTUP`. The egg in `eggs/webhost.json` is the matching
contract (its startup points nginx at `/tmp/nellyx-webhost/nginx.conf`); import
it from the panel.

Multi-arch: `linux/amd64` and `linux/arm64`.

## Licence

MIT, see [LICENSE.md](LICENSE.md). The Dockerfiles and entrypoints are the work
of the original yolks authors; the `author` labels and the copyright headers in
the entrypoints are kept as attribution.

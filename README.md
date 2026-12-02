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
| `python_3.14` | Python |
| `nodejs_12` | Node.JS |
| `rust_1.31` | Rust |
| `bun_canary` | Bun |
| `voice_mumble` | Mumble |
| `dotnet_7` | Vintage Story |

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

Multi-arch: `linux/amd64` and `linux/arm64`.

## Licence

MIT, see [LICENSE.md](LICENSE.md). The Dockerfiles and entrypoints are the work
of the original yolks authors; the `author` labels and the copyright headers in
the entrypoints are kept as attribution.

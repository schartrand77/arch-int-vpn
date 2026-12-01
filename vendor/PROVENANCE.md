# Vendored source provenance

All runtime source is checked in; builds never refresh Binhex scripts from a branch.
Local modifications are tracked in this repository's history.

| Source | Revision | Included files | License |
| --- | --- | --- | --- |
| https://github.com/binhex/arch-base | f2fd4e6dea1407feeeeddb2487680ae933ee0e6d | init, Supervisor config, example startup script in `base/` | GPL-3.0; `arch-base/LICENSE` |
| https://github.com/binhex/scripts | 0c925dd6f3b60fff8d75a589ad83d995e9ffa4d7 | `base/helpers/utils.sh`, `dos2unix.sh` | GPL-3.0; `binhex-scripts/LICENSE` |
| https://github.com/Yelp/dumb-init | 89c1502b9d40b5cb4a844498b14d74ba1dd559bf (v1.2.5) | `dumb-init.c`, `VERSION.h` | MIT; `dumb-init/LICENSE` |

The image starts from the official Arch Linux image pinned by digest in Dockerfile.
Arch packages use signed live repositories and full upgrades. Builds record their
exact package versions at `/usr/share/maintenance/packages.txt`; package resolution
is not bit-for-bit reproducible across build dates. `boringtun-cli` is fixed to
0.7.1 and installed with its published Cargo.lock (`--locked`).

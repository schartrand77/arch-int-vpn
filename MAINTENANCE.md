# Maintaining the VPN base

This experimental fork builds from the official Arch Linux image, pinned by digest
in `Dockerfile`. It no longer pulls a Binhex base image, downloads mutable Binhex
build scripts, or calls Binhex release workflows. Original GPL-3.0 attribution is
retained; see `vendor/PROVENANCE.md` for the vendored runtime sources and licenses.

## Build and verify

Initial supported build target is **linux/amd64**. ARM64 is not validated and the
build intentionally rejects it. Arch packages retain signature verification and
use full system upgrades; package versions are recorded in the resulting image
at `/usr/share/maintenance/packages.txt`. Live package repositories mean two
builds on different dates can resolve different packages.

```bash
docker build -t maintenance/arch-int-vpn:dev .
bash tests/endpoint-resolution.sh
bash tests/image-smoke.sh
```

The resolver regression is offline and redirects host-file writes to temporary
fixtures. It verifies that PIA API addresses stay in the firewall allowlist while
OpenVPN uses only addresses for its current endpoint. It also covers custom
providers, multiple endpoints and literal-IP configurations.

The image smoke test has no network or credentials. It checks runtime commands,
shell syntax, provenance, retained signature verification and absence of the old
mutable download helpers. The application repo runs VPN startup failure checks.

## Build and publishing workflows

`Validate VPN base` builds and tests pushes and pull requests.
`Experimental VPN image` is a manual workflow. Its `publish` input defaults to
false. Publishing uses the repository's `GITHUB_TOKEN` and writes only `dev` and
`sha-<commit>` tags to `ghcr.io/schartrand77/arch-int-vpn`. No Docker Hub account,
personal token, upstream secrets or `latest` tag is required.

After reviewing a passing CI run, explicitly dispatch the manual workflow with
`publish=true` when a development image is wanted. Check GHCR package visibility
and repository permissions before expecting anonymous pulls.

## Maintenance gates

- Update the official Arch digest and boringtun-cli version deliberately; build,
  test and review package changes before promoting an image.
- Review vendored runtime updates as source changes with retained provenance.
- Test successful PIA connection, port forwarding, tunnel loss, reconnect and DNS
  behavior in an isolated application container before a production release.
- Do not claim support for untested providers, protocols or CPU architectures.
- A passing healthcheck or resolver regression alone does not establish leak protection.

No production Unraid container is modified by repository CI or these tests.

## PIA OpenVPN recovery

PIA uses a 10-second server poll timeout and OpenVPN's native retry rotation.
The watchdog restarts the client if the tunnel loses its active address or the
local DNS process stops. Each PIA session owns its port helper process group.
The down hook clears that group's state and the old IP and port markers.

For the default `NAME_SERVERS=1.1.1.1,1.0.0.1` pair, dnsmasq listens on
127.0.0.1 inside the container. It sends queries to both servers through
the tunnel with bounded retries. Other resolver lists retain their original
behavior. Initial VPN endpoint lookup still uses the host-provided resolver
before the tunnel starts. This change covers PIA OpenVPN on linux/amd64.

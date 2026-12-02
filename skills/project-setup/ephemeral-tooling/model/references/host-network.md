# Variant: host networking for the tooling container

The default compose network is a user-mode bridge (pasta/slirp4netns):
outbound from the container works, but the container is not in the
host's network namespace. Two workflow classes break under it:

- reaching LAN devices (the container does not sit at the host's network
  position)
- binding host loopback (an SSH reverse tunnel listening on 127.0.0.1
  lands inside the bridge netns, invisible to the host)

## The variant

`network_mode: host` on the tooling service. Under rootless podman this
gains no privilege: the "host" namespace is the unprivileged user's
own. What it trades: network isolation is lost — the container shares
the host's interfaces, host ports are shared, collisions become real.
What it buys: loopback binds and LAN reachability behave exactly as on
the host.

Use it when a recipe needs one of those two. The everyday quality loop
(lint, test, build) needs no netns — keep the bridge there. This
variant is the sanctioned alternative to adopting a second container
mechanism just for the network (a distrobox box for host netns: one
need, two mechanisms to maintain).

## What it is not

Published deployments never inherit it: the deployment contract keeps
host networking in dev variants with the engine quirk documented, and
the bridge with published ports in the published file (see
[deployment-contract.md](deployment-contract.md), Networking). Recipes
must stay netns-agnostic anyway — reach services by env-overridable
URL, never a hardcoded localhost, so the same recipe runs under either
namespace.

Validated example: `qw` (private repo) — LAN device access and an SSH
reverse tunnel bound on host loopback.

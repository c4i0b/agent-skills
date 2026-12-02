# Variant: the stateful build tree

"No state survives a run" governs session state. A 40-minute incremental
build is not cache to be proud of losing — it is the work. This variant
keeps sessions dying while the build tree persists. It only works
together with the model's path conventions: HOME must resolve to the
mount point.

## The pattern

- Bind-mount the build tree at its HOST path — the same path inside the
  container and on the host. Self-locating tools (scripts resolving
  their own location via expanduser) and git then agree with the host
  on every path.
- HOME points at the host home path, but only the needed subpaths of it
  are mounted (the tree itself, credential files). Everything else
  under HOME is container overlay that dies with the run — session
  caches (`~/.cache`, `~/.local`) still cannot accumulate.
- Git state lives in the tree and is shared with the host: host-side gh
  and push tooling see the same working tree, index and branches
  (credentials stay host-side per [credentials.md](credentials.md)).
- Build outputs and caches inside the tree persist through the bind; a
  clean checkout, not the next `compose run`, is the reset.

## Boundary

- What may persist: what the repo regenerates from its own inputs —
  build outputs, caches.
- What must not: session state. The moment unmounted HOME paths survive
  runs, the stale-session bugs the core principle kills come back. Keep
  the submount set minimal and deliberate.

Validated example: `qw` (private repo) — 40-minute incremental builds,
host-path tree and HOME, expanduser-locating tools.

---
name: ephemeral-tooling-migrate
description: Flow to migrate an EXISTING repo into the ephemeral tooling model (from distrobox, host tooling, venvs or ad-hoc containers). Read ephemeral-tooling-model, agent-docs and readme-shape first. Covers auditing the current environment, translating it, proving parity, and only then removing the old mechanism.
---

# Migrate: existing repo into the model

Read [curriculum.md](../model/references/curriculum.md) first — it is the
single reading list for both flows; skip the conditionals that do not
apply.

Work on a branch off an updated main. **Audit first, apply by tier** (the
validated adoption pattern: read-only inventory and gap report first, then
approved tiers only, never overwriting existing files without explicit
confirmation):

## Flow

1. **Audit the current environment (do not skip, change nothing)**:
   - Produce the gap report BEFORE any edit: per artifact, finding and
     proposed action with an invasiveness tier (1 docs-only / 2 AGENTS +
     missing docs / 3 dev policy and testing structure / 4 environment
     tooling and hooks / 5 modifying existing infrastructure). No tests in
     the repo: cap at the non-invasive tiers and say so.
   - How do commands run today? (distrobox, host-installed tools, venv,
     make, docker) Read the entrypoints (Makefile/justfile/README) and
     every script they call.
   - Inventory: every tool each recipe invokes, including sudo uses,
     privileged steps (mock-style sandboxing), and anything writing outside
     the repo.
   - Credentials: how does the current setup reach tokens/keys? Anything in
     a host system keyring (e.g. gh) is unreachable from containers —
     decide host-side vs mounted file per the model.
   - Git hooks: where does hook logic run today, and what toolchain does it
     need?
   - Gate cost: time the full quality command and a trivial container run
     separately, and count whether the gate runs twice (agent plus hook).
     Per-run container overhead is noise; a minutes-scale gate re-run is
     the dominant avoidable cost. Do not change the container model for
     latency until the measurement names the container as the cost.
   - Rules being migrated: the audit IS the inventory of what must become
     executable — mark every rule with a checkable form for conversion to
     a just recipe or gate during translation (invariant-as-recipe: the
     recipe replaces the doc's transcription of the rule).
   - Tools the migration will move or refactor: pin their behavior FIRST —
     capture the output hash of a real-input run before touching anything
     (red: a patch tool surviving a scripts/ to tools/ move plus a lint
     refactor had to keep producing its byte-identical image output; the
     pinned hash is what made the refactor safe).
   - Tests: do any depend on network or live services? The target state is
     offline-by-default with live layers opt-in — apply
     [testing-structure](../../../dev-discipline/testing-structure/SKILL.md)
     when migrating the suite.
   - CI: how does it run today? Wire the DIRECT bypass
     ([ci-bypass.md](../model/references/ci-bypass.md)) if recipes must run
     there too.
2. **Translate**: Containerfile (full audited toolchain), compose.yml,
   justfile runner swap, hook wrapper. Keep recipe names unless they
   collide. A tool that needs real privilege gets a dedicated privileged
   service per the model, never the everyday container. If the measured
   gate is minutes-scale, wire the
   [gate freshness marker](../model/references/gate-freshness.md) into the
   hook instead of re-running the full gate on every commit.
3. **Validate IN the container**, one recipe at a time: lint/quality,
   one-unit build, status/remote commands (token mounts), hook from host
   git. A migrating justfile that parses is not a migrated justfile.
   Re-verify the pinned output hashes of moved or refactored tools:
   byte-identical passes, anything else is a behavioral regression
   wearing a refactor's clothes.
4. **Docs pass**: rewrite the environment docs (AGENTS.md lean + docs/)
   and the README per the reference skills; grep for leftovers of the old
   mechanism (names, paths, .gitignore entries) before finishing. Then
   de-drift the new docs while writing them: transcribed state becomes
   rules and pointers, trees get a rule plus a verify recipe (the
   agent-docs drift discipline) — a clean migration that re-transcribes
   state ships fresh drift.
5. **Parity gate** (all in the new model): the repo's full quality command,
   one real production command end to end, hook, credentials, clean tree.
6. **Remove the old mechanism** (boxes, ini files, host setup scripts) and
   delete its gitignored state dirs — they may contain root-mapped files
   that need the container runtime's unshare helper to delete.
7. **Merge and push.** Migrations that touch no product code should not
   trigger rebuilds/deploys; verify the trigger semantics if the repo has a
   webhook/CI.

## Pitfalls seen in a real migration

- Recipe name collision (`image`-build recipe vs existing `build <name>`).
- gh token in the host keyring: containers cannot read it, and exporting
  tokens to files is a decision to make explicitly, not silently.
- Privileged tools cannot gain privilege in the everyday container, and an
  isolation flag is not a substitute for capabilities. A tool that needs
  them runs in a dedicated `privileged: true` service, still bounded by
  rootless podman.
- Old container homes may hold root-mapped files: `podman unshare rm -rf`
  deletes what plain `rm` cannot.

# Glossary

Canonical vocabulary for this repo. Skills use these terms verbatim instead
of paraphrasing them.

- **reference skill** — holds knowledge. **flow skill** — orchestrates
  readings and gates, holds no knowledge of its own.
- **curriculum** — the single ordered reading list both flows start from
  (`project-setup/ephemeral-tooling/model/references/curriculum.md`).
- **gate** — a check that must pass before an action completes (commit,
  handoff, push). Gates here: `tests/scaffold-check.sh`,
  `tests/links-check.sh`.
- **fresh scratch** — a throwaway repo produced by following a flow, used to
  validate the flow itself.
- **validated example** — a real repo or run proving a skill's content.
  Variants ship only with one (or a certain recurrence).
- **candidate** — known missing skill or reference, deliberately unbuilt
  until a validated example exists (README lists them).
- **cheapest layer** — the lowest test-pyramid layer that can observe a
  behavior. A behavior is pinned there and nowhere else (dev-discipline).
- **latest-first** — tag policy: default to `latest` tags; a pinned major
  must be verified current (base-images).
- **minimal-with-balance** — smallest base that covers the need, but when
  installs approach the prebuilt image's delta, take the prebuilt
  (base-images rule 4).
- **verify-after-delegate** — an agent's "done" is a hypothesis: check repo
  state, not just the report (agent-orchestration).
- **debunked lore** — a claim killed by tests, recorded so it stays dead
  (base-images keeps the list).
- **seam-ready** — code shaped so behaviors can be tested at the cheapest
  layer: factories, ports, injection. The goal of refactor-for-testability.
- **same-brain oracle** — an expected value derived by the same mental
  model as the implementation (typically hand-computed); certifies bugs
  instead of catching them (testing-structure rule 5).
- **shift-invariant assertion** — one that still passes when values are
  relabeled onto wrong keys: ordering, counts, telescoping products,
  relative levels. Cannot detect relabeling bugs
  (testing-structure rule 6).
- **argument-shape assertion** — an assertion on generated arguments (order,
  flags, terminator position), not on the tool's observable effect. It
  constrains the call site and never verifies behavior
  (testing-structure rule 7).
- **derived fixture pair** — committed fixtures where one is generated from
  the other; a cheap recomputation cross-checks them so drift fails loudly
  (testing-structure rule 5).
- **capability-split fakes** — test doubles separated by capability
  (result-producing, blocking) so blocking stays opt-in; a single fake that
  can block hangs tests that never needed cancellation
  (testing-structure rule 8).
- **distribution channel** — a surface a repo ships to beyond its
  tag/registry (a distro or community package, an app store, a repo
  flake). Every channel is downstream, CI-gated, or manual-first;
  which channels exist and their states live in the repo's channel
  inventory, like tag policy (distribution-channels).
- **CI-as-gate** — enforcing an invariant by adding it to branch CI
  instead of teaching the release script, so the publish gate's
  exact-SHA CI check fail-closes on it. Used for content-derived
  channel hashes (distribution-channels).
- **exemption boundary** — the stated criterion for when a model does
  not apply; a model names its own so a consumer can tell an exemption
  from neglect (ephemeral-tooling model).
- **invariant-as-recipe** — a documented invariant shipped as a just
  recipe that executes it; docs reference the recipe instead of
  transcribing commands or state, so drift fails loudly instead of
  silently (ephemeral-tooling model).
- **sanctioned escape** — the API form that satisfies a legitimate
  domain need without tripping the audit meant for misuse (the
  non-security hash form, the explicit opener); acceptance is recorded
  inline at the site (development-policy rule 9).
- **transcribed state** — a live value copied into prose instead of
  pointed at its source; the unit of doc drift, stale the moment its
  source moves (agent-docs drift discipline).
- **task index** — a short queue of id, title, status, priority and link to
  the task file; never holds task bodies (agent-docs task documents).
- **generated artifact** — a machine-produced file that is never hand-edited
  and is exempt from prose-size budgets; the doc index states the exemption
  (agent-docs).
- **prose-size budget** — a per-doc line ceiling derived from a trimmed
  baseline, not a universal constant; declared in the index and enforced by
  a gate (agent-docs).
- **pinned-output oracle** — the byte-identical output hash of a
  real-input run captured before touching a tool, re-verified after the
  change; what makes a move or refactor safe (migrate flow).
- **gate freshness marker** — a digest of the exact tree state (tracked
  diff plus untracked file list, marker excluded) recorded when the gate
  passes; the hook skips the gate only when the digest still matches, so
  the commit-green guarantee holds while the minutes-scale gate stops
  running twice (ephemeral-tooling model).

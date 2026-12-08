# Curriculum — what to read before setup or migrate

Single source for both flows (the anti-pattern it killed has a name:
**reading-list drift** — each flow listing its own readings, diverging).
Read in order; skip conditionals that do not apply.

1. [ephemeral-tooling-model](../SKILL.md) — the model and its invariants
2. [agent-docs](../../../../foundations/agent-docs/SKILL.md) — the
   AGENTS.md ⇄ docs/ system (incl. optional task tracking)
3. [readme-shape](../../../../foundations/readme-shape/SKILL.md) —
   README by repo kind
4. [testing-structure](../../../../dev-discipline/testing-structure/SKILL.md)
   — when the repo has tests; its
   [catalog-and-recorder](../../../../dev-discipline/testing-structure/references/catalog-and-recorder.md)
   — when it consumes external APIs
4b. [development-policy](../../../../dev-discipline/development-policy/SKILL.md)
   — the day-to-day discipline (test-first, cheapest layer, refactor for
   testability), seeded as the repo's docs/development.md
5. [base-images.md](base-images.md) — when choosing the FROM (setup) or
   auditing it (migrate)
6. [multi-service.md](multi-service.md) — when the repo also runs
   services (dev/runtime split), then
   [deployment-contract.md](deployment-contract.md) — what a published
   deployment must guarantee
7. [credentials.md](credentials.md) — when wiring tokens, keys or any
   credential into the model
8. [ci-bypass.md](ci-bypass.md) — when recipes must also run in CI
8b. [gate-freshness.md](gate-freshness.md) — when the full gate runs
    minutes and a pre-commit hook would run it twice
9. [build-trees.md](build-trees.md) — when incremental builds are too
   expensive to restart from zero each run
10. [host-network.md](host-network.md) — when a recipe must reach LAN
    devices or bind host loopback

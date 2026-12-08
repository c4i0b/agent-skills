---
name: testing-structure
description: Structure a repo's test suite. Test pyramid with coverage without overlap (operative duplicate check), cheapest-test-first including UI layers, refactoring code to enable cheap tests (modularity as a consequence), safety-rule verification at the real tool (generated arguments are shape checks), terminating async seams, offline by default with live/API layers opt-in. Oracle quality (independent-path expected values, value-attributed assertions, derived fixture pairs). Includes the recorded-fixtures catalog/recorder technique for repos consuming external APIs. Use when creating or reworking a test suite.
---

# Testing structure

Applicability: any repo with tests. The recorded-fixtures part applies only
when the repo consumes external APIs/services — skip it for self-contained
tooling (a spec repo needs none of this).

## Core rules

0. **Test-first, always** — a development-policy rule, restated here
   because it decides when tests exist: written or adjusted before or with
   the implementation (see
   [development-policy](../development-policy/SKILL.md)).
1. **Pyramid, ~70/20/10 unit/contract/integration, e2e ≈ 0 in CI** — a
   direction, not a quota: engineer the ratios only once the suite has
   mass. Cheap
   tests at the bottom, expensive at the top. Each layer has ONE distinct
   job: unit = pure logic, contract = what goes over the wire (goldens),
   integration = real code against fake inputs, live = real endpoints.
2. **Coverage without overlap.** A behavior is pinned at the CHEAPEST layer
   that can see it, and nowhere else. Testing the same behavior at two
   layers is a maintenance tax, not extra safety — every change pays it
   twice.
   - **Operative check:** every test carries a one-line behavior tag, the
     single claim it pins. Scan tags for a claim appearing at more than one
     layer; that is the overlap. Keep the cheapest layer's test and delete
     the rest. Script the scan as a gate where possible, not a review note.
     Red: the same behavior pinned two or three times at different layers
     (a filesystem effect re-asserted in a view-layer test, a pure predicate
     exercised only through a real-binary layer, listing logic pinned at
     three layers) accumulated unnoticed because the rule had no check.
3. **Cheapest-test-first is an obligation on the code, not the suite.** If
   a behavior can only be verified at an expensive layer (network, DB,
   live API, UI), that is a code smell: refactor FIRST — introduce seams
   (factories, injection, ports) so the behavior drops to a cheap layer.
   Not optional polish. Modularity is the structural consequence of this
   rule; code that resists cheap testing resists modularity.
   - **UI layers:** pure logic (comparators, selection state, path helpers,
     formatting) lives where a unit layer can pin it. A widget layer with
     no unit layer is a smell: its behavior gets pinned only through
     expensive UI tests. Refactor the logic out first. Accepted exception:
     one real end-to-end smoke per feature family to prove the wiring, not
     to pin every branch. Red: a widget file carried a comparator, selection
     state, path helpers and formatting with no unit layer; the behavior
     was pinned only through expensive UI tests.
4. **Offline by default.** The full suite runs without network, fast, in
   CI. Real API/endpoint is a rare opt-in layer: dedicated marker (e.g.
   `@pytest.mark.live`), deselected by default via config, one smoke per
   endpoint, never in CI.
   - **capability-probe skip** (anti-pattern): a test needing an external
     binary that silently self-degrades when it is absent (`if
     !tool_exists() { return; }`, or a stub fallback inside the code
     under test). Red: a suite of 287 green while its validation path
     was never exercised. Every such test guarded on the missing binary
     except one, and that one caught the bug. A missing binary at test
     time means exactly one of two things: Containerfile bug (bake it)
     or live dependency (explicit marker). Never probe-and-return.
5. **Determinism at outputs, realism at inputs.** Goldens are regenerated
   deliberately (frozen by e.g. `as_of`) — a golden that changes on every
   run pins nothing. Where realism matters (upstream library shapes), feed
   recorded data, never hand-crafted "realistic" payloads: a crafted
   payload encodes what we THINK upstream returns, which is exactly what
   we are wrong about. Realism extends to derived data: a crafted input
   sequence (e.g. returns fed to a math kernel) is a crafted payload.
   - **same-brain oracle** (anti-pattern): an expected value hand-computed
     by the implementation's author follows the same mental model as the
     code and certifies its bugs — test-first becomes mutual confirmation,
     not verification. For numeric kernels derive the oracle through an
     independent path: apply the inverse operation (forward-chain from
     returns to test a reverse-chain from prices), or feed recorded real
     data and compare by key. Red: a quant kernel bridging synthetic
     bars with the wrong proxy return; the hand-computed literal used the
     same wrong date convention as the code, its comment narrating the bug
     as intended behavior.
   - **Derived fixture pairs** cross-check: when one committed fixture is
     generated from another (a binary and its text listing), pin the
     derivation with a cheap recomputation or hash comparison in the normal
     suite. Red: two committed fixtures derived from each other drifted
     silently because nothing cross-checked them.
6. **Assert value-attributed invariants, not only shift-invariant ones.**
   Ordering, counts, telescoping products and relative levels are
   **shift-invariant**: they still pass when values are relabeled onto the
   wrong keys (dates, ids). Every transform that produces or reshapes a
   keyed series gets at least one assertion binding an output value to its
   key, with explicit attention at seams (synthetic-to-real boundaries,
   composition joins). If the series has a downstream consumer, one test
   consumes it as the consumer does (compare by key against the series'
   own inputs) — that is a distinct behavior from the transform's math,
   not overlap under rule 2. Red: an entire suite green under a
   one-day relabeling of returns; the covariance consumer silently
   misaligned by one trading day against the rest of the universe.
7. **Verify safety rules at the real tool.** A rule phrased "all
   user-originated input" must enumerate every position that input can
   occupy (values inside the payload, the target path handed to the tool,
   switch values, listfile contents), then exercise the real tool with
   adversarial names at each position. A generated-argument assertion is an
   **argument-shape assertion**: it proves the call site produced the
   expected argv, never that the tool behaved as intended. Effect tests
   cover every audited position, not only one.
   Red: a documented rule that every user-originated path follows the
   argument terminator held for entry names but not for the path passed to
   the tool, which was emitted before the terminator; argv-equality tests
   enshrined the wrong order, effect tests covered only the audited
   position, and real-tool probes showed relative names starting with `-`
   or `@` parsed as switches/listfiles.
8. **Async seams terminate and stay bounded.** Fakes return: a fake that
   never returns belongs only in tests that genuinely exercise
   cancellation. **Capability-split fakes** (one that produces a result,
   one that blocks) beat a single fake that can block, because blocking
   stays opt-in. Waits are bounded and diagnosable: a deadline states what
   was awaited and the state seen at timeout, not a fatal multi-second poll
   as the default seam. Temp paths are unique and RAII-owned by the test
   fixture, never fixed and shared.
   Reds: ~70% of tests in one layer polled a result against a fatal
   multi-second deadline; one fake blocked forever in tests that did not
   need cancellation; fixed shared temp paths collided under concurrent
   runs.
9. **Repo consumes external APIs?** Read
   [catalog-and-recorder.md](references/catalog-and-recorder.md): record
   once into a versioned fixture library, derive every layer from it,
   refresh on dependency bumps (not the calendar).

## Validated example

`finance/docs/yfinance-service/testing-strategy.md` and
`fixtures.md` (private repo) — the full pyramid, markers config, durability classes and
recorder in production use, including the bugs the realism rule caught
(NaN tails, non-dict metadata, calendar divergence between exchanges),
and an oracle-contamination bug (off-by-one synthetic-history bridge
certified by a same-brain oracle, every assertion shift-invariant —
the red behind rules 5 and 6).

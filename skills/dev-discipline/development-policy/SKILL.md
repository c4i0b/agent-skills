---
name: development-policy
description: The day-to-day coding discipline a repo's agents follow. Test-first always, cheapest pyramid layer, refactor for testability with modularity as the consequence, safety rules that enumerate input positions, named structural seams with a gated file ceiling, options structs over combinatorial entry points, one validation entry point called by production, warnings fixed at root cause, domain-true lint findings answered with the sanctioned escape. Seeded as the repo's docs/development.md with one-liners in AGENTS.md. Use when creating a repo's development policy or seeding its docs.
---

# Development policy

The ongoing discipline. The setup flow's day-one seed covers structure
only: this policy governs every day after. Validated in production in the
finance repo.

## Rules

1. **Test-first, always.** The test is written or adjusted before or with
   the implementation. Code never lands bare.
2. **Cheapest layer first.** Before writing a test, decide which pyramid
   layer sees the behavior (see
   [testing-structure](../testing-structure/SKILL.md)). Write it there and
   only there.
3. **Refactor for testability.** If a behavior can only be verified at an
   expensive layer, refactor the code first: seams, ports, injection.
   Modularity is the consequence of this rule, not a separate initiative.
4. **Warnings at root cause.** Fix the warning, not the symptom. Filters
   only narrow (module plus message) and carry a removal trigger comment.
5. **Explicit over implicit.** Declare effects at the boundary. Validate
   degenerate inputs before third-party math.
6. **Dead code is deleted**, never commented out.
7. **Fixes outlive the incident.** A fix valid only until the next upstream
   bump is unfinished: one definition per repeated constant, derive what
   upstream controls (metadata, globs) instead of restating it, and
   match-driven edits (seds, selectors) fail loud when the pattern drifts —
   a silent no-op is a deferred failure.
8. **Class knowledge lives in shared artifacts.** The lesson goes where
   the next consumer inherits it — the repo's docs or templates — never as
   a fix-local comment; and check the siblings: one member's fix usually
   applies to the whole family.
9. **Domain-true lint findings get the sanctioned escape, recorded.** An
   audit firing on code that is correct for the domain is not a defect:
   a weak hash the platform itself mandates (bootloader FIT hash-2
   verifies SHA-1), a component that opens runtime URLs by definition (a
   proxy). Reach for the API's own escape instead of suppressing the
   finding — the non-security form
   (`hashlib.new('sha1', ..., usedforsecurity=False)`), the explicit
   opener (`build_opener()` + `addheaders`; redirects preserved) — and
   record the acceptance as an inline comment at the site, naming the
   domain reason. Reds: both audits fired on domain-correct code where
   the literal fixes were wrong (change the hash, stop opening URLs),
   and a blanket filter would have hidden the next real finding.
10. **Safety rules enumerate input positions.** A rule phrased "all
    user-originated input" is not actionable until it names every position
    that input can occupy: values inside the payload, the path handed to
    the tool, switch values, listfile contents. One audited position is not
    "all". Verify each position at the real tool; generated-argument
    assertions are shape checks, never behavior verification (see
    [testing-structure](../testing-structure/SKILL.md), rule 7).
11. **Split on a named seam, gate the ceiling.** A file grows by
    responsibility, not by line luck. Set a repo-chosen line ceiling (well
    below the observed 3,000 lines, e.g. ~1,000) and a per-commit growth
    trigger; when either fires, split along a named seam (data-transfer
    types, provider adapters, retry state, worker scheduling, validation,
    dispatch, view), not by line count alone. Core must not import the view
    layer; enforce that direction with a gate. Hand-copying a pattern more
    than twice is the signal to extract it behind that seam.
    Red: a file passed 3,000 lines across a dozen commits, 1,000 added in
    one commit, mixing all of those responsibilities; a worker/channel/drain
    pattern was hand-copied eight times, so a fix in one copy did not reach
    the others.
12. **API shape: options struct, one guarded entry point.** Orthogonal
    optional dimensions become one options struct, not a combinatorial set
    of entry points. Exactly one validation entry point may guard an
    operation, and production must call it; callers never re-implement the
    guards.
    Red: two optional flags produced eight entry points, most with no
    production callers; the guarded validation entry point had zero
    production callers because its caller re-implemented the guards, so a
    second front-end would silently bypass them.
13. **Prefer a gate over prose.** Where a rule is mechanically checkable
    (argument position relative to the terminator, file length, forbidden
    dependency direction), encode it as a gate and reference the gate from
    docs instead of restating the rule.

## Seeding (setup flow)

The target repo gets two artifacts:

- `docs/development.md`: the rules above adapted to the repo, one worked
  example per rule once the repo has one.
- `AGENTS.md` Development section: the test-first rule verbatim plus a
  one-line pointer to `docs/development.md`.

A repo is self-sufficient when its lean AGENTS.md plus its own docs cover
environment (per the model) and development (per this policy) without
external references.

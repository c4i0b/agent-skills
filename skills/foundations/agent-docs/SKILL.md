---
name: agent-docs
description: Structure a repo's agent-facing documentation. A lean AGENTS.md holding only behavioral rules an agent must follow every session, pointing to evergreen docs/ for policies. Covers the docs/ layout, decision records, task-document shape, generated artifacts, the doc-size gate, the doc-drift discipline and the legacy-docs migration audit. Use when creating or reworking a repo's AGENTS.md or docs layout, or adopting the structure on a repo with existing docs.
---

# Agent documentation: AGENTS.md ⇄ docs/

Two audiences, two artifacts:

- **AGENTS.md** — loaded by the agent every session. Behavioral rules only.
- **docs/** — read on demand. Detailed, evergreen policies.

## AGENTS.md rules

- Keep it lean: behavioral rules an agent must follow every session. When
  adding rules, prefer extending a linked doc over growing this file — say
  this explicitly in the file's intro so future edits keep the discipline.
- **Only non-inferable lines**: if the agent would not get it wrong without
  the line, cut it (ETH Zurich, ICLR 2026: LLM-generated context files cut
  task success ~2-3% and raise cost >20%, the harm coming from redundancy;
  lean human-written files helped).
- **Nested AGENTS.md** for monorepos: one per package; the closest file to
  the edited path wins, explicit chat prompts override everything.
- Every entry must be an action, a prohibition, or a decision signal an
  agent needs at all times. How-to content, tool details and rationale go to
  docs/; keep at most a recognition signal (e.g. an error message signature).
- Cite a file only when the file IS the usage (a command to run, a gate
  script); otherwise reference directories or link docs.
- Structure that works: short intro (what the repo is, where builds happen)
  → environment essentials → costly-mistake rules → reference links.
- Link every doc from AGENTS.md; an unlinked doc is dead (the
  anti-pattern has a name: **orphan docs**).

## docs/ rules

- `docs/README.md` is the index; one policy per doc; prose follows
  [writing-style](../writing-style/SKILL.md) (English, evergreen, no
  session play-by-play).
- The index carries **trust labels** so an agent never treats a proposal as
  implemented: `live` (maintained truth), `reference` (stable background),
  `proposal` (planned, not implemented), `historical` (past decisions). One
  line each: what it is, when to consult it.
- Names by theme (`environment.md`, `conventions.md`), not by date or event.
- The index declares a prose-size budget per maintained doc, derived from a
  trimmed baseline of that doc. No universal constant. A generated file gets
  a `generated` marker instead of a budget: it is output, never hand-edited,
  and exempt from prose-size budgets. State the exemption in the index.
  Red: a machine-generated checklist was maintained by hand as if it were
  prose, so the next generation erased the edits and review could not tell
  output from maintained truth.
- Duplication with AGENTS.md is allowed only as summary-in-AGENTS +
  detail-in-doc. If the detail adds nothing, the doc owns the rule and
  AGENTS keeps the one-liner.

## Drift discipline

Docs rot by transcription. These rules keep them live:

- **State is read from its source, never transcribed**: state the rule,
  point at where the live value lives (a command to run, a file to
  read, a device to query). A transcribed version, hash or name is
  drift scheduled.
- **Artifacts die with their purpose**: when the reason a doc exists
  is gone, delete it — a doc archived in place still reads as live
  truth.
- **Posted upstream, deleted locally**: content accepted upstream
  keeps a pointer only; two copies are two drift surfaces.
- **Trees by rule, not snapshot**: describe layout as a rule plus the
  command that verifies it (invariant-as-recipe), never a transcribed
  listing.
- **Claims match verification**: "everything verified" is allowed only when
  every claim has a behavior-level check. An argument-shape assertion
  verifies the call site, not behavior; label such areas as shape-checked.
  Red: docs claimed everything verified while several areas had only
  argv-equality tests.
- **A module's stated responsibility tracks its contents**: when a second
  domain is added to a module, update the responsibility statement or
  split the module. Red: a module's described responsibility drifted after
  a second domain was added to it.
- **History lives with its owner**: status history, landing notes and
  superseded decisions belong in the owning task file or a historical
  record, never in live docs. These are transcribed state (see the first
  rule here), and the responsibility rule above keeps a module's stated
  scope in step with its contents. Consult those rules instead of
  restating them. Red: live docs accumulated status history and superseded
  decisions beside current rules, so readers could not separate live truth
  from past state and the files grew to roughly 300 and 250 lines of mixed
  content.

## Doc-size gate

A small stdlib-only check in the consuming repo's test harness fails loud
when a maintained doc exceeds its declared budget or when the doc index does
not cover every maintained doc. The budget is a trimmed baseline, not a
number chosen for all docs. The index remains the single source of the doc
list and its budgets, so no second index format is needed. Generated
artifacts are exempt and marked as such in the index. Wire the harness into
the repo's existing check recipe (invariant-as-recipe), not into a CI
workflow.
Red: maintained docs reached roughly 1,000, 300 and 250 lines before anyone
noticed. The check recipe had no length or index-coverage assertion, so mixed
content accumulated silently until the files were painful to use.

## Migrating legacy docs

Adopting this structure on a repo with existing docs is an audit, the
same shape as the environment migration's tiered pass: read-only
inventory first, then approved actions only.

- Inventory every doc: audience, trust state (live / reference /
  proposal / historical) and what it duplicates or orphans.
- Classify per doc: keep (earns a trust label and an index line),
  merge (folds into a survivor), delete (dead purpose, superseded, or
  posted upstream), historical (survives as a decision record, never
  as current-state prose).
- De-drift the new docs while writing them: transcribed state becomes
  rules and pointers in the rewrite. A migration that re-transcribes
  ships fresh drift under new file names.

## References

- [adr.md](references/adr.md) — recording decisions as ADRs
- [task-tracking.md](references/task-tracking.md): task-document convention
  plus optional beads tracking and orchestration, installed as the repo's
  `docs/workflow.md`

## Validated examples

- [`fedora-packages`](https://github.com/c4i0b/fedora-packages)
  (AGENTS.md 49 lines + thematic docs)
- `finance` (private repo)
  (AGENTS.md + per-service docs + ADRs)

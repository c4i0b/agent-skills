# Variant: the gate freshness marker

For repos whose full gate runs minutes. The pre-commit hook re-running
that gate after the agent already ran it green doubles the cost on every
commit. This variant skips the re-run only when the tree is the exact
state the gate already proved green.

## The pattern

When the gate passes in the working tree (an agent run, a manual run), a
marker records a digest of the exact tree state: the tracked diff plus
the untracked file list, the marker file itself excluded. At commit time
the hook recomputes the digest. Identical: skip the gate. Any
difference: run the full gate.

## Invariants

- The digest covers tracked AND untracked state: the tracked diff plus
  the untracked file list. The gate ran against a tree that included
  untracked files, so its verdict is reusable only while that untracked
  set is unchanged. A tracked-only digest reuses a verdict from a
  different tree.
- The marker is local state, never committed, and excluded from its own
  digest. A tracked marker enters the digest it records, so it never
  matches twice.
- A mismatch always re-runs the FULL gate, never a subset. The marker
  buys exactly one behavior: skipping a provably redundant run.

## The trade-off

The commit guarantee is unchanged: a commit is green for exactly the
state being committed, because the skip fires only when the current
tree state is identical to the state the gate passed on. Only exact
equality skips. A partial digest, a fuzzy comparison or a gate subset
breaks the guarantee and does not belong in this variant.

Only worth it at minutes-scale. A seconds-scale gate re-runs cheaper
than the skip logic is worth maintaining.

## Measure before blaming the container

On the evaluated machine, one run of the container model cost roughly
0.35s through the external compose provider and roughly 0.09s as a
direct run of the same image. Both are noise. In that repo, which
followed the model exactly as documented, the entire latency problem was
the minutes-scale gate and its double-run at hook time. Measure where
latency actually goes (container overhead vs gate duration vs
double-running) before switching or complicating the container model:
the ephemeral model is cheap, the gate is not.

Validated in a repo running the model as documented (toolchain baked in
the image, per-recipe compose runs, host providing only the dispatcher
and the container runtime).

---
name: writing-style
description: The prose voice for everything an agent writes in a repo — AGENTS.md, docs/, README, skill files. English only, no em dashes, no semicolons, short paragraphs, evergreen. Use when writing or reviewing any repo prose.
---

# Writing style

Scope: prose artifacts (AGENTS.md, docs/, README, skill files). Commit
messages and code comments follow each repo's conventions, not this skill.

## Rules (absolute)

- English only. Chat may be another language, artifacts never.
- No em dashes. No semicolons.
- Short paragraphs, short bullets. Every sentence adds information: cut
  the sentence that only rephrases the previous one.
- Hard wraps are fine. Break at clause boundaries and never split an
  inline code span, a link or a command across lines. Red: a scaffolded
  README broke a quoted command's inline code at the wrap column, leaving
  the code span split across two source lines.
- Evergreen: durable rationale, never session play-by-play ("today we",
  "as discussed", "recently").

## Voice

Direct and technical: declarative sentences, no greetings, no preamble, no
hedging. State the rule, then the reason, then stop.

Before: "It's worth noting that, in most cases, tests should probably be
written before the implementation is completed."
After: "Test-first, always. The test is written or adjusted before or with
the implementation."

## Audience before writing

- **AGENTS.md** — rules an agent must follow every session.
- **README** — humans first: what is this, how do I use it, how do I work
  on it.
- **docs/** — on-demand depth for either audience; one policy per doc.

Say who the artifact is for before writing it, and cut everything that
audience does not need.

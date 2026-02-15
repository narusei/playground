---
status: accepted
date: 2026-02-15
decision-makers:
  - project-team
---

# Use MADR for architecture decisions

## Context and problem statement
The project needs a lightweight and repeatable way to record architecture-level decisions in docs-driven development.

## Decision drivers
- Keep decisions in Git next to code
- Make review and history traceable
- Keep template simple and team-friendly

## Considered options
- MADR
- Free-form markdown notes

## Decision outcome
Chosen option: MADR.

## Consequences
- Good: Decision context and rationale become auditable.
- Good: New contributors can understand why current architecture exists.
- Bad: A small process overhead is added to pull requests.

## References
- https://adr.github.io/madr/
- https://adr.github.io/madr/decisions/0000-use-markdown-architectural-decision-records.html

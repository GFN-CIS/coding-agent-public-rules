---
name: gfn-code-reviewing
description: Use when performing any code review. Apply the architecture skill, cite evidence for findings and verify fixes against current code. Scope includes every line the change adds or modifies.
---
_These rules are for Code-Reviewing process._

## Required standards

Always apply `gfn-architecture`, including its [review checks](../gfn-architecture/SKILL.md#review-the-implementation). Review the change against `gfn-code` and every applicable technology skill.

1. Every finding cites evidence: a location in the change and the rule or source it violates.
2. On re-review, verify each reported fix against the current code. If a check was removed or narrowed, identify what it protected and verify that the remaining evidence covers the agreed guarantee.
3. Review every added or modified line regardless of the file or its origin.
4. Ground findings in concrete impact and distinguish defects from optional improvements. Tie requests for additional coverage to a specific project guarantee and a failure the existing checks would miss.
5. When a change introduces or affects a security guarantee, verify the evidence required by the [security guarantee checks in `gfn-testing`](../gfn-testing/SKILL.md#security-guarantee-checks). Treat a violated guarantee or missing required evidence as a blocker.

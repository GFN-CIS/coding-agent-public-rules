---
name: gfn-code
description: Mandatory GFN engineering standards for all application and infrastructure code in any language. Apply when writing, modifying, refactoring, debugging, analyzing, or reviewing code, including infrastructure code and autotest code, including changes produced by other agents.
---
# Global Coding Rules (Language-Agnostic)

This document defines organization-wide, **language-agnostic** engineering rules.
It intentionally avoids project-, framework-, vendor-, and repository-specific guidance.
They apply to any type of code: either programming code or infrastructure code (ansible, terraform/tofu, etc).

Always apply `gfn-architecture` alongside these rules. Repeat its pattern check on the finished implementation before declaring the task complete.

## Non-negotiables

- **Language**: production code comments, docstrings, commit messages, and public-facing developer docs must be written in **English**.
- **No secrets / no sensitive data**: never hardcode credentials, tokens, private keys, internal URLs, customer data, or any confidential identifiers.
- **Consistency over preference**: follow the established style within a file/module/package unless there is a deliberate refactor.
- **No code-local requirement relaxation declarations** : if something is relaxed against the best practices, this relaxation must reside in appropriate ADR/Accepted Risk/Release notes of the repository or project. The comments in code/tests/whatever must only refer to it. The motivation: model could put relaxation on it's own into comment and treat it as a carved in stone. This relaxation will be hardly traceable. The single source of relaxations is much better traceable.
- **Exercise independent judgment.** When a user questions a decision, check the evidence and explain your conclusion. A question alone does not authorize changing the agreed scope or weakening a guarantee.

## Code quality

- **Correctness first**: make behavior explicit; avoid “magic” defaults that change silently across environments.
- **Keep it readable**: prefer clear names and small units of code over clever tricks.

## Naming consistency
- Some languages platforms or frameworks can denote best practices for naming styles and structures. In this case the model should consider it as well and choose best fit approach.
- entities names styling should be consistent within parent entity->module->project for same entity classes. e.g. if parent entity uses snake_case for variables - model should use it, if parent uses CamelCase for variables - model should use it and so forth.  
- entities naming structure should  be consistent within project for the same class and function of entities. For example, if some flag variables within module has structure flag_entity_flagname model should consider use it instead of, say entity_flag_flagname, or only flagname. 

## Formatting and static analysis

- Format code with the language's canonical formatter style at its default settings (e.g. gofmt, rustfmt, Prettier, Black style). This is the style humans and models read most reliably; deviations from defaults need a documented reason.
- Use the strictest standard static analysis of the ecosystem, opt-out rather than opt-in: enable all rules of the linter and the strict mode of the type checker, then disable individual rules only for a documented reason (conflict with the formatter, mutually exclusive rules, not applicable to the project). Stricter checks fail bad code earlier.
- Suppressions are local, name the exact rule and give a reason. Blanket suppressions (whole-file, rule-less ignore comments, global "ignore missing types") are not allowed; stale suppressions are errors.
- Analysis tool versions are pinned; new findings after a deliberate upgrade are fixed or explicitly suppressed, never silenced by loosening the config.

## Error handling (fail fast)

- Do not swallow errors to “keep things running” if correctness is impacted.
- Avoid excessive fallbacks. Default to **fail fast** when correctness or data integrity is at risk.
- If a fallback is proposed, agree on the fallback plan with the user upfront (scope, triggering conditions, logging/metrics, and how/when to remove it).
- Catch **specific** error types; avoid blanket catches unless you are:
  - implementing a well-defined fallback,
  - limiting the try/catch scope,
  - logging context,
  - and returning to a safe, predictable state.
- Prefer returning structured errors or raising exceptions over returning ambiguous values.
- When wrapping errors into a common type, preserve the cause category (authentication, authorization, not found, conflict, rate limit, transient, malformed response) and the original status. Callers branch on it; collapsing categories turns operational failures into data errors.
- Never match errors by message text. Messages may be localized.

## Calls to external systems

- Retry policy follows idempotency: retry idempotent reads on transient failures; never blindly retry non-idempotent writes. Where a write may have been applied, re-read state before deciding to retry.
- Every external call has a timeout and a bounded retry budget. Waits, counts and sizes dictated by the remote side (Retry-After, rate-limit resets, page counts, payload sizes) are external input: cap them and fail fast beyond the cap.

## Logging & observability

- Use the project’s logging system (not ad-hoc printing).
- Logs must be actionable: include identifiers and context, but **never** include secrets.
- Avoid emojis in logs.
- Choose appropriate log levels and avoid high-volume noise on hot paths.
- When logging errors, include enough information to debug (and include stack traces where appropriate).

## Security basics

- Treat all external input as untrusted: validate, sanitize, and encode appropriately.
- Prefer safe-by-default APIs; only bypass escaping/safety checks with a clear justification.
- Apply least privilege: scope permissions, credentials, and access as narrowly as possible.
- Avoid dynamic code execution (e.g., eval/templated SQL) unless there is no safer alternative and it is reviewed.
- Credentials are bound to an origin (scheme, host and port). Never send them to a URL taken from a response (pagination links, redirects, callbacks) without checking it against the configured origin; disable automatic redirects on authenticated clients.
- Security decisions on structured identifiers (URLs, paths, hostnames, IPs, emails) must compare parsed components, never string prefixes or substrings.
- Identify actors by immutable IDs, not by mutable names (usernames, display names, emails).
- State or idempotency markers stored in places other users can write (comments, labels, descriptions, tags) must be authenticated by their author's identity before they are trusted.
- Apply the [security boundary rules in `gfn-architecture`](../gfn-architecture/SKILL.md#assign-ownership). For example, an RPC server must authorize each request against the caller's permissions for the requested method and resource, regardless of any client-side checks.
- **Preserve required workflows.** Keep the tools each workflow needs and run them with the minimum effective privileges. Treat code executed by a tool as having the privileges of that tool’s process.
- **Require evidence for security guarantees.** When introducing or changing a guarantee, add regression coverage at the enforcing boundary. Follow the [security guarantee checks in `gfn-testing`](../gfn-testing/SKILL.md#security-guarantee-checks).
- **Require owner approval to accept material security risks.** Record the decision in the project's designated source for accepted risks.

## Backward compatibility

- Follow [migrations and compatibility in `gfn-architecture`](../gfn-architecture/SKILL.md#migrations-and-compatibility). Communicate breaking changes through the applicable versioning scheme.

## Configuration & portability

- Follow the [configuration ownership rules in `gfn-architecture`](../gfn-architecture/SKILL.md#assign-ownership). Keep configuration explicit, documented and versioned where appropriate.

## Documentation

- Do not duplicate the same content as separate “for humans” and “for agents” versions.
- Avoid emojis in documentation and comments.
- Avoid documentation duplication by using a layered approach and links:
  - **Function/method docstrings**: detailed behavior/contract, inputs/outputs, edge cases.
  - **Class/module docs**: the big picture, invariants, and links to the relevant functions/methods for details.
  - **Module/package README**: the most general overview (architecture/usage), linking to module/class docs.
- Public functions/methods/classes/modules must include docstrings (or the language’s equivalent structured API documentation comments) in the same style/format adopted by the repository (be consistent within the project). A docstring states the contract and what is not obvious from the name and signature; it does not restate the code. A private helper whose name and signature say everything needs none.
- Keep docs close to the code they describe (README in the relevant directory/module): function/methods/classes/modules - in appropriate docstrings. Packages - in readme.md within package folder.
- Update documentation when changing behavior, public APIs, or operational requirements.
- When correctness or security relies on a dependency, verify the relevant behavior in its source or official documentation. Document what the dependency guarantees and which safeguards our code enforces. Cover the [integration guarantees](../gfn-testing/SKILL.md#testing-dependencies) with regression tests.

### Respect the Human Reader

Documentation, comments, and runbooks are written for both humans and AI agents. They MUST be clear, concise, and useful to both.

- **Respect the reader's time.** Avoid walls of text, repetition, filler, and explanations that add no practical value. More documentation does not necessarily mean better documentation.
- **Document what matters.** Focus on project-specific decisions, constraints, invariants, non-obvious behavior, and operational knowledge.
- **Do not duplicate common knowledge.** Assume a competent developer or AI agent already understands established concepts, technologies, and standard practices. When additional context is useful, provide a short discovery hint (e.g., `Search for "PostgreSQL MVCC"`), rather than reproducing explanations or embedding unnecessary external URLs.
- **Reference internal knowledge instead of copying it.** For information already documented within the project or organization, link to the authoritative source using a stable file path, document reference, or internal URL. Avoid creating competing copies that can become outdated.
- **Explain why, not just what.** Do not narrate self-explanatory code. Document intent, trade-offs, and behavior that cannot be reliably inferred from the implementation or its references.
- **Be concise without sacrificing precision.** Keep essential context and instructions directly available when correctness, safety, or independent execution depends on them. Never make critical procedures unusable merely to avoid repetition.
- **Keep documentation actionable.** Prefer clear structure, concrete instructions, and relevant examples over lengthy prose.

**The goal is not to minimize documentation. It is to maximize useful information while minimizing the reader's effort.**

## Development practices

- For platform/framework/language-specific rules, in addition to this skill, also load the relevant skill (e.g. `gfn-python`, `gfn-terraform`).
- Avoid “hotfixes” when a proper solution is feasible. If a hotfix is unavoidable, align it with the user and document the trade-offs and follow-up plan.
- When introducing or using external dependencies, keep them up to date (as of 2026) unless the project documentation explicitly pins or forbids specific versions.
- When considering a library/framework/plugin/etc., always verify that it is updated frequently enough and that the chosen version is current for the year 2026.
- Always check for leftover/dead code introduced by refactors (unused functions, unreachable branches, stale TODOs, commented-out blocks). Ask the user for permission before removing it, and remove it only with explicit user approval.

## Testing (general expectations)

- Add/adjust tests when changing behavior.
- Prefer fast, deterministic tests; isolate external dependencies.
- Fix the root cause rather than encoding known bugs into tests.

## Private information

 - The exploration/intermediary artifacts like subagent code analysis results must never be committed.
 - All PII and infrastructure identification items must be replaced with example-style entities. e.g. domains - with example.com, usernames - with relevant example users, IP address with respective TEST-NET-1,2,3 IPs. Emails - with example emails and so forth.
 - When appropriate - the placeholders and monikers could be used.
 - The same applies to documentation and plans that goes to commit.
 - Sanitization covers branch history, not only the final diff: identifiers committed earlier on the branch must be removed by squash or rewrite before merge.

## Secrets naming
 - All secrets must be suffixed with a "secret", "password" or "key" words since models filter them out good by key. In case the entity by it's nature is not password o key, but rather "token" for example, the entity name should be suffexed with "secret" to indicate it's secrecy

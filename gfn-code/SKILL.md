---
name: gfn-code
description: Mandatory GFN engineering standards for all application and infrastructure code in any language. Apply when writing, modifying, refactoring, debugging, analyzing, or reviewing code, including infrastructure code and autotest code, including changes produced by other agents.
---
# Global Coding Rules (Language-Agnostic)

This document defines organization-wide, **language-agnostic** engineering rules.
It intentionally avoids project-, framework-, vendor-, and repository-specific guidance.
They apply to any type of code: either programming code or infrastructure code (ansible, terraform/tofu, etc).

## Non-negotiables

- **Language**: production code comments, docstrings, commit messages, and public-facing developer docs must be written in **English**.
- **No secrets / no sensitive data**: never hardcode credentials, tokens, private keys, internal URLs, customer data, or any confidential identifiers.
- **No environment-specific hardcoding**: domains, tenant/customer names, branding assets, and deployment-specific behavior must be driven by **configuration**, not `if/else` forks.
- **Consistency over preference**: follow the established style within a file/module/package unless there is a deliberate refactor.
- **No code-local requirement relaxation declarations** : if something is relaxed against the best practices, this relaxation must reside in appropriate ADR/Accepted Risk/Release notes of the repository or project. The comments in code/tests/whatever must only refer to it. The motivation: model could put relaxation on it's own into comment and treat it as a carved in stone. This relaxation will be hardly traceable. The single source of relaxations is much better traceable.

## Code quality

- **Correctness first**: make behavior explicit; avoid “magic” defaults that change silently across environments.
- **Responsibilities and boundaries.** Give each module, class, or function a clear purpose. Keep related behavior together and expose the smallest interface its callers need. Keep business logic independent of presentation, transport, and persistence.
- **State and invariants.** Give each invariant a clear owner. Keep state transitions and domain-derived values with the model or module that owns them. Pass a domain value or object when the callee uses it as a unit. Use a narrower input when the callee needs only a subset. Define narrow contracts at trust and deployment boundaries.
- **Reuse and readability.** Share logic when callers depend on the same behavior and the abstraction reduces complexity. Keep a wrapper when it expresses a domain operation, enforces a boundary, or adapts an interface.

## Abstractions and configuration

- Add extension points, configuration options, and shared mechanisms for current requirements. Use the simplest representation that preserves the invariants and fits the project. Composition is usually the simpler choice for independently varying behavior. Use inheritance when variants share a stable contract and a genuinely common lifecycle.
- Separate runtime-specific code from code shared across deployable components. Put a genuinely shared contract or invariant in a neutral dependency. Small pieces of incidental logic can stay local when sharing would couple independent components.

## Naming consistency

- Follow the language and project conventions. Name types for the domain concept or contract they represent. Include implementation details in a name when callers rely on them.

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
- Map third-party errors in one place, not per call site.

## Calls to external systems

- Retry policy follows idempotency: retry idempotent reads on transient failures; never blindly retry non-idempotent writes. Where a write may have been applied, re-read state before deciding to retry.
- Every external call has a timeout and a bounded retry budget. Waits, counts and sizes dictated by the remote side (Retry-After, rate-limit resets, page counts, payload sizes) are external input: cap them and fail fast beyond the cap.
- Prefer documented structured output from external tools and services when available with the permissions the task already requires.

## Legacy dishonor

- If the part of code is copypasted from another code do not honor in by default as a good one just for the reason it pre-existed. If that copypasted code presents not optimal approach: inform user.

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
- **Require each layer to enforce only the security guarantees it can uphold.** Assign each guarantee to the layer that controls the operation across all relevant access paths. For example, an RPC server must authorize each request against the caller’s permissions for the requested method and resource. Client-side checks can prevent accidental calls. Server-side authorization must hold regardless of which client sends the request.
- **Prefer built-in security controls.** Use established mechanisms for isolation, authorization, and integrity. Keep integration code focused on configuring and invoking those controls. Describe best-effort checks according to what they actually enforce.
- **Preserve required workflows.** Keep the tools each workflow needs and run them with the minimum effective privileges. Treat code executed by a tool as having the privileges of that tool’s process.
- **Require evidence for security guarantees.** When introducing or changing a guarantee, add regression coverage at the enforcing boundary. Follow the [security guarantee checks in `gfn-testing`](../gfn-testing/SKILL.md#security-guarantee-checks).
- **Require owner approval to accept material security risks.** Record the decision in the project's designated source for accepted risks.

## Contracts and compatibility

- Preserve observable behavior in a refactor. Keep published and supported interfaces, schemas, and persisted data compatible unless the agreed scope includes a breaking change.
- For an intentional break, identify affected consumers and existing data. Use the applicable versioning and deprecation policy, and document the migration. Add transition mechanisms where supported consumers or existing data need them.
- Express enforceable contracts with types, schemas, or validators. Reject invalid values at the owning boundary. Use defaults for omitted optional inputs only when the defaults are documented and safe for supported consumers and existing data.
- Remove internal code and parameters made redundant by the change once you have checked callers, including indirect uses such as runtime registration. Treat changes to supported interfaces under the same compatibility rules.

## Configuration & portability

- Configuration should be explicit, versioned (when appropriate), and documented.
- Keep environment differences in config, not in code forks.
- Give each setting one authoritative source. Generate or explicitly identify derived values and copies so that ownership and update paths stay clear.
- Keep named constants and configuration near the scope that owns them. Document provenance, units, or constraints when they are needed to use or change a value safely.
- Before adding an input, default, or mapping, check whether its value can be derived from existing metadata or provided by the platform. Avoid identity mappings and redundant transformations.
- Never match the textual errors since they can be in another languages on some systems.

## Documentation

- Do not duplicate the same content as separate “for humans” and “for agents” versions.
- Avoid emojis in documentation and comments.
- Avoid documentation duplication by using a layered approach and links:
  - **Function/method docstrings**: detailed behavior/contract, inputs/outputs, edge cases.
  - **Class/module docs**: the big picture, invariants, and links to the relevant functions/methods for details.
  - **Module/package README**: the most general overview (architecture/usage), linking to module/class docs.
- Any deviation from the project’s current ideology/architecture or from common best practices must be documented: what we changed and why.
- Public functions/methods/classes/modules must include docstrings (or the language’s equivalent structured API documentation comments) in the same style/format adopted by the repository (be consistent within the project). A docstring states the contract and what is not obvious from the name and signature; it does not restate the code. A private helper whose name and signature say everything needs none.
- Keep docs close to the code they describe (README in the relevant directory/module): function/methods/classes/modules - in appropriate docstrings. Packages - in readme.md within package folder.
- Update documentation when changing behavior, public APIs, or operational requirements.
- When correctness or security relies on a dependency's behaviour, verify that behaviour in the dependency's source or official docs, pin it with a test, and document which guarantees come from the dependency and which are enforced by our code. Mark our own safeguards as such, so they are not removed as "already handled by the library".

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

- Before writing new code, first analyze the project for existing functionality that can be reused (internal utilities, shared modules, existing services, established patterns).
- For migrations and replacements, establish existing behavior and agreed scope before editing. Preserve behavior outside that scope. Identify which existing state needs conversion or reapplication. When normal change detection misses a contract change, use a deliberate trigger such as a schema version, revision, or hash of relevant inputs.
- When replacing a foundation (library, framework, client, platform), re-evaluate everything that was shaped around the old one: wrappers, error mapping, retries, test doubles, comments, design rationale. Code that is still used but whose original reason no longer holds is leftover, same as dead code.
- Adopt a dependency at the abstraction level it offers. Using a high-level library as a bare transport underneath a hand-written layer that duplicates its API needs a documented reason.
- For platform/framework/language-specific rules, in addition to this skill, also load the relevant skill (e.g. `gfn-python`, `gfn-terraform`).
- Avoid ad-hoc solutions. New changes must fit the project’s architecture and established patterns.
- Avoid “hotfixes” when a proper solution is feasible. If a hotfix is unavoidable, align it with the user and document the trade-offs and follow-up plan.
- Follow the code-organization principles used in the project (e.g., OOP-style codebases should remain OOP; modular codebases should remain modular; functional codebases should remain functional). If the requested functionality does not fit existing approaches, agree on the approach with the user before introducing a new paradigm.
- Regularly sanity-check that we are not reinventing the wheel: prefer mature, actively maintained libraries/tools (as of 2026) over bespoke implementations.
- Before adding a dependency for a narrow need, check whether the existing stack already covers it. Weigh the transitive footprint and the second set of failure modes, test doubles and updates it brings. Do not introduce a second client or stack for a protocol the project already speaks.
- However, when a mature higher-level dependency would cover the need and replace hand-written code around a lower-level one, propose migrating to it rather than extending the low-level layer; agree the migration scope with the user before starting.
- When introducing or using external dependencies, keep them up to date (as of 2026) unless the project documentation explicitly pins or forbids specific versions.
- When considering a library/framework/plugin/etc., always verify that it is updated frequently enough and that the chosen version is current for the year 2026.

## Testing (general expectations)

- Add/adjust tests when changing behavior.
- Prefer fast, deterministic tests; isolate external dependencies.
- Fix the root cause rather than encoding known bugs into tests.

## Size & maintainability (guidelines)

- If a function/method becomes hard to scan, split it.
- If a file/module becomes a “dumping ground”, reorganize around responsibilities.
- Prefer cohesive modules over large, interdependent ones.

## Private information

 - The exploration/intermediary artifacts like subagent code analysis results must never be committed.
 - All PII and infrastructure identification items must be replaced with example-style entities. e.g. domains - with example.com, usernames - with relevant example users, IP address with respective TEST-NET-1,2,3 IPs. Emails - with example emails and so forth.
 - When appropriate - the placeholders and monikers could be used.
 - The same applies to documentation and plans that goes to commit.
 - Sanitization covers branch history, not only the final diff: identifiers committed earlier on the branch must be removed by squash or rewrite before merge.

## Secrets naming
 - All secrets must be suffixed with a "secret", "password" or "key" words since models filter them out good by key. In case the entity by it's nature is not password o key, but rather "token" for example, the entity name should be suffexed with "secret" to indicate it's secrecy

---
name: gfn-architecture
description: Always use for every coding task, including fixes and refactoring, for all architecture and design work, and for every code or design review. Recognize patterns in the combined behavior. Check boundaries and look for higher-level implementations. Repeat the check on the finished code before declaring the task complete.
---
# Architecture

## Recognize the pattern you are implementing

Ask **what familiar mechanism do these pieces implement together?** Start with the proposed design. Before finishing a coding task, answer again from the actual code, even if the plan identified no pattern. During review, read the change together with the surrounding implementation. A small addition can complete a pattern that was hard to see earlier.

Trace a representative case across function and module boundaries. Describe how the pieces interact in domain terms, then name the pattern that explains those interactions. Check its defining properties against the code. If no pattern explains the behavior, keep the simplest clear implementation.

## Fit the design to the project

- Start from the requirements and applicable architecture decision records (ADRs). Follow the project's established organization. Agree with the user before introducing a new paradigm. Document deviations from the project architecture or accepted practice and explain why.
- Give each unit of code one clear purpose. Keep business logic independent of how data is presented, transported or stored. Split hard-to-scan functions and regroup unrelated code into cohesive modules with few dependencies.
- Respect private module boundaries. Reuse a supported interface when one exists. Share logic only when doing so reduces overall complexity and maintenance cost.
- Avoid unnecessary abstractions. Consider inlining a single-use helper when its caller would stay under roughly 300 lines and remain as readable. Keep the helper when it serves a purpose such as a stable public API, imminent reuse, test isolation, performance or a security boundary.

## Reuse at the right level

1. Before writing code, check the project for reusable functionality and established patterns. Reassess copied code on its merits and flag a poor inherited design to the user.
2. When you recognize a pattern, search by its name for existing implementations. Before adding any dependency, check the existing stack and platform. Prefer mature, actively maintained libraries or tools over custom implementations when they fit. Verify the required behavior in the source or official documentation.
3. Prefer a higher-level implementation that takes over the general mechanism while leaving the domain rules easy to read. Weigh the code removed against integration cost, transitive dependencies, additional failure modes, test doubles and maintenance. Do not add a second client or stack for an existing protocol.
4. Use the abstraction a dependency offers. If you use a high-level library as bare transport and reproduce its API, document the reason. If a mature higher-level dependency can replace custom code around a lower-level one, propose the migration and agree its scope with the user before starting.
5. Make the pattern recognizable in the structure of the code, including when a local implementation fits best. Refactor within scope. A reader should be able to see how the parts fit together from the code itself.

## Assign ownership

- **Configuration.** During planning, distinguish settings from constants. If unsure, list the uncertain settings and ask the user which should be configurable. Keep one authoritative source at the scope that owns each fact. Drive environment differences through configuration. Never hardcode domains, tenant names, branding or deployment-specific behavior. Check for platform-provided values or existing metadata before introducing inputs, defaults or mappings. Avoid identity mappings and redundant transformations.
- **Interfaces.** Keep test-only parameters out of production interfaces and test fixtures out of production code. Translate third-party errors at a single integration boundary. Preserve the error information callers rely on.
- **Security.** Assign each guarantee to the layer that controls the operation on every access path. Prefer built-in controls for isolation, authorization and integrity. Keep integration code focused on configuring and invoking those controls. Make the limits of best-effort checks explicit.
- **Deployment.** Prefer separate releases for resources with independent lifetimes when removing one would destroy the other. Where several controllers manage a resource, identify which one owns each field so reconciliation preserves other controllers' changes.
- **Builds.** Build once for identical inputs and reuse the artifact across deployment targets. Deployment fan-out alone does not require multiple builds.

## Migrations and compatibility

- For a migration or replacement, establish the existing behavior and agreed scope before editing. Identify intentional changes. Preserve all out-of-scope behavior, including execution order and external contracts. Reassess wrappers, error handling, retries, test doubles, comments and design rationale shaped by the old dependency. Treat obsolete workarounds as leftover code even if still called.
- Check who consumes a published interface or schema before changing it. If compatibility is at risk, ask the user whether to preserve it. Maintain backward compatibility only when explicitly requested. Get explicit agreement before adding a compatibility layer.

## Review the implementation

- Verify the result against the agreed contract, including any intentional changes. When a pattern applies, exercise a case that depends on its defining behavior.
- Compare the solution with simpler alternatives in light of the requirements and applicable ADRs. Verify that the documented design rationale matches the implementation.
- Check each new unit of code for opportunities to reuse or adapt existing behavior. Extend this check across the repository during a full review.
- For a pattern finding, identify the pieces that implement it together. Describe the maintenance burden or correctness risk. Explain which mechanics an alternative would replace and what integration would cost.

## Examples of pattern recognition

These examples illustrate how to infer a pattern from behavior. The code under review may implement an entirely different pattern or none at all.

- **Finite state machine (FSM).** Several handlers use the current state to determine which events are valid and which state follows each event. A transition table makes those relationships visible. A status field alone would be insufficient evidence.
- **Directed acyclic graph (DAG).** A runner repeatedly scans pending tasks and starts each one once its prerequisites succeed. The dependencies are acyclic. Expressing them as edges lets a scheduler with DAG support take over the ordering logic.

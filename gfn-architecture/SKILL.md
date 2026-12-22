---
name: gfn-architecture
description: CAPR (Coding Agent Public Rules) refers to the engineering rules provided by the gfn-* skills. Always use for every coding task, including fixes and refactoring, for all architecture and design work, and for every code or design review. Also use when coordinating work across tools and services to discover available platform features and integrations. Recognize patterns and look for higher-level tools that reduce maintenance, including in shell scripts and operational automation. Repeat the check on the finished code before declaring the task complete.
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

**Minimize the code the team has to own.** When a maintained library or tool meets the requirements, prefer it to writing and supporting the same behavior locally. Keep custom code focused on project-specific behavior. Include integration code and its tests when comparing maintenance costs.

1. Before writing code, check the project for reusable functionality and established patterns. Reassess copied code on its merits and flag a poor inherited design to the user.
2. Before adding a dependency, check the existing stack and platform. When you recognize a pattern, search by its name for mature, actively maintained implementations. Verify the required behavior in the source or official documentation.
3. Prefer higher-level implementations that take over the general mechanism and leave the domain rules easy to read. Weigh the code removed against transitive dependencies and additional failure modes. Do not add a second client or stack for an existing protocol.
4. Use the abstraction a dependency offers. If you use a high-level library as bare transport and reproduce its API, document the reason. If a mature higher-level dependency can replace custom code around a lower-level one, propose the migration and agree its scope with the user before starting.
5. Make the pattern recognizable in the structure of the code, including when a local implementation fits best. Refactor within scope. A reader should be able to see how the parts fit together from the code itself.

### Discover and use platform capabilities

For each platform or service involved in a task, look for native features and integrations that can help achieve the requested outcome, even when CAPR does not mention them. Check official documentation as needed and verify what is available in the actual environment. Use project guidance and recent examples to identify established workflows.

Use relevant capabilities on your own initiative when the task authorizes their effects, they require no additional administrative setup and they preserve the organization's established workflow. Prefer features that enforce dependencies or eliminate manual coordination across systems.

If a useful capability requires administrative setup or would improve on an established workflow, follow the current process where feasible. Recommend the improvement to the user, explaining the observed limitation and what would need to change to get the benefit.

## Choose how to automate a task

Apply the same reuse rule to operational work. Start with an existing tool or a native platform feature. Choose how to implement any remaining automation by its expected lifetime and where it must run.

- **One-off work.** Use ad hoc shell for exploration or a genuinely temporary operation. Keep it out of the repository. If future runs will rely on it, reassess the solution before committing it.
- **Inline shell.** Limit shell in maintained workflows to simple operations such as a `sed` substitution or inline CI/CD steps that connect existing tools. Evaluate the whole operation even when it spans multiple steps.
- **Long-lived automation.** Prefer Ansible over custom shell for repeatable operations so they remain portable across environments. This includes setup that runs only once per installation.
- **Standalone shell scripts.** Commit a shell script only if Ansible cannot manage the target or the execution environment makes Ansible impractical or disproportionately costly. Check whether an existing control node can do the work. Explain the constraint in review and limit the script to the part that requires it.

## Assign ownership

- **Configuration.** During planning, distinguish settings from constants. If unsure, list the uncertain settings and ask the user which should be configurable. Keep one authoritative source at the scope that owns each fact. Drive environment differences through configuration. Never hardcode domains, tenant names, branding or deployment-specific behavior. Check for platform-provided values or existing metadata before introducing inputs, defaults or mappings. Avoid identity mappings and redundant transformations.
- **Interfaces.** Keep test-only parameters out of production interfaces and test fixtures out of production code. Translate third-party errors at a single integration boundary. Preserve the error information callers rely on.
- **Security.** Assign each guarantee to the layer that controls the operation on every access path. Prefer built-in controls for isolation, authorization and integrity. Keep integration code focused on configuring and invoking those controls. Make the limits of best-effort checks explicit.
- **Deployment.** Prefer separate releases for resources with independent lifetimes when removing one would destroy the other. Where several controllers manage a resource, identify which one owns each field so reconciliation preserves other controllers' changes.
- **Builds.** Build once for identical inputs and reuse the artifact across deployment targets. Deployment fan-out alone does not require multiple builds.

## Own the outcome across dependencies

Verify the agreed outcome where consumers observe it, even when another component controls the behavior.

Before attributing a failure to a dependency or the operating environment, show how the evidence isolates its contribution. Check whether our integration also contributes. Label unconfirmed causes as hypotheses. Assess whether the dependency can meet the requirement under the agreed conditions.

Address causes within scope. If the remaining work exceeds your authority, escalate the impact and evidence to someone who can resolve the blocker or authorize a change. Keep unmet requirements open even after confirming an external cause. If the contract [changes through escalation](#when-to-revisit-the-design), verify the outcome against the revised contract.

## When to revisit the design

When preparing a fix or reviewing it at any stage, revisit the design if any of these conditions apply.

- The same guarantee fails again after an attempted fix, even for a different caller or through a different path.
- A fix resolves one failure but introduces another by changing timing or state ownership.
- The proposed fix would bypass the component's usual abstraction or modify a lower layer, even on the first attempt. This trigger excludes operations the component is designed to perform at that layer. It also excludes reuse of a workaround within the scope documented in the register before the current change.

Record all deliberate workarounds in one repository-wide register. Use the project's existing register or ADR collection. If neither exists, use `docs/workarounds.md`. Define the scope of each workaround. Explain how it works and why the required behavior depends on it. When introducing or changing a workaround, call it out to the user and link to its entry.

State what callers should observe. Cite the design or code revision that demonstrates each failure and identify any shared assumption. When crossing an abstraction boundary triggers reassessment, check how the component uses the abstraction and distinguish a defect in the lower layer from a gap in the documented contract.

Keep the fix local when the evidence supports a local cause. **Escalate design problems before reporting review results or attempting another fix based on the same assumption.**

Use source history, reviews, tickets and ADRs to identify the person or agent who made the decision. Treat commit authorship as a lead. Escalate to that person or agent with evidence for the finding and attribution. State what decision you need. Each intermediary must forward the full escalation until it reaches that decision-maker. If they are unknown or unreachable, ask the task assigner to identify them or route the escalation to the current owner.

Before changing the architecture, component ownership or an agreed contract, obtain an explicit decision through escalation from someone authorized to approve the change. Obtain the user's agreement where required. Relay the decision to whoever raised the escalation.

Continue investigating and verifying within scope while waiting. Check every failure scenario against the revised design and, once implemented, verify what callers observe.

## Migrations and compatibility

- For a migration or replacement, establish the existing behavior and agreed scope before editing. Identify intentional changes. Preserve all out-of-scope behavior, including execution order and external contracts. Reassess wrappers, error handling, retries, test doubles, comments and design rationale shaped by the old dependency. Treat obsolete workarounds as leftover code even if still called.
- Check who consumes a published interface or schema before changing it. If compatibility is at risk, ask the user whether to preserve it. Maintain backward compatibility only when explicitly requested. Get explicit agreement before adding a compatibility layer.

## Review the implementation

- Before finishing, check whether a platform feature can handle any remaining manual coordination or follow-up. [Use it when appropriate](#discover-and-use-platform-capabilities) or explain what prevents its use.
- Verify the result against the agreed contract, including any intentional changes. When a pattern applies, exercise a case that depends on its defining behavior.
- Compare the solution with simpler alternatives in light of the requirements and applicable ADRs. Verify that the documented design rationale matches the implementation.
- Check each new unit of code for reuse opportunities. Extend this check across the repository during a full review. Before committing and during review, check the diff for one-off scripts and commands that have grown into maintained automation.
- For a pattern finding, identify the pieces that implement it together. Describe the maintenance burden or correctness risk. Explain which mechanics an alternative would replace and what integration would cost.

## Examples of pattern recognition

These examples illustrate how to infer a pattern from behavior. The code under review may implement an entirely different pattern or none at all.

- **Finite state machine (FSM).** Several handlers use the current state to determine which events are valid and which state follows each event. A transition table makes those relationships visible. A status field alone would be insufficient evidence.
- **Directed acyclic graph (DAG).** A runner repeatedly scans pending tasks and starts each one once its prerequisites succeed. The dependencies are acyclic. Expressing them as edges lets a scheduler with DAG support take over the ordering logic.

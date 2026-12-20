---
name: gfn-architecture
description: Always use for every coding task, including fixes and refactoring, for all architecture and design work, and for every code or design review. Recognize patterns and look for higher-level tools that reduce maintenance, including in shell scripts and operational automation. Repeat the check on the finished code before declaring the task complete.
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

## Recognize when a fix calls for design reassessment

When preparing or reviewing a fix, reassess the design if any of the following conditions apply.

- The same behavioral guarantee fails again after an attempted fix, even through a different caller or failure path.
- A fix resolves one failure path and introduces another by changing when an operation takes effect, how it waits, or which component owns the state.
- The proposed fix requires bypassing the abstraction the component normally uses or changing a lower layer. This applies even to the first proposed fix.

Apply this check during design review, code review, and re-review. State what callers should observe. Trace each failure against the design or code revision where it occurs. Cite the evidence and identify any shared design assumption. Use a scoped fix when the evidence shows a local cause.

When a fix crosses an abstraction boundary, check how the component uses the abstraction against its documented contract. Explain why the fix needs to cross that boundary. Distinguish a demonstrated defect in the lower layer from a mismatch between the abstraction and the required behavior. For example, inspecting kernel traces to diagnose a TCP client is routine. A proposed change to the network driver to fix that client triggers reassessment.

If the evidence points to a design problem, escalate before returning the review result or making another fix that relies on the same assumption. **A decision to change the architecture, component ownership, or an agreed contract may be made only through escalation.**

Identify the person or agent who made the architectural decision at issue. Check the available source history, related pull or merge requests, tickets, and architecture decision records (ADRs). Use commit authorship as a lead and look for evidence of who made the decision.

Escalate to that person or agent. Explain what failed, cite the evidence for the finding and the attribution, and state what decision is needed. When the delegation channel is needed to reach them, each intermediary, including an agent manager, must forward the escalation with that context until it reaches them. If the decision-maker is still unknown or unreachable, tell the task assigner what you found and ask them to identify or reach the decision-maker, or to route the escalation to the current owner of the decision.

Wait for an explicit decision from someone with authority over the change before implementing it. When these rules require the user's agreement, obtain it through the escalation. Relay the decision back to the person or agent who raised the escalation.

Continue investigation and verification within the agreed scope while waiting. During design review, check each identified failure scenario against the revised design. When implementation exists, verify the resulting behavior at the boundary where callers observe it.

## Migrations and compatibility

- For a migration or replacement, establish the existing behavior and agreed scope before editing. Identify intentional changes. Preserve all out-of-scope behavior, including execution order and external contracts. Reassess wrappers, error handling, retries, test doubles, comments and design rationale shaped by the old dependency. Treat obsolete workarounds as leftover code even if still called.
- Check who consumes a published interface or schema before changing it. If compatibility is at risk, ask the user whether to preserve it. Maintain backward compatibility only when explicitly requested. Get explicit agreement before adding a compatibility layer.

## Review the implementation

- Verify the result against the agreed contract, including any intentional changes. When a pattern applies, exercise a case that depends on its defining behavior.
- Compare the solution with simpler alternatives in light of the requirements and applicable ADRs. Verify that the documented design rationale matches the implementation.
- Check each new unit of code for reuse opportunities. Extend this check across the repository during a full review. Before committing and during review, check the diff for one-off scripts and commands that have grown into maintained automation.
- For a pattern finding, identify the pieces that implement it together. Describe the maintenance burden or correctness risk. Explain which mechanics an alternative would replace and what integration would cost.

## Examples of pattern recognition

These examples illustrate how to infer a pattern from behavior. The code under review may implement an entirely different pattern or none at all.

- **Finite state machine (FSM).** Several handlers use the current state to determine which events are valid and which state follows each event. A transition table makes those relationships visible. A status field alone would be insufficient evidence.
- **Directed acyclic graph (DAG).** A runner repeatedly scans pending tasks and starts each one once its prerequisites succeed. The dependencies are acyclic. Expressing them as edges lets a scheduler with DAG support take over the ordering logic.

---
name: gfn-architecture
description: Always use for every coding task, including fixes and refactoring, for all architecture and design work, and for every code or design review. Identify established patterns in the combined behavior and check for higher-level implementations. Repeat the check on the finished code before declaring the task complete.
---
# Recognize the pattern you are implementing

Ask **what familiar mechanism do these pieces implement together?** Start with the proposed design. Before finishing a coding task, answer again from the actual code, even if the plan identified no pattern. During review, read the change together with the surrounding implementation. A small addition can complete a pattern that was hard to see earlier.

## Read the behavior as a whole

Trace a representative case across function and module boundaries. Describe how the pieces interact in domain terms, then name the pattern that explains those interactions. Check its defining properties against the code.

If no pattern explains the behavior, keep the simplest clear implementation.

## Use the abstraction you found

1. Search by the pattern's name. Check what the project and its platform already provide, then look for maintained higher-level libraries. Verify the required behavior in the documentation or source.
2. Prefer an implementation that takes over the general mechanism while leaving the domain rules easy to read. Compare the custom logic it removes with the integration code and constraints it adds. Follow the dependency and migration rules in `gfn-code`.
3. Make the pattern recognizable in the structure of the code, including when a local implementation fits best. Refactor within scope. A reader should be able to see how the parts fit together from the code itself.
4. Verify the resulting behavior against the original contract. Exercise a case that depends on the defining behavior of the pattern.

In review, point to the code that collectively implements the pattern. Explain which mechanics a higher-level alternative would replace and what it would cost. Ground findings in a concrete maintenance burden or correctness risk.

## Examples of pattern recognition

These examples illustrate how to infer a pattern from behavior. The code under review may implement an entirely different pattern or none at all.

- **Finite state machine (FSM).** Several handlers use the current state to determine which events are valid and which state follows each event. A transition table makes those relationships visible. A status field alone would be insufficient evidence.
- **Directed acyclic graph (DAG).** A runner repeatedly scans pending tasks and starts each one once its prerequisites succeed. The dependencies are acyclic. Expressing them as edges lets a scheduler with DAG support take over the ordering logic.

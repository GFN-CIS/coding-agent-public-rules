---
name: gfn-architecture
description: Always use for every coding task, including fixes and refactoring, for all architecture and design work, and for every code or design review. Identify established patterns in the combined behavior and check for higher-level implementations. Repeat the check on the finished code before declaring the task complete.
---
# Recognize the pattern you are implementing

Ask **what familiar mechanism do these pieces implement together?** Start with the proposed design. Before finishing a coding task, answer again from the actual code, even if the plan identified no pattern. During review, read the change together with the surrounding implementation. A small addition can complete a pattern that was hard to see earlier.

## Read the behavior as a whole

Trace a representative case across function and module boundaries. Describe how the pieces interact in domain terms, then name the pattern that explains those interactions. Check its defining properties against the code.

- If the current state determines which events are valid and which state follows, the handlers collectively implement a finite state machine (FSM). Make the states and legal transitions readable together, for example in a transition table. A status field alone is insufficient evidence.
- If tasks declare prerequisites and can run as soon as those prerequisites succeed, look for a dependency graph. For acyclic dependencies, express the edges directly and check whether the existing scheduler can execute the DAG.

If no pattern explains the behavior, keep the simplest clear implementation.

## Use the abstraction you found

1. Search by the pattern's name. Check what the project and its platform already provide, then look for maintained higher-level libraries. Verify the required behavior in the documentation or source.
2. Prefer an implementation that takes over the general mechanism while leaving the domain rules easy to read. Compare the custom logic it removes with the integration code and constraints it adds. Follow the dependency and migration rules in `gfn-code`.
3. Make the pattern recognizable in the structure of the code, including when a local implementation fits best. Refactor within scope. Renaming scattered handlers to include `FSM` still leaves readers to reconstruct the transitions.
4. Verify the resulting behavior against the original contract. For an FSM, exercise a valid transition and an event that is invalid in the current state.

In review, point to the code that collectively implements the pattern. Explain which mechanics a higher-level alternative would replace and what it would cost. Ground findings in a concrete maintenance burden or correctness risk.

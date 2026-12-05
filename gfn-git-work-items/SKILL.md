---
name: gfn-git-work-items
description: Use when drafting or editing a repository issue, a pull or merge request, or a commit message that references a work item. Covers ticket references and automatic closing in Git repositories.
---

# Work Items in Git Repositories

## Repository issues and change requests

- Use the target repository's issue and change request templates. For an issue, write a specific title, explain the problem or desired result, and give reviewers a way to verify the outcome. For a bug, include the affected environment, reproduction steps, and expected and observed behavior where known.
- In a pull or merge request, say what changed, why, and what was verified. Call out any part of a linked ticket that still needs work. Follow the repository's commit message convention.

## Reference or close a ticket

- Use the ticket tracker's canonical identifier or URL. For a reference without closing, use the repository's convention, such as `Refs #123` for an issue in the same repository or `Refs PROJ-123` for an integrated tracker. Use a direct ticket URL when a short reference is ambiguous or the integration is unknown.
- Use a closing reference only when the change fully addresses the ticket and the user or documented project workflow calls for closing it. Verify that the repository host and tracker support the syntax, the integration permits the transition, and the change targets the required branch. Use an ordinary reference if those conditions are unknown.
- Prefer `Closes` in the pull or merge request description where supported. Treat `Fixes` and `Resolves` as closing keywords where the host or integration recognizes them. Use the syntax for that tracker and one closing reference per ticket.
- Check the final description and relevant commit messages for unintended closing references, including text generated from branch names or templates. Verify the actual ticket status before reporting it as closed.

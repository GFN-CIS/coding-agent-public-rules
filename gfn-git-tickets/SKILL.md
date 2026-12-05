---
name: gfn-git-tickets
description: Use when preparing tickets for a Git repository or referencing tickets from pull requests, merge requests, or commits. Covers built-in and external trackers and automatic closing.
---

# Tickets and Git Changes

## Tickets and change requests

- Use the ticket tracker specified by the user or established by the project. If the project tracks work in an external tracker, use or create the ticket there as requested, then reference it from the pull or merge request. Avoid duplicating it as an issue on the repository host.
- Use the owning tracker's project template. For a ticket, write a specific title, explain the problem or desired result, and give reviewers a way to verify the outcome. For a bug, include the affected environment, reproduction steps, and expected and observed behavior where known.
- Use the repository's pull or merge request template. Say what changed, why, and what was verified. Call out any part of a linked ticket that still needs work. Follow the repository's commit message convention.

## Reference or close a ticket

- Before writing a pull or merge request description with ticket references, consult the repository's contribution guidelines and the documentation for the integrations the project uses between its source control platform (SCM) and ticket tracker. Check where to put the ticket reference, which syntax the integration recognizes, and which forms trigger comments, status transitions, or closure.
- Use the ticket tracker's canonical identifier or URL. For a reference without closing, use the repository's convention, such as `Refs #123` for an issue in the same repository or `Refs PROJ-123` for an integrated tracker. Use a direct ticket URL when a short reference is ambiguous or the integration is unknown.
- Use a closing reference only when the change fully addresses the ticket and the user or documented project workflow calls for closing it. Verify that the configured integration permits the transition and that the change targets the required branch. Use an ordinary reference if those conditions are unknown.
- Prefer `Closes` in the pull or merge request description where supported. Treat `Fixes` and `Resolves` as closing keywords where the host or integration recognizes them. Use the syntax for that tracker and one closing reference per ticket.
- Check the final description and relevant commit messages for unintended closing references, including text generated from branch names or templates. Verify the actual ticket status before reporting it as closed.

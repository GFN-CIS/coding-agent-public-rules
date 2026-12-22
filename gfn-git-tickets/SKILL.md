---
name: gfn-git-tickets
description: Use when preparing repository tickets, creating or updating pull or merge requests, or referencing tickets from commits. Covers built-in and external trackers, dependent merge requests, auto-merge, and automatic ticket closure.
---

# Tickets and Git Changes

## Tickets and change requests

- Use the ticket tracker specified by the user or established by the project. If the project tracks work in an external tracker, use or create the ticket there as requested, then reference it from the pull or merge request. Avoid duplicating it as an issue on the repository host.
- Use the owning tracker's project template. For a ticket, write a specific title, explain the problem or desired result, and give reviewers a way to verify the outcome. For a bug, include the affected environment, reproduction steps, and expected and observed behavior where known.
- Apply [Respect the Human Reader](../gfn-code/SKILL.md#respect-the-human-reader) when filling in the repository's pull or merge request template. Keep the description to a ticket reference and a brief account of what changed and why. Leave the problem statement, background, and requirements in the ticket. Follow the repository's commit message convention.

## GitLab merge requests

- When a change spans multiple repositories with dependent merge requests, identify the required merge order and set native [merge request dependencies](https://docs.gitlab.com/user/project/merge_requests/dependencies/) where the GitLab subscription supports them. Set each dependency on the MR that must wait for its prerequisite MR to merge. Verify the configured dependencies and avoid cycles. Where the feature is unavailable, keep dependent MRs blocked through the project's supported workflow and record the required order.
- If an MR is ready for review and may merge without a separate decision once its required reviews and merge checks pass, set [auto-merge](https://docs.gitlab.com/user/project/merge_requests/auto_merge/) as soon as the platform permits. Verify that required approvals and other merge gates are enforced before enabling it. For dependent MRs, configure dependencies first and enable auto-merge on the eligible MRs so GitLab can merge them in order once their respective gates pass. Check whether auto-merge needs to be reinstated after updates to the MR.
- Verify that every intermediate merged state is acceptable. If all related MRs must be reviewed before any can merge, enforce that additional gate before enabling auto-merge. Dependencies enforce merge order, not approval of the whole set in advance.
- For a ticket spanning several MRs, configure automatic closure only on an MR whose merge guarantees that all required changes have merged, subject to the ticket closure rules below. Otherwise, use ordinary references and close the ticket through the agreed workflow once all required changes are verified.

## Reference or close a ticket

- Before writing a pull or merge request description with ticket references, consult the repository's contribution guidelines and the documentation for the integrations the project uses between its source control platform (SCM) and ticket tracker. Check where to put the ticket reference, which syntax the integration recognizes, and which forms trigger comments, status transitions, or closure.
- Write the ticket reference as plain text using the tracker's canonical identifier, without a URL or Markdown hyperlink. Follow the repository's convention, such as `Refs #123` for a local issue or `Refs PROJ-123` for an external ticket. If the integration is unknown, use the plain identifier without a closing keyword.
- Use a closing reference only when the change fully addresses the ticket and the user or documented project workflow calls for closing it. Verify that the configured integration permits the transition and that the change targets the required branch. Use an ordinary reference if those conditions are unknown.
- Prefer `Closes` in the pull or merge request description where supported. Treat `Fixes` and `Resolves` as closing keywords where the host or integration recognizes them. Use the syntax for that tracker and one closing reference per ticket.
- Check the final description and relevant commit messages for unintended closing references, including text generated from branch names or templates. Verify the actual ticket status before reporting it as closed.

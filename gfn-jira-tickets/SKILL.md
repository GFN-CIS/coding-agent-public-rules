---
name: gfn-jira-tickets
description: Use when drafting, creating, or editing Jira tickets, or when asked to format a Jira Smart Commit.
---

# Jira Tickets

## Draft or edit a ticket

- Use the target project's template, issue types, and required fields. Take the priority, assignee, and other optional fields from the request or the project's conventions.
- Apply [Respect the Human Reader](../gfn-code/SKILL.md#respect-the-human-reader). Write a specific summary and give the reader the context needed to understand why the work matters. Refer to existing material when it already covers the details. For a task or story, describe the desired outcome and give observable acceptance criteria. For a bug, capture the affected environment or version, reproduction steps, and expected and observed behavior. Mark missing evidence as unknown.
- Use Jira's relationship fields for confirmed parents, blockers, or related issues. Preserve unrelated fields when editing an existing ticket. For links from a Git change, follow [the ticket reference rules](../gfn-git-tickets/SKILL.md#reference-or-close-a-ticket).

## Blocking links

- Before linking, state which ticket blocks the other in plain language. Check the link type's configured outward and inward labels before assigning either ticket to an API field.
- With the standard `Blocks` link type, if `PROJ-123` blocks `PROJ-456`, set `outwardIssue` to `PROJ-123` and `inwardIssue` to `PROJ-456` in the create-link request. Jira displays `blocks PROJ-456` on `PROJ-123` and `is blocked by PROJ-123` on `PROJ-456`.
- When reading a ticket's `issuelinks`, the field identifies the other ticket and selects the label shown on the current ticket. Read back both tickets after writing the link and verify the labels match the intended dependency.

See [Jira's issue linking model](https://developer.atlassian.com/cloud/jira/platform/issue-linking-model/) and the [create-link API](https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-links/#api-rest-api-3-issuelink-post).

## Smart Commits

- Use a Smart Commit only for a requested Jira action and only when the connected integration supports it. Put the issue key and commands together on a single-line commit message. For references from pull or merge request descriptions, use the ordinary ticket reference rules.
- Use `PROJ-123 #comment Verified the fix` to add a comment or `PROJ-123 #time 2h 30m` to log the requested time. For a transition, verify its actual name in the issue's current workflow. For example, use `PROJ-123 #finish-work` only if that transition is available.
- Check that the commit identity maps to a Jira user with permission for the requested action. Use one mechanism per action. Before retrying a Smart Commit or repeating the action directly in Jira, check the issue for the comment, time entry, or status change.

See [Atlassian's Smart Commits documentation](https://support.atlassian.com/jira-software-cloud/docs/process-issues-with-smart-commits/) for command details.

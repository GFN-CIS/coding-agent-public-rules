---
name: gfn-jira-tickets
description: Use when drafting, creating, or editing Jira tickets, or when asked to format a Jira Smart Commit.
---

# Jira Tickets

## Draft or edit a ticket

- Use the target project's template, issue types, and required fields. Take the priority, assignee, and other optional fields from the request or the project's conventions.
- Write a specific summary and include enough context to explain why the work matters. For a task or story, describe the desired outcome and give observable acceptance criteria. For a bug, capture the affected environment or version, reproduction steps, and expected and observed behavior. Mark missing evidence as unknown.
- Use Jira's relationship fields for confirmed parents, blockers, or related issues. Preserve unrelated fields when editing an existing ticket. For links from a Git change, follow [the work item reference rules](../gfn-git-work-items/SKILL.md#reference-or-close-a-ticket).

## Smart Commits

- Use a Smart Commit only for a requested Jira action and only when the connected integration supports it. Put the issue key and commands together on a single-line commit message. For references from pull or merge request descriptions, use the ordinary work item reference rules.
- Use `PROJ-123 #comment Verified the fix` to add a comment or `PROJ-123 #time 2h 30m` to log the requested time. For a transition, verify its actual name in the issue's current workflow. For example, use `PROJ-123 #finish-work` only if that transition is available.
- Check that the commit identity maps to a Jira user with permission for the requested action. Use one mechanism per action. Before retrying a Smart Commit or repeating the action directly in Jira, check the issue for the comment, time entry, or status change.

See [Atlassian's Smart Commits documentation](https://support.atlassian.com/jira-software-cloud/docs/process-issues-with-smart-commits/) for command details.

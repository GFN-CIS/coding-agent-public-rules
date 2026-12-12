---
name: gfn-ansible
description: Use when writing or reviewing Ansible tasks, playbooks, roles or configuration. Search beyond project dependencies for publicly available, actively maintained alternatives before using ansible.builtin.command or ansible.builtin.shell.
---
## Required standards

Apply together with skills `gfn-code` and `gfn-infrastructure`.

# Ansible Rules

## Choose the implementation

Apply the [automation rules in `gfn-architecture`](../gfn-architecture/SKILL.md#choose-how-to-automate-a-task) to the operation as a whole.

- Do not use `ansible.builtin.shell` or `ansible.builtin.command` when a publicly available, actively maintained module, role or library provides the required behavior. Search beyond the project's installed collections and declared dependencies. This also applies to short names and indirect calls through scripts or other command runners.
- When only part of an operation lacks support, limit direct execution to that part. Use `ansible.builtin.command` for direct invocation. Use `ansible.builtin.shell` only when shell features are necessary.
- Avoid generating shell scripts from templates. Pass input as data to a fixed command or script.

## Execution

- Scope `become` to the tasks or blocks that need it. Avoid enabling it globally for a host.
- Whenever possible, validate inputs and assert environment prerequisites before changing the system.

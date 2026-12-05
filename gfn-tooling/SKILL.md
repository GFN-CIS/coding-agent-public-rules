---
name: gfn-tooling
description: Use when choosing how to obtain, version, or isolate tools for development, CI/CD, or target environments.
---

# Tooling

## Project-integrated tools

Use the project's existing dependency workflow when a tool needs to import project code, load project dependencies or plugins, or be called as a library by the project. Use the same manifest, lockfile, and runner when that workflow runs in a container.

## Standalone tools

A tool that operates on files or artifacts through a CLI can use its own runtime, even when it is part of the project's workflow. A Python CLI that analyzes files in a Java repository is a standalone tool.

For ordinary standalone tools, reuse an installed version that meets the requirements or prefer the platform package manager where system package changes are appropriate. If it cannot provide a suitable version in the current environment, use an on-demand runner such as `uvx` or `npm exec` with an explicit version. Use a dedicated environment when the preceding options cannot supply the required setup.

## When to isolate execution

Consider a container when:

- The tool has heavy dependencies, requires conflicting versions, or would materially change a shared host or runner.
- The tool is permitted to run but warrants reduced trust because its packaging, dependencies, or update channel are harder to control. Apply the project's supply-chain requirements to the image and its contents before execution.
- The security model requires a separate execution boundary. For example, a stdio MCP server may need to run outside the proxy's credential context, with access limited to the resources the server needs.
- The container can be subject of a considertion only when a tool already has a well-supported containerized image. 

Use the container runtime available where the tool will run. Grant only the files, credentials, privileges, and network access required for the task. Use stdin and stdout when they are sufficient. For example, a Pandoc image can supply the LaTeX toolchain, read Markdown from stdin, and return a PDF on stdout without a workspace mount. If isolation is required, use an environment that provides the required boundary before running the tool.

## CI/CD

Declare recurring tools in the existing pipeline toolchain and reuse shared tooling where it fits. Keep one authoritative version per tool or image. For containerized jobs, pin the image by digest in the existing configuration. Use the declared toolchain consistently so a missing version or image fails the job visibly.

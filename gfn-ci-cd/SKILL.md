---
name: gfn-ci-cd
description: Use when creating or reviewing CI/CD configuration — pipeline files such as `.gitlab-ci.yml`, `.github/workflows/`, or `Jenkinsfile`, plus build, test, and deployment jobs. Covers verifying the effective pipeline, reusing shared components, avoiding redundant builds, executing new gates, and pinning toolchain versions.
---
# CI/CD Rules

These rules supplement skill `gfn-code` for continuous integration, builds, and deployments. Apply skill `gfn-tooling` when selecting how to provision or isolate a tool.

- **Keep inline steps small.** Follow the [automation rules in `gfn-architecture`](../gfn-architecture/SKILL.md#choose-how-to-automate-a-task). A step can invoke a tool and pass its output to the next step. When commands start managing state or implementing recovery, apply the long-lived automation rules. This also applies inside reusable workflows and composite actions.
- **Verify the effective pipeline.** Check which jobs execute for relevant events and refs (branches, merge requests, tags, protected refs). Verify rule ordering, dependencies, and deployment gates. A green pipeline is insufficient when required checks did not run.
- **Reuse shared components.** Prefer established build, test, and deployment components over copied pipeline logic. Centralize shared toolchain versions; introduce consumer-specific overrides only when justified.
- Apply the [build reuse rule in `gfn-architecture`](../gfn-architecture/SKILL.md#assign-ownership). Check whether the environment or zone actually changes the build inputs before expanding the build matrix.
- **Protect component contracts.** Identify consumers, including users of moving version references, before changing shared component inputs, outputs, or behavior. Communicate and version breaking changes according to the component's release policy.
- **Execute new gates.** A newly added quality gate must be executed at least once before merge and shown able to fail. Advisory checks are explicitly non-blocking in pipeline configuration, not by accident of tool behaviour, and their output is kept as an artifact.
- **Pin once.** Pin a toolchain version exactly once (lockfile, image digest); everywhere else, including developer-facing constraints, use compatible ranges.

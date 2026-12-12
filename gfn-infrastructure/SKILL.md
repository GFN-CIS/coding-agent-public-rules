---
name: gfn-infrastructure
description: Use when writing or reviewing infrastructure declarations in any technology (Terraform, Helm, cloud config). Covers native functions over templating, configuration at its natural ownership scope, and tracing the deployed path for externally reachable changes.
---
## Required standards

Apply together with `gfn-code` and `gfn-architecture`.

# General infrastructure declaration/coding rules 

1. Use native functions to obtain values whenever the system provides them. Avoid recreating lookups in templates.
2. Apply [configuration ownership](../gfn-architecture/SKILL.md#assign-ownership) to infrastructure. Put shared environment facts at environment scope and service invariants in service definitions or shared templates.
3. For changes to externally reachable behavior, trace the deployed path through routing, runtime configuration, services, and consumers. Verify behavior against the target deployment topology; local checks may miss environment-specific routing and policies.

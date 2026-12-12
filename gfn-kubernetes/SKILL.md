---
name: gfn-kubernetes
description: Use when writing or reviewing Kubernetes manifests or Helm charts, e.g. `Chart.yaml`, `_helpers.tpl`, workload or PV/PVC definitions. Covers official chart reuse, keeping persistent data in a separate release, in-cluster secrets, and Terraform/Rancher annotation drift.
---
## Required standards

Apply `gfn-code` and `gfn-infrastructure`. Follow [release and field ownership in `gfn-architecture`](../gfn-architecture/SKILL.md#assign-ownership).

1. Apply the [automation rules in `gfn-architecture`](../gfn-architecture/SKILL.md#choose-how-to-automate-a-task) to Jobs and Helm hooks. For example, a short script can be appropriate when a Job must run inside the cluster and adding an Ansible runtime would be disproportionate. First check whether the container can invoke the required tool directly.
1. Don't make _helpers.tpl boierplate. Split it into meaningful files.
1. Prefer a separate Helm release for persistent data such as PVs and PVCs so uninstalling the application preserves the data.
1. When using helm charts, always look for official charts or actively maintained 3rd party charts, rather than reinventing the wheel. If chart exists consider pros and cons (vendor chart complexity vs vendoring own one) if you don't have a string opinion which to use - ask user. 
1. When secret is used only in cluster - like secret for in-cluster service for in-cluster consumer, prefer to born secret inside cluster and store it in cluster. 
1. Configure drift detection so Terraform preserves annotations managed by Rancher or Helm and each tool can still detect drift in its own fields.


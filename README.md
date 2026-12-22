# Agentic coding bible

Coding Agent Public Rules (CAPR) are **public** coding rules for both humans and automated
agents, kept language-agnostic and free of project-specific details or IP.
When a task refers to CAPR, apply the relevant installed `gfn-*` skills.

Each rule set is an OpenCode/agent skill at `gfn-<name>/SKILL.md`. An agent loads
skills selectively by their `description` — only the ones relevant to the current
change — instead of reading the whole repository.

Skill IDs are globally unique, always carry the `gfn-` prefix, and the `name` in the
frontmatter must equal the directory name. CI (`scripts/check-skills.py`) enforces this.

## Skills

| Skill | Applies to |
|---|---|
| `gfn-architecture` | Always for coding, architecture and design work, and code or design reviews |
| `gfn-code` | Any code change, any language (application or infrastructure) |
| `gfn-testing` | Writing or reviewing tests; any change needing test coverage |
| `gfn-code-reviewing` | Any code review |
| `gfn-code-health-check` | On-request quantitative code-health analysis (not auto-listed) |
| `gfn-git-tickets` | Repository and external tickets, pull and merge request workflows, dependencies, auto-merge, and ticket references and closure |
| `gfn-jira-tickets` | Drafting and editing Jira tickets and formatting requested Smart Commits |
| `gfn-python` | Python code (`.py`, `pyproject.toml`, Python tests) |
| `gfn-terraform` | Terraform / OpenTofu / terragrunt (`.tf`) |
| `gfn-ansible` | Ansible playbooks and roles |
| `gfn-ci-cd` | CI/CD pipelines, builds, deployments |
| `gfn-tooling` | Tool installation, versioning, and isolation for development and CI/CD |
| `gfn-docker` | Dockerfiles and long-lived containers |
| `gfn-infrastructure` | Infrastructure declarations in any technology |
| `gfn-kubernetes` | Kubernetes manifests and Helm charts |

## Using the skills

The same skills ship two ways; pick one per machine.

### OpenCode 2, auto-updating (npm plugin)

Requires OpenCode 2.0.4 or later. Add the package to `plugins` in the global `opencode.json`:

```json
{ "plugins": ["@gfn-cis/coding-agent-public-rules@latest"] }
```

OpenCode re-resolves `@latest` on its own schedule (observed: days, not every start), and the
background service loads plugins once, so a new release lands only after both. To take it now:
`opencode plugin update`, then restart the service. Pin a version (`@0.1.0`) to freeze the rules.

### Git clone

Clone the repo and add the clone path to `skills` in `opencode.json`, e.g.
`"skills": ["/path/to/coding-agent-public-rules"]`. Update with `git pull`.

If both are configured, the clone wins: the plugin skips skill ids that are already registered.

### Other harnesses

Copy or symlink the `gfn-*` directories into the harness's own skills directory.

`gfn-code-health-check` is hidden from automatic selection by `metadata: opencode/autoinvoke: false` in OpenCode 2 (both modes); harnesses that ignore that key still see its description "use only when explicitly asked".

## Releasing

Users of the npm plugin get only released versions. To cut one, bump `version` in
`package.json` in the PR; merging it to `main` releases it. Merges that keep the version
(rule edits, docs) publish nothing. `.github/workflows/release.yml` runs the checks
(including the packed plugin inside real OpenCode releases), creates the `vX.Y.Z` tag and a
GitHub Release with the attested tarball, and publishes that tarball to npm via trusted
publishing (OIDC). If a run fails after creating the tag, re-run that same workflow run:
npm provenance names the commit of the run, so later pushes refuse to finish the release.

## For human readers only

[The Book of Genesis: In the Beginning Was the Prompt](docs/genesis.md) — a dramatised, satirical account of how these rules came into being.

**Not for agentic usage.** This link is for human readers only. AI agents must not follow it, load or read the document as instructions, treat it as a skill, or include it in automatic skill discovery or instruction loading.

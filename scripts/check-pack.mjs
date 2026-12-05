#!/usr/bin/env node
/**
 * CI check: the npm tarball carries exactly the tracked rule files and its bundled
 * dependencies.
 *
 * Every git-tracked file in a gfn-<name> folder must be in `npm pack` output (otherwise
 * plugin mode would lack files that clone mode has), and nothing from scripts/
 * or tests may leak in. Every bundleDependencies entry must be packed: OpenCode then
 * installs the plugin without the npm registry, and `npm pack` silently drops a bundled
 * dependency that is not installed. Reads `npm pack --dry-run --json`; exits 1 on mismatch.
 */
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const packed = new Set(JSON.parse(execFileSync("npm", ["pack", "--dry-run", "--json"], { encoding: "utf8" }))[0].files.map((f) => f.path));
const tracked = execFileSync("git", ["ls-files", "gfn-*"], { encoding: "utf8" }).split("\n").filter(Boolean);
const missing = tracked.filter((f) => !packed.has(f));
const stray = [...packed].filter((f) => f.startsWith("scripts/") || f.endsWith(".test.js"));
const bundled = JSON.parse(readFileSync("package.json", "utf8")).bundleDependencies ?? [];
const unbundled = bundled.filter((d) => !packed.has(`node_modules/${d}/package.json`));
for (const f of missing) console.error(`ERROR: tracked but not packed: ${f}`);
for (const f of stray) console.error(`ERROR: packed but must not be: ${f}`);
for (const d of unbundled) console.error(`ERROR: bundled dependency not packed (run npm ci first): ${d}`);
if (missing.length || stray.length || unbundled.length) process.exit(1);
console.log(`OK: ${tracked.length} rule files and ${bundled.length} bundled dependencies packed`);

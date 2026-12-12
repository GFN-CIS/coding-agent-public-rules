#!/usr/bin/env bash
# Decide what a release run must do for the version in package.json, and on
# which source revision. Called by .github/workflows/release.yml; writes
# tag, sha, gh_release, on_npm, recover_assets and skip to $GITHUB_OUTPUT.
#
# One version is one revision: the commit the vX.Y.Z tag points at when the
# tag exists, else the pushed commit ($GITHUB_SHA). A run may only publish its
# own commit: npm provenance and the GitHub build attestation take the source
# revision from $GITHUB_SHA, so finishing a release tagged on another commit
# stops and names the workflow run to re-run instead. v0.1.2 has an explicit
# recovery path because its tag was created before the package version bump.
# Remote state is read three
# ways, and "absent" (HTTP 404, npm E404) is kept apart from "unknown" (a
# timeout, an auth or registry error): anything this run would publish or
# create depends on that state, so unknown stops the run instead of being
# read as "not published yet".
set -euo pipefail

fail() {
  echo "::error::$*"
  exit 1
}

name=$(node -p 'require("./package.json").name')
version=$(node -p 'require("./package.json").version')
tag="v${version}"

# --- GitHub release: present, absent (404) or unknown ---
if gh_out=$(gh api "repos/${GITHUB_REPOSITORY}/releases/tags/${tag}" --jq .tag_name 2>&1); then
  gh_release=true
elif grep -q "HTTP 404" <<<"$gh_out"; then
  gh_release=false
else
  fail "Cannot tell whether release $tag exists: $gh_out"
fi

# --- the revision ---
if git rev-parse -q --verify "refs/tags/${tag}" >/dev/null; then
  sha=$(git rev-list -n 1 "$tag")
elif [ "$gh_release" = true ]; then
  fail "Release $tag exists but its tag does not; cannot tell which revision it is."
else
  sha="$GITHUB_SHA"
fi
tagged=$(git show "${sha}:package.json" | node -p 'JSON.parse(require("fs").readFileSync(0, "utf8")).version')
recover=false
if [ "$tag" = v0.1.2 ] && [ "$tagged" = 0.1.0 ] && [ "$gh_release" = true ]; then
  recover=true
else
  [ "$tagged" = "$version" ] || fail "$tag points at $sha, whose package.json says $tagged."
fi

# --- npm: published (with the commit it was packed from), absent (E404) or unknown ---
npm_json=$(npm view "${name}@${version}" version gitHead --json 2>/dev/null) || true
npm_state=$(node -e '
  let v;
  try { v = JSON.parse(process.argv[1] || "null"); } catch { v = null; }
  const want = process.argv[2];
  if (v && typeof v === "object" && v.error) {
    console.log(v.error.code === "E404" ? "absent" : "unknown " + (v.error.code ?? "error"));
  } else if (v === want) console.log("present -");
  else if (v && v.version === want) console.log("present " + (v.gitHead || "-"));
  else console.log("unknown no-usable-reply"); // empty or garbled: not proof of absence
' "$npm_json" "$version")
case "$npm_state" in
  absent) on_npm=false ;;
  present*)
    on_npm=true
    npm_head=${npm_state#present }
    if [ "$npm_head" != "$sha" ]; then
      why="npm ${name}@${version} records gitHead '${npm_head}', $tag is $sha"
      [ "$npm_head" = "-" ] && why="npm ${name}@${version} records no gitHead; cannot tell it was packed from $sha"
      if [ "$gh_release" = true ]; then
        # Complete already: nothing is published or created. Rewritten history
        # (re-pointed tags) leaves this on releases made before it. No gitHead
        # is the normal case here: release.yml publishes the attested tarball,
        # which carries none.
        [ "$npm_head" = "-" ] || echo "::warning::$why."
      else
        fail "$why; refusing to create release $tag."
      fi
    fi
    ;;
  *) fail "Cannot tell whether npm has ${name}@${version} (${npm_state#unknown })." ;;
esac

skip=false
recover_assets=false
echo "$tag -> $sha; GitHub release: $gh_release, npm: $on_npm"
if [ "$gh_release" = true ] && [ "$on_npm" = true ]; then
  echo "Release $tag exists on GitHub and npm; nothing to do."
  skip=true
elif [ "$recover" = true ]; then
  # Build from the version-bump commit in this run so its provenance is accurate.
  # Keep the original release contents pinned to the existing tag.
  git merge-base --is-ancestor "$sha" "$GITHUB_SHA" \
    || fail "$GITHUB_SHA does not descend from $tag ($sha)."
  git diff --quiet "$sha" "$GITHUB_SHA" -- . \
    ':(exclude).github/workflows/release.yml' \
    ':(exclude)scripts/release-resolve.sh' ':(exclude)scripts/release-resolve.test.js' \
    ':(exclude)package.json' ':(exclude)package-lock.json' \
    || fail "$tag recovery has changes outside the release fix."
  node - "$sha" "$GITHUB_SHA" "$version" <<'NODE'
const assert = require("node:assert/strict");
const { execFileSync } = require("node:child_process");
const [taggedSha, buildSha, version] = process.argv.slice(2);
const read = (sha, path) => JSON.parse(execFileSync("git", ["show", `${sha}:${path}`], { encoding: "utf8" }));
for (const path of ["package.json", "package-lock.json"]) {
  const expected = read(taggedSha, path);
  expected.version = version;
  if (path === "package-lock.json") expected.packages[""].version = version;
  assert.deepStrictEqual(read(buildSha, path), expected, `Only version fields may change in ${path}`);
}
NODE
  recover_assets=true
  echo "Recovering $tag: building $GITHUB_SHA and attaching its assets to the existing release."
elif [ "$sha" != "$GITHUB_SHA" ]; then
  fail "$tag is $sha but this run is $GITHUB_SHA; its provenance would name the wrong commit. Re-run the release workflow run of $sha to finish $tag."
fi

{
  echo "tag=${tag}"
  echo "sha=${sha}"
  echo "gh_release=${gh_release}"
  echo "on_npm=${on_npm}"
  echo "recover_assets=${recover_assets}"
  echo "skip=${skip}"
} >>"$GITHUB_OUTPUT"

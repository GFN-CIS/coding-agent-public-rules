#!/usr/bin/env bash
# End-to-end check of the npm plugin inside a real OpenCode.
#
# Packs this repo, installs OpenCode <version> from npm (@opencode/cli), starts
# it with nothing but the packed tarball in "plugins", and hands its skill.list
# to scripts/check-skills.py --opencode: the same validator as for the files,
# so there is one place that defines what a correct skill is.
#
# OpenCode runs with its own HOME and XDG dirs: it also reads ~/.agents/skills,
# and a clone found there would register the skills first (the plugin then
# skips them) and make this check pass without the plugin.
#
# OpenCode also runs without the npm registry. Installing a plugin fetches its
# dependencies with no timeout, and a stalled fetch left the plugin unlisted
# and the check failing at random; the tarball bundles them (bundleDependencies),
# so a dependency that is not bundled now fails here every time.
#
# Usage: scripts/e2e-opencode.sh <opencode version>
set -euo pipefail

version=${1:?usage: e2e-opencode.sh <opencode version>}
repo=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
server_pid=
cleanup() {
  if [ -n "$server_pid" ]; then kill "$server_pid" 2>/dev/null || true; wait "$server_pid" 2>/dev/null || true; fi
  rm -rf "$work"
}
trap cleanup EXIT

(cd "$repo" && node scripts/check-pack.mjs)
tgz="$work/$(npm pack --silent --pack-destination "$work" "$repo")"
npm install --silent --no-save --prefix "$work/oc" "@opencode/cli@${version}"
ocbin="$work/oc/node_modules/.bin/opencode"

mkdir -p "$work/home" "$work/config/opencode" "$work/project"
printf '{"plugins":["file:%s"]}\n' "$tgz" >"$work/config/opencode/opencode.json"
ocenv=(env HOME="$work/home" XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/data"
  XDG_CACHE_HOME="$work/cache" XDG_STATE_HOME="$work/state" OPENCODE_PASSWORD="e2e-$RANDOM$RANDOM"
  npm_config_registry=http://127.0.0.1:9/)
port=$(node -e 'const s=require("net").createServer().listen(0,"127.0.0.1",()=>{console.log(s.address().port);s.close()})')
api() { "${ocenv[@]}" "$ocbin" api --server "http://127.0.0.1:${port}" "$@"; }

cd "$work/project"
echo "OpenCode $("$ocbin" --version), plugin $(basename "$tgz")"
"${ocenv[@]}" "$ocbin" serve --port "$port" >"$work/serve.log" 2>&1 &
server_pid=$!

# Plugins load on the first request for a location, after the server is up;
# the plugin registers all its skills in one transform. Each call keeps its
# last response and stderr for the failure report below.
for _ in $(seq 60); do
  api skill.list >"$work/skills.json" 2>"$work/skills.err" && grep -q '"id":"gfn-' "$work/skills.json" && break
  api plugin.list >"$work/plugins.json" 2>"$work/plugins.err" || true
  grep -q '"status":"failed"' "$work/plugins.json" && break
  sleep 2
done
if ! grep -q '"id":"gfn-' "$work/skills.json"; then
  echo "::error::OpenCode ${version} registered no gfn-* skill; last API replies and logs follow"
  grep -q "file:${tgz}" "$work/plugins.json" ||
    echo "The plugin is not in plugin.list: its install never finished. With the registry cut off, that is a dependency missing from bundleDependencies."
  echo "--- skill.list ids (or raw reply) / stderr"
  node -e 'const s = require("fs").readFileSync(process.argv[1], "utf8");
    try { console.log(JSON.parse(s).data.map((x) => x.id).join(" ")) } catch { console.log(s.slice(0, 2000)) }' "$work/skills.json"
  cat "$work/skills.err"
  echo "--- plugin.list, non-builtin entries / stderr"
  node -e 'try { for (const p of JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).data)
    if (p.source.type !== "builtin") console.log(JSON.stringify(p)) } catch (e) { console.log(String(e)) }' "$work/plugins.json"
  cat "$work/plugins.err"
  echo "--- server output"
  tail -n 50 "$work/serve.log"
  echo "--- OpenCode log"
  cat "$work"/data/opencode/log/*.log 2>/dev/null | grep -vE 'watcher|message="cli starting"' | tail -n 100
fi

node -e 'const fs=require("fs");fs.writeFileSync(process.argv[2],JSON.stringify(JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data))' \
  "$work/skills.json" "$work/skill-list.json" 2>/dev/null || echo "[]" >"$work/skill-list.json"
python3 "$repo/scripts/check-skills.py" --opencode "$work/skill-list.json"

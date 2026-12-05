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

tgz="$work/$(npm pack --silent --pack-destination "$work" "$repo")"
npm install --silent --no-save --prefix "$work/oc" "@opencode/cli@${version}"
ocbin="$work/oc/node_modules/.bin/opencode"

mkdir -p "$work/home" "$work/config/opencode" "$work/project"
printf '{"plugins":["file:%s"]}\n' "$tgz" >"$work/config/opencode/opencode.json"
ocenv=(env HOME="$work/home" XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/data"
  XDG_CACHE_HOME="$work/cache" XDG_STATE_HOME="$work/state" OPENCODE_PASSWORD="e2e-$RANDOM$RANDOM")
port=$(node -e 'const s=require("net").createServer().listen(0,"127.0.0.1",()=>{console.log(s.address().port);s.close()})')
api() { "${ocenv[@]}" "$ocbin" api --server "http://127.0.0.1:${port}" "$@"; }

cd "$work/project"
echo "OpenCode $("$ocbin" --version), plugin $(basename "$tgz")"
"${ocenv[@]}" "$ocbin" serve --port "$port" >"$work/serve.log" 2>&1 &
server_pid=$!

# Non-builtin plugins as one JSON line each: their load state and error.
plugins() {
  api plugin.list 2>/dev/null | node -e 'let s="";process.stdin.on("data",(d)=>(s+=d)).on("end",()=>{
    let list = []; try { list = JSON.parse(s).data; } catch {} // server not up yet
    for (const p of list) if (p.source.type !== "builtin") console.log(JSON.stringify(p))})'
}

# Plugins load on the first request for a location, after the server is up;
# the plugin registers all its skills in one transform.
for _ in $(seq 60); do
  if api skill.list >"$work/skills.json" 2>/dev/null && grep -q '"id":"gfn-' "$work/skills.json"; then break; fi
  if plugins | grep -q '"status":"failed"'; then break; fi
  sleep 2
done
if ! grep -q '"id":"gfn-' "$work/skills.json" 2>/dev/null; then
  echo "::error::OpenCode ${version} registered no gfn-* skill; plugin state and server log follow"
  plugins || true
  tail -n 50 "$work/serve.log"
fi

node -e 'const fs=require("fs");fs.writeFileSync(process.argv[2],JSON.stringify(JSON.parse(fs.readFileSync(process.argv[1],"utf8")).data))' \
  "$work/skills.json" "$work/skill-list.json" 2>/dev/null || echo "[]" >"$work/skill-list.json"
python3 "$repo/scripts/check-skills.py" --opencode "$work/skill-list.json"

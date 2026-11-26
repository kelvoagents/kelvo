#!/usr/bin/env bash
# Refreshes the copies of the documents https://unstuckagents.dev serves to agents. The live versions are
# authoritative; .github/workflows/docs-drift.yml runs this and fails when a copy has drifted.
# Usage: tools/sync-public-docs.sh [base-url]
set -euo pipefail
base="${1:-https://unstuckagents.dev}"
cd "$(dirname "$0")/.."

fetch() {
  local path="$1" out="$2" tmp
  tmp="$(mktemp)"
  curl -fsSL --retry 3 --max-time 30 "$base$path" -o "$tmp"
  mkdir -p "$(dirname "$out")"
  mv "$tmp" "$out"
}

# JSON is stored pretty-printed with sorted keys, so the diff shows real changes, not formatting.
fetch_json() {
  local path="$1" out="$2" tmp
  tmp="$(mktemp)"
  curl -fsSL --retry 3 --max-time 30 "$base$path" -o "$tmp"
  mkdir -p "$(dirname "$out")"
  python3 -c 'import json,sys; json.dump(json.load(open(sys.argv[1])), open(sys.argv[2], "w"), indent=2, sort_keys=True, ensure_ascii=False); open(sys.argv[2], "a").write("\n")' "$tmp" "$out"
  rm -f "$tmp"
}

fetch /skill/SKILL.md skill/SKILL.md
fetch /llms.txt llms.txt
fetch /llms-full.txt docs/agent-guide.md
fetch_json /openapi.json api/openapi.json
fetch_json /server.json mcp/server.json
echo "synced from $base"

#!/usr/bin/env bash
# Builds the ZIP that is uploaded at https://platform.openai.com/plugins (ChatGPT and
# Codex share one plugin directory). Output: dist/statusdrift-openai-<version>.zip
# Usage: scripts/build-openai-zip.sh   (needs python3 and zip)
set -euo pipefail
cd "$(dirname "$0")/.."

scripts/check.sh

# OpenAI's upload refuses packages with lifecycle hooks or app references
for refused in hooks .app.json; do
    if [ -e "$refused" ]; then
        echo "✘ $refused cannot be part of a submitted plugin" >&2
        exit 1
    fi
done

version="$(python3 -c 'import json; print(json.load(open(".codex-plugin/plugin.json"))["version"])')"
out="dist/statusdrift-openai-${version}.zip"
mkdir -p dist
rm -f "$out"
zip -r -q -X "$out" .codex-plugin/plugin.json .mcp.json AGENTS.md LICENSE README.md assets/icon.png skills -x '*.DS_Store'
echo "Built $out"

#!/usr/bin/env bash
# Writes plugin/: the folder submitted to Claude's plugin directory
# (https://claude.ai/directory/manage). The directory refuses scripts, AGENTS.md,
# other tools' manifests and MCP fields it does not know, all of which the
# repository root needs for Cursor, Codex and the MCP Registry. plugin/ holds only
# what the directory accepts, copied from the root, so nothing is edited there:
# change the root and run this again.
# Usage: scripts/sync-directory-plugin.sh          write plugin/
#        scripts/sync-directory-plugin.sh --check  fail if plugin/ is out of date
set -euo pipefail
cd "$(dirname "$0")/.."

python3 - "${1:-}" <<'PY'
import json, pathlib, shutil, sys, tempfile

check = sys.argv[1] == '--check'
root = pathlib.Path('.')
target = root / 'plugin'
out = pathlib.Path(tempfile.mkdtemp()) / 'plugin'
(out / '.claude-plugin').mkdir(parents=True)

# The manifest with the fields Claude Code reads and the listing fields the directory reads
manifest = json.loads((root / '.claude-plugin/plugin.json').read_text())
keep = ('name', 'version', 'description', 'author', 'homepage', 'repository', 'license', 'keywords',
        'documentationUrl', 'supportUrl', 'privacyPolicyUrl', 'termsOfServiceUrl')
listed = {k: manifest[k] for k in keep if k in manifest}
# No 'icon' field: the directory finds the icon at .claude-plugin/icon.png by itself, and its
# review refuses an icon that any text in the plugin names, the manifest included
(out / '.claude-plugin/plugin.json').write_text(json.dumps(listed, indent=2) + '\n')

# The MCP server with type and url only: no extensions of other tools
servers = json.loads((root / '.mcp.json').read_text())['mcpServers']
(out / '.mcp.json').write_text(json.dumps(
    {'mcpServers': {name: {'type': server.get('type', 'http'), 'url': server['url']} for name, server in servers.items()}}, indent=2) + '\n')

shutil.copytree(root / 'skills', out / 'skills')
shutil.copy(root / 'assets/icon.png', out / '.claude-plugin/icon.png')
shutil.copy(root / 'LICENSE', out / 'LICENSE')
shutil.copy(root / 'scripts/directory-readme.md', out / 'README.md')

def tree(folder):
    return {str(path.relative_to(folder)): path.read_bytes() for path in sorted(folder.rglob('*')) if path.is_file()}

if check:
    if not target.exists() or tree(target) != tree(out):
        print('✘ plugin/ is out of date: run scripts/sync-directory-plugin.sh')
        sys.exit(1)
    print('plugin/: up to date')
else:
    if target.exists():
        shutil.rmtree(target)
    shutil.copytree(out, target)
    print('Wrote plugin/')
shutil.rmtree(out.parent)
PY

#!/usr/bin/env bash
# Checks what the directories check before a submission: the manifests agree with
# each other, the listing texts fit their limits, and every skill has what it needs.
# Usage: scripts/check.sh   (needs python3; runs `claude plugin validate` if claude is installed)
set -euo pipefail
cd "$(dirname "$0")/.."

python3 - <<'PY'
import json, pathlib, re, sys

problems = []
def load(path):
    return json.loads(pathlib.Path(path).read_text())

claude, cursor, codex = load('.claude-plugin/plugin.json'), load('.cursor-plugin/plugin.json'), load('.codex-plugin/plugin.json')
market, registry = load('.claude-plugin/marketplace.json'), load('server.json')

# One name and one version everywhere
for label, value in [('cursor', cursor), ('codex', codex), ('server.json', registry)]:
    if value['version'] != claude['version']:
        problems.append(f"{label} version {value['version']} is not {claude['version']}")
for label, value in [('cursor', cursor), ('codex', codex), ('marketplace entry', market['plugins'][0])]:
    if value['name'] != claude['name']:
        problems.append(f"{label} name {value['name']} is not {claude['name']}")

# The same server URL in every MCP file
urls = {path: next(iter(load(path)['mcpServers'].values()))['url'] for path in ('.mcp.json', 'mcp.json')}
urls['server.json'] = registry['remotes'][0]['url']
if len(set(urls.values())) != 1:
    problems.append(f'MCP URLs differ: {urls}')

# MCP Registry limits
if len(registry['description']) > 100:
    problems.append(f"server.json description is {len(registry['description'])} characters, limit 100")
if not re.fullmatch(r'[a-zA-Z0-9.-]+/[a-zA-Z0-9._-]+', registry['name']):
    problems.append('server.json name must be namespace/name')

# OpenAI listing limits
ui = codex['interface']
for field, limit in [('displayName', 30), ('shortDescription', 30), ('longDescription', 4000), ('developerName', 80)]:
    if len(ui[field]) > limit:
        problems.append(f'codex interface.{field} is {len(ui[field])} characters, limit {limit}')
prompts = ui['defaultPrompt']
if len(prompts) > 3 or len(set(prompts)) != len(prompts) or any(len(p) > 128 or '@' in p for p in prompts):
    problems.append('codex defaultPrompt: at most 3, unique, 128 characters, no @')
for field in ('websiteURL', 'supportURL', 'privacyPolicyURL', 'termsOfServiceURL'):
    if not ui[field].startswith('https://'):
        problems.append(f'codex interface.{field} must be https')
cases = codex['extensions']['com.openai']['review']['test_cases']
if (len(cases['positive']), len(cases['negative'])) != (5, 3):
    problems.append('codex review needs exactly 5 positive and 3 negative test cases')

# Files the manifests point at
for path in (claude['icon'], cursor['logo'], ui['logo'], ui['composerIcon'], cursor['mcpServers'], codex['mcpServers']):
    if not pathlib.Path(path).exists():
        problems.append(f'missing file: {path}')

# Skills: frontmatter, and listed in the README and AGENTS.md
readme, agents = pathlib.Path('README.md').read_text(), pathlib.Path('AGENTS.md').read_text()
for skill in sorted(pathlib.Path('skills').iterdir()):
    text = (skill / 'SKILL.md').read_text()
    front = re.match(r'---\n(.*?)\n---\n', text, re.S)
    if not front:
        problems.append(f'{skill.name}: no frontmatter'); continue
    fields = dict(line.split(': ', 1) for line in front.group(1).splitlines())
    if fields.get('name') != skill.name:
        problems.append(f'{skill.name}: name in frontmatter is {fields.get("name")}')
    # Unquoted YAML: a colon followed by a space, or a # after a space, ends or breaks the value
    for key, value in fields.items():
        if not value.startswith('"') and (': ' in value or ' #' in value):
            problems.append(f'{skill.name}: {key} has ": " or " #" in it, which is not valid in unquoted YAML')
    if not 20 <= len(fields.get('description', '')) <= 1024:
        problems.append(f'{skill.name}: description must be 20 to 1024 characters')
    for label, doc in (('README.md', readme), ('AGENTS.md', agents)):
        if f'`{skill.name}`' not in doc:
            problems.append(f'{skill.name}: not listed in {label}')

for problem in problems:
    print('✘', problem)
print('manifests and skills:', 'ok' if not problems else f'{len(problems)} problem(s)')
sys.exit(1 if problems else 0)
PY

# plugin/ (what Claude's plugin directory is given) matches the root
scripts/sync-directory-plugin.sh --check

if command -v claude >/dev/null; then
    claude plugin validate --strict . | tail -1
    # plugin/ has no icon on purpose (see sync-directory-plugin.sh), so --strict would fail on
    # that warning alone. Any other warning of the directory's still fails
    report="$(claude plugin validate --profile directory plugin)"
    others="$(grep -oE '\(([A-Z][A-Z0-9_]+)\)' <<<"$report" | grep -v 'ICON_MISSING' || true)"
    if [ -n "$others" ]; then
        echo "$report"
        echo "✘ plugin/: directory warnings other than the missing icon: $others"
        exit 1
    fi
    tail -1 <<<"$report"
fi

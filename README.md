# StatusDrift for AI agents

[StatusDrift](https://statusdrift.com) monitors websites and services, runs status pages and manages incidents. This repository connects AI coding agents to it: the configuration for the StatusDrift MCP server, and skills that teach an agent the common workflows.

With it you can ask your agent things like:

- "Why is the checkout API down?"
- "Acknowledge the open incident and draft a status page update."
- "Silence alerts for the payments group during tonight's deploy, 22:00 to 23:00."
- "Give me last month's uptime report for the production monitors."
- "Set up monitoring for api.example.com and alert the on-call channel."

## What is in here

| Path | What it is |
|---|---|
| `skills/` | Seven workflow skills (below) |
| `rules/` | The same ground rules as a Cursor rule |
| `.claude-plugin/` | Claude Code plugin manifest and marketplace |
| `.cursor-plugin/` | Cursor plugin manifest |
| `.codex-plugin/`, `.agents/plugins/` | Codex and ChatGPT plugin manifest, and a marketplace for local installs |
| `.mcp.json`, `mcp.json` | The StatusDrift MCP server. Claude Code and Codex read the first, Cursor the second |
| `server.json` | The server's entry in the MCP Registry |
| `AGENTS.md` | A short brief for any agent, to read or to paste into your own `AGENTS.md` |
| `scripts/check.sh` | Checks the manifests against each other and against the directories' limits |
| `plugin/` | The same plugin with only the files Claude's plugin directory accepts; written by `scripts/sync-directory-plugin.sh`, not edited by hand |
| `scripts/build-openai-zip.sh` | Builds the ZIP for OpenAI's plugin directory into `dist/` |
| `.github/workflows/` | Runs the checks on every push, and publishes `server.json` to the MCP Registry on request |

## Skills

| Skill | Use it for |
|---|---|
| `investigate-downtime` | Why a monitor is down, slow or flapping |
| `incident-response` | An incident from acknowledgement to postmortem |
| `deploy-maintenance` | Silencing alerts around a deploy or planned work |
| `uptime-report` | Uptime and SLA reports for a period |
| `monitor-setup` | StatusDrift monitors for a new website, API, server, job or domain |
| `status-page-update` | Announcements, component status and public updates |
| `alert-delivery-check` | Why a StatusDrift alert did not arrive, and reviewing alert routing and on-call |

The skills describe procedures; the MCP server's own tool descriptions say what each tool takes. Skills ask for your confirmation before anything customers can see (status pages, public incident updates), anything that reaches people (test notifications, on-call changes) and anything that deletes.

## Install

You need a StatusDrift account. Sign-in is OAuth in the browser: you pick the organization and approve the permissions, and can revoke the connection in StatusDrift at any time.

### Claude Code

```bash
claude plugin marketplace add apptlysoft/statusdrift-ai
claude plugin install statusdrift@statusdrift
```

Then run `/mcp` in Claude Code, pick `statusdrift` and choose Authenticate.

To try it from a clone without installing: `claude --plugin-dir ./statusdrift-ai`.

### Cursor

```bash
git clone https://github.com/apptlysoft/statusdrift-ai.git ~/.cursor/plugins/local/statusdrift
```

Run "Developer: Reload Window", then sign in to the `statusdrift` server under Settings, MCP.

### Codex

Open a clone of this repository in Codex: its marketplace in `.agents/plugins/` is found by itself. To add it from anywhere:

```bash
codex plugin marketplace add apptlysoft/statusdrift-ai
```

Install `statusdrift` from the plugin list, then sign in once (Codex does not
open the sign-in page by itself):

```bash
codex mcp login statusdrift    # or /mcp login statusdrift inside Codex
```

### MCP server only

Any client that speaks remote MCP can connect to the server without the skills:

```
https://mcp.statusdrift.com/mcp
```

```bash
# Claude Code
claude mcp add --transport http statusdrift https://mcp.statusdrift.com/mcp
```

```json
{
  "mcpServers": {
    "statusdrift": { "url": "https://mcp.statusdrift.com/mcp" }
  }
}
```

That JSON goes in `.cursor/mcp.json` for Cursor. In Claude (web and desktop), open Settings, then Connectors, choose Browse connectors and connect StatusDrift from the directory. In ChatGPT, add a custom connector with the URL.

## The MCP server

- **Endpoint**: `https://mcp.statusdrift.com/mcp`, Streamable HTTP.
- **Sign-in**: OAuth, or an API key sent as `Authorization: Bearer sdk_...` for clients that cannot open a browser (create one in StatusDrift under Account settings, API keys).
- **Fewer tools**: add `?toolsets=monitors,incidents` to offer only those groups. The groups are `monitors`, `incidents`, `status-pages`, `maintenance`, `on-call`, `notifications`, `sla` and `audit`.
- **Read-only**: add `?readonly=true` to leave out every tool that changes something.
- **Permissions**: the agent acts as you, within the permissions you approved at sign-in and your role in the organization. Plan limits apply as they do in the app.

## Privacy

The plugin contains no code that runs on your machine: it is configuration and Markdown. The MCP server passes your requests to the StatusDrift API with your own token and stores none of the data. See the [privacy policy](https://statusdrift.com/privacy/) and [terms](https://statusdrift.com/terms/).

## Support

[statusdrift.com/contact](https://statusdrift.com/contact/), or open an issue in this repository.

## License

MIT

# agentic-hub

Personal marketplace of agent plugins, for Claude Code and GitHub Copilot.

## Plugins

| Plugin | Agent | What it does |
|---|---|---|
| `new-project` | Claude Code | Bootstraps a project: the setup checklist, a session roadmap for the first weeks, and the hooks every project shares (`make format-file` on each edited file, `make check` when a task ends; the project's `Makefile` defines what they run). |
| `essentials` | GitHub Copilot | `setup-devcontainer` skill. |

## Install in a project (Claude Code)

Plugins are enabled per project, since their hooks apply wherever they are on:

```bash
claude plugin marketplace add matheusg18/agentic-hub --scope project
claude plugin install new-project@agentic-hub --scope project
```

Commit the resulting `.claude/settings.json`. Each clone still runs the install command once.

Plugins carry no `version`, so every commit is a new version. Get it with `claude plugin update new-project@agentic-hub`.

## Layout

- `.claude-plugin/marketplace.json`: Claude Code manifest.
- `.github/plugin/marketplace.json`: GitHub Copilot manifest.
- `plugins/<name>/`: one folder per plugin.

## Changing a plugin

Validate before opening a PR:

```bash
claude plugin validate .
```

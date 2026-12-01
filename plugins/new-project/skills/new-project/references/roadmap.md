# Session roadmap template

The plan from step 3 of the workflow, written for the user in their language. It lives outside the repo (the user's notes tool): it only gives the order. Everything that must survive between sessions lives in the repo.

Fill the `<placeholders>`. Sessions 0 to 3 are the same for every project; sessions 4 onwards come from the spec.

## Principles

- One session per step, always with a clean context (`/clear` or a new session).
- Short sessions on purpose: each one touches one thing, so the review is easy.
- The backlog is GitHub Issues. An issue is the *what* and the *why*, short, written by the user. An OpenSpec change is the *how*, written by the agent when the issue starts.
- Labels: GitHub's defaults (`bug`, `enhancement`). Add custom ones only when filtering by them becomes a real need.
- Every change cites its issue (`/opsx:propose #N ...`) and the PR closes it (`Closes #N`).
- The notes-tool page is only an entry point: a TL;DR with links to the repo, the issues and the app.

## End-of-session ritual

1. Own branch and a PR to `main`, CI green (from session 2) and `Closes #N` when there is an issue.
2. From session 4, `/opsx:archive` before the merge, so the spec deltas land in the same PR.
3. Merge.
4. Ask: "anything for `docs/learning/`?". If yes, the agent writes it.
5. `/clear`.

## Session 0: preparation (manual)

- [ ] Create the repo `<owner>/<repo>` on GitHub with an empty README and clone it.
- [ ] Put the source document (`<brief or spec>`) in `docs/` and commit it on `main` (the only direct commit).
- [ ] Put visual references, if any, in `docs/design/` (paths without spaces).
- [ ] Create the first issues: one per session from 4 on, plus one per known roadmap item.
- [ ] Gather the external inputs the spec needs (content, accounts, API keys such as `CONTEXT7_API_KEY`).
- [ ] Notes tool: an entry page with the TL;DR and links.

**Output:** repo cloned with the source document on `main`.

## Session 1: scaffold and verification

Runs **on the host** (the dev container, if the project has one, does not exist yet).

**Prompt:**

> Let's start `<repo>`. Use the `new-project` skill as the checklist only: the plan is this roadmap, already approved, so don't redo the interview. The source of truth is `docs/<file>`, so only ask what it doesn't cover. Scope of this session: official scaffold for `<stack>`, pinned runtime and package manager, lint/format, import rules, tests, a `Makefile` with `dev`, `check-quick`, `check` and `format-file`, `.gitignore` with secrets, env `.example` files, dev container (unless skipped) and a short README. No features, no database yet. Show the plan and wait for my ok.

If a sibling project on the same stack exists, adapting its config files is fine. Hooks come from this plugin, never copied from a sibling.

**Review in the plan:** official scaffold, not hand-built; platform config from the spec is in; nothing carried over from the sibling that this project doesn't use; the dev container follows the isolation rules.

**Output:**

- [ ] `make check` green in a clean clone, without secret files.
- [ ] `make dev` serves the scaffold (the page, or the API docs and a health route).
- [ ] With a dev container: repo reopened in it, `make check` green there too.

## Session 2: GitHub, CI and agent harness

Runs **in the dev container**, when there is one.

**Prompt:**

> Session 2 of `<repo>`. Scope: CI on `pull_request` running `make check`, grouped weekly Dependabot, PR template with `Closes #`, issue templates for feature and bug, and the agent harness from the `new-project` skill: root and nested `AGENTS.md` with `CLAUDE.md`, `.claude/settings.json` with permissions and this plugin enabled, `.mcp.json` with pinned versions (only `<MCPs this project uses>`), OpenSpec (unless skipped), agents-lint and `docs/learning/`. Permissions: `gh issue list/view` in allow; `gh issue create/edit/close` and `gh label` in ask. Record "Guides followed" for sessions 1 and 2 in `AGENTS.md`. At the end, list what I must turn on by hand on GitHub. Show the plan and wait for my ok.

**User does after the merge:**

- [ ] GitHub settings, depending on the plan:
  - always: Dependabot alerts and security updates (free on any repo);
  - only on a public repo or a paid plan: secret scanning, push protection, a ruleset protecting `main` (PR only, CI required). On a private repo of a free personal account these don't exist: skip them and rely on `push` in `ask` plus CI.
- [ ] Install the plugins with the commands in `AGENTS.md`; if `settings.json` changes, `git checkout` it.
- [ ] Restart Claude Code and authenticate MCPs that need it in `/mcp`.

**Output:**

- [ ] `/mcp` lists every MCP connected.
- [ ] A test PR shows CI running.
- [ ] Editing a file runs `make format-file`; ending a task runs `make check`.

## Session 3: spec and ADRs (the most important review)

**Prompt:**

> Session 3 of `<repo>`. Turn `docs/<file>` into sources of truth in the repo: the spec in `docs/` (in the end user's language), one ADR per stack decision in `docs/adr/` with the discarded alternatives and why, gotchas and rules in `AGENTS.md`, and the project context in `openspec/config.yaml`. If the source was a brief, every item must land somewhere: add a "brief section → where it went" table to the PR description and delete the brief in the same PR. If you find contradictions or gaps, ask me everything at once before writing.

**Review carefully** (cheap product mistakes get caught here): the rules that are hard to change later, the data model and indexes, which personal data is stored and where it may appear.

**Output:** spec approved and ADRs in the repo. From here on, every change is an OpenSpec change.

## Sessions 4+: OpenSpec changes

One session per issue, in the order of the spec's roadmap. Without OpenSpec, steps 1 to 3 become: the agent plans from the issue, the user approves, the agent implements. Each one:

1. `/opsx:propose #N <description>`, ending with "Source: `docs/<spec>`, sections <...>".
2. The user reviews the proposal, design and tasks, and asks for changes before approving.
3. `/opsx:apply`.
4. The user validates with the session's criterion; the agent checked screens with Playwright when there was UI.
5. End-of-session ritual.

For each session, write: the prompt, what the user does before the merge (accounts, secrets, platform settings, in order) and the validation criterion, observable on a real device when it is UI.

Put the first deploy early (right after the app shell), so every later session is validated in production.

## After v1

- Let real users use it for a few weeks before changing more.
- One change at a time, from the roadmap issues.
- At the end of each phase, review `docs/learning/` and propose updates to the `new-project` skill for lessons that apply to any project.

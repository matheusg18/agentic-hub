---
name: new-project
description: "Use when starting a new software project or bootstrapping a repo: picks which setup items apply (repo, CI, agent harness, backend, frontend, DB, LLM, observability, privacy) and plans the first steps."
---

# New project

A checklist distilled from past projects. It is a menu, not a mandate: pick what the project needs, record what was left out and why, and keep it simple for small projects.

## Workflow

1. **Interview first, all questions at once.** Ask only what the request, the repo and the user's files don't already answer: what the app does and for whom, how many users, where it deploys, which data is personal or sensitive, whether it calls an LLM, and the first screen or endpoint that matters.
2. **Pick the items.** Go through the checklist below and propose which items apply, grouped by level, with one line for each section you skip. Defaults: a single repo; the smallest stack that serves the deploy target.
3. **Write the plan** as a session roadmap from [references/roadmap.md](references/roadmap.md), in the user's language: sessions 0 to 3 (preparation, scaffold and verification, GitHub and CI plus agent harness, spec plus ADRs), then one OpenSpec change per issue. It lives outside the repo. Wait for the user's approval before session 1.
4. **Record the decisions in the repo:** chosen items in `AGENTS.md` (roadmap session 2), skipped items and stack choices as ADRs in `docs/adr/` (session 3). Until then they live in the roadmap.
5. **When the project teaches something reusable**, propose an update to this skill as a PR to the marketplace repo that ships it (`matheusg18/agentic-hub`), never as a fix in one project only.

**Levels**

- **Essential**: day 1, before the first feature. Expensive to add later.
- **Recommended**: before production.
- **Opportunistic**: only when the stated trigger shows up.

## Working with the agent

Essential:
- Follow each tool's official getting started and CLIs (docs MCPs, Context7, web), not training memory. Never hand-write config an official generator produces. List each guide followed under "Guides followed" in `AGENTS.md`.
- Install dependencies through the package manager (`pnpm add`, `uv add`) so it resolves the current version. Never type versions. Exceptions, pinned exactly and bumped by Dependabot: container images and GitHub Actions (by commit SHA).
- Small steps with approval: one commit per step, Conventional Commits, never rewrite history, never push without asking.
- Talk to the user in their language; keep code, commits and `AGENTS.md` in English; UI and product docs in the end user's language.
- Test risky choices (new runtime version, major dependency bump) in an isolated worktree first.
- Close product and architecture decisions in a spec before the first feature. The spec is the source of truth.

## Base (every repo)

Essential:
- Dependabot grouped by ecosystem, weekly (include GitHub Actions and container images).
- GitHub security: Dependabot alerts and security updates (free on any repo). Secret scanning and push protection only where the plan offers them (public repo or paid plan); otherwise record them as skipped in `AGENTS.md`.
- `main` protected with a ruleset: PR only, CI as required status check. **Not essential on a personal account or GitHub Free**: rulesets and branch protection are not available there for private repos, so skip this item, record it as skipped in `AGENTS.md`, and rely on agent permissions (`push` is `ask`) plus CI on `pull_request`.
- CI on `pull_request` running exactly `make check`.
- A root `Makefile` as the entry point for people, agents, hooks and CI, whatever the stack. The plugin only calls its targets; the project decides what each one runs: `dev`, `check-quick` (< 30 s: lint, format, types, tests for what changed), `check` (same as CI, with build) and `format-file FILE=<path>` (lint with autofix first, then format, so a fix that removes code still leaves the file formatted).
- Dev container that brings up runtime, local database and agent tooling (see Agent isolation). Skip it when the agent keeps default permissions and there is no server database (e.g. a small local project on SQLite); record the skip in an ADR.
- Pinned runtime and committed lockfile: `.node-version` plus `packageManager` in Node, `.python-version` plus `uv.lock` in Python.
- Two env files with different consumers: dev-environment and agent secrets (e.g. `CONTEXT7_API_KEY`) and app settings (`.env`, `.dev.vars`). Each with a commented `.example` listing every variable.
- No secrets committed; secret files in `.gitignore` and in the agent's read `deny` list.
- No Git hooks (no husky, lint-staged, pre-commit, lefthook). Local checks run through `make check-quick` and the Claude Code hooks of this plugin (see Agent harness).
- Short README: how to run, how to verify, where things live.

Recommended:
- Automatic deploy from `main`, no manual step.
- PR template: what changes, how it was tested (screenshot for UI), which docs changed.
- `docs/` in Diátaxis; end-to-end flows in Mermaid (`docs/flows/`).
- ADRs (`docs/adr/`) for decisions someone will question. Rule of thumb: if the user asked "why X and not Y?", it becomes an ADR.
- CODEOWNERS when there is a team.

## Agent isolation

Essential:
- The dev container is the agent's jail: broad permissions only inside it. Without one, the agent keeps default permissions.
- No Docker socket mounted; no `~/.ssh` mount, only SSH agent forwarding.
- Anything that touches production (deploy, secrets, remote migrations) is `ask`, or runs from the host.

## Agent harness

Essential:
- `AGENTS.md` at the root, short: repo map, run and verify commands, rules not visible in code (personal data, git, operational safety), engineering practices. Every folder with an `AGENTS.md` also gets a `CLAUDE.md` containing only `@AGENTS.md`: Claude Code stops loading nested `AGENTS.md` files once any `CLAUDE.md` exists, while a folder `CLAUDE.md` loads when Claude reads, writes or edits a file there.
- Skills in one place, `.claude/skills/`. No copies in other agent folders.
- This plugin enabled at project scope. Its hooks run `make format-file FILE=<path>` after each edit and `make check` when a task ends with uncommitted changes, in the session's checkout, worktrees included; a missing target makes the hook do nothing. Never copy them into the repo; a project-specific hook goes in `.claude/settings.json` only for what the plugin does not cover.
- Plugins and marketplaces at project scope, versioned in `.claude/settings.json` (`extraKnownMarketplaces`, `enabledPlugins`), with the install commands documented in `AGENTS.md`, always with `--scope project` (`enabledPlugins` enables, it does not install). For this plugin: `claude plugin marketplace add matheusg18/agentic-hub --scope project` and `claude plugin install new-project@agentic-hub --scope project`.
- MCPs versioned in the repo with pinned versions (and identical across formats if more than one agent is used):
  - Context7 for library docs at the used version;
  - the platform's official docs MCP or plugin when one exists (Cloudflare, Google Maps Code Assist, LangChain, ...);
  - Playwright if there is a frontend: headless, restricted to local origins;
  - a DB MCP (e.g. DBHub) only for a server database, local only, with its own user;
  - component CLI MCP (e.g. shadcn) if used.
- Versioned agent permissions: `allow` to run, test and read; `ask` for deploy, secrets, push and anything remote; `deny` reading secrets.
- OpenSpec (`openspec/`) for non-trivial changes: propose, user reviews, apply, user validates, archive. Skip it when the roadmap has only a handful of small changes; each session then works from its issue. Record the skip in an ADR.
- An `agents-lint` check: paths cited in `AGENTS.md` and `docs/` exist, every `AGENTS.md` has a sibling `CLAUDE.md` with `@AGENTS.md`, no duplicated skills, MCP lists consistent.

Recommended:
- Nested `AGENTS.md` per module (≤ 40 lines: purpose, which tables and routes it owns, what it may import, invariants, how to verify), each with its `CLAUDE.md` importing it.
- `.claude/rules/*.md` with `paths` frontmatter for rules that cut across folders by file type (e.g. `**/*.py`); a rule without `paths` loads every session, like the root.
- Stack skills for repeated shapes of work (new endpoint, repository, integration, UI feature, API client, agent change that requires evals).

Opportunistic:
- A project process skill once the same task repeats three times.
- More Claude Code hooks (never Git hooks), only when a step keeps being forgotten. If it applies to any project, add it to this plugin instead.

## Backend / API

Essential:
- Pinned runtime; `dev`, `check-quick` and `check` through the `Makefile`.
- Lint, format, strict typing (TS `strict`; `mypy --strict` with no `Any` in public signatures).
- Structure by domain: one module per resource (routes, service, persistence, schemas); a `core/` for settings, errors, logging, personal-data policy and security that imports no domain; one package per external system.
- Import rules enforced by a tool from the first module (import-linter, dependency-cruiser), no exceptions.
- Domain rules shared by frontend and backend live in one module, never duplicated.
- Typed settings validated at startup; fail closed when critical config is missing, logging only the variable name.
- Errors: one domain error hierarchy, one error-to-HTTP mapping, a body with a stable `code` (Problem Details, RFC 9457, when there are external consumers). Never internal messages, stacks or SQL in the body.
- HTTP contract in camelCase from day 1.
- Dates in UTC with `Z`; date-only values as `YYYY-MM-DD`.
- `/health` with the deployed `version`; a probe if the platform uses one.
- CORS from config, or none when frontend and API share an origin.
- Tests:
  - unit tests of services with fakes;
  - HTTP tests calling the app in memory;
  - integration on the same database engine and version as production;
  - never read `.env`: explicit env per test, authentication by fixture, no real login;
  - unmocked network fails (msw, respx).

Recommended:
- Rate limiting using the real client IP behind the proxy.
- Secrets compared in constant time; webhook signatures verified.
- Public URL from config, never hardcoded.
- Idempotency: repeated webhook returns `204`; sends protected by a unique key.
- `409` on concurrent creation (unique key plus translated integrity error).
- Logs: one event per outcome (`x.completed` / `x.failed`), fields from an allowlist, strict mode in tests.
- Architecture tests for what the import tool can't express.
- Per-environment deploy config.

Opportunistic:
- A durable queue once there is async work that must not be lost (no in-memory debounce).
- OpenTelemetry once there is more than one process to correlate.

## Frontend

Essential:
- Official framework scaffold, TypeScript strict, pinned Node, pnpm.
- UI components generated by their CLI (shadcn, shadcn-vue), never hand-edited.
- Lint, format, typecheck and tests; `check-quick` in parallel, `check` with build.
- Typed API client with no hand-written data types: generated from the API spec (openapi-typescript + openapi-fetch) or inferred from the server (e.g. Hono RPC).
- Enforced dependency rule: views and components never call the API client directly, they go through composables/hooks.
- Expired session handled in one place (one toast, never stacked, no retry on 4xx).

Recommended:
- A single `lib/format.ts` for currency, dates, date-times and status labels.
- Views only compose (< 250 lines); pieces live in `components/<domain>/`.
- Secondary routes lazy-loaded; heavy libraries in their own chunk.
- The agent checks screens with Playwright MCP at mobile and desktop sizes before saying it is done.

## Database

Essential:
- Local database on the same engine and version as production.
- Versioned migrations generated by the tool; never hand DDL in shared environments.
- Date columns with a defined time zone (UTC).
- Unique keys wherever there is idempotency or business uniqueness.
- Indexes for hot queries; the query plan (`EXPLAIN` / `EXPLAIN QUERY PLAN`) in the migration's PR.

Recommended:
- Backup and restore documented and tested once, before the first real data lands in a deployed database.
- Personal data encrypted at rest: deterministic AES-SIV for searchable identifiers, AES-GCM for free text, a versioned keyring from the start.
- A configurable retention job.
- Derived data deleted with its owner (agent threads, files in object storage).

Opportunistic:
- Optimized batch import once volume reaches thousands of rows at a time.
- Split into separate repos only if two deploy units truly need it; then version the contract (committed OpenAPI spec, breaking-change check in CI, client generated from it with a drift check).

## LLM / agents

Essential:
- The agent isolated in its own module, following the framework's official layout (graph, state, nodes, tools, prompts).
- Business rules in deterministic services; each tool is a thin wrapper with typed input and output. Rules stay testable without an LLM.
- The agent reaches the domain through ports (interfaces).
- A deliberately naive v0, frozen as the baseline. Without it there is no before and after; resist "improving the prompt a little".
- Prompts versioned in files, with the version derived from content (a hash), so every trace names the exact prompt.
- Endpoint and UI wired end to end behind a seam with a fixed reply before adding the LLM, so plumbing bugs and agent bugs show up separately.
- LLM calls through one gateway; model fallback only on transport errors.
- Secrets (payment codes, tokens) never go through the model or into the transcript.
- Graph mechanics tested with a scripted model (no real LLM, runs in `check-quick`).
- Eval baseline in `evals/` (outside `tests/`): golden datasets, LLM-judge rubrics, its own command. Any change touching the agent runs the evals and attaches the report.

Recommended:
- A persona simulator (second LLM) to generate conversations at scale, remembering it grades a test written by the same author: distrust its numbers.
- LLM tracing with personal data masked before export; no content in production.
- Turn attributes on spans: prompt version, model, provider.
- Guardrails behind a flag, with a metric; a single content filter.
- A persistent, encrypted checkpointer.
- A nightly eval against the production model.
- When a documented setting has no effect, read the library's code: docs and implementation can disagree.

Opportunistic:
- An agent card (A2A) once another agent consumes yours.
- Mirror eval datasets into the tracing tool (the file stays the source of truth).

## Observability

Recommended (once tracing exists):
- Write GenAI spans by hand instead of auto-instrumentation: libraries trace framework internals, add vendor attributes and often capture prompts by default.
- Keep GenAI semconv attribute names in one constants module, noting the semconv version, so a bump is one diff.
- One trace per turn, the conversation as a session. A trace open for a whole conversation loses its root when the process dies.
- Instrument only the client or connection you care about; global instrumentors trace more than intended.
- Handle personal data in the Collector, not in every app: one receiver feeding a full-content pipeline for the LLM view and a redacted one for the general store.
- Redact before any processor that derives data, or content leaks into derived fields and metrics.
- Redaction fails closed: an error drops the data.
- Redaction covers span events too: exception messages and stack traces carry the same data.
- Database errors leak row values through the server's detail line, even with bound parameters hidden.
- Hash phone numbers with a salt; the number space is small enough to brute-force.
- Metric dimensions from an allowlist; never ids, phones or messages. Stripping an attribute merges series: check backend logs, not only exporter counters.
- Histogram sums are approximations: percentiles from histograms, totals (tokens, cost) from counters.
- "Cost per conversation" uses running sums: a conversation counts once but costs on every turn.
- Baggage crosses process boundaries and can reach third parties: read the entry, then clear it before the next outgoing call.
- Fault injection must be visible in the trace.
- Verify each signal end to end with a synthetic sender (`telemetrygen`) and the Collector's own counters before blaming the app.
- Dashboards as code: exported, committed, imported on start.

Opportunistic:
- JVM services with a hard memory limit, no swap and an explicit heap. Measure memory before choosing the limit; estimates are often off by half.

## Personal data and security

Essential:
- One personal-data policy module, used by logs, traces and error messages.
- Personal data (names, emails, phones, free text, payment codes, location) never in logs, traces or error messages.
- A table of data classes × where each may appear (at rest, logs, traces, bundle) in `docs/`, written before handling real data.
- Image uploads re-encoded, which strips EXIF (it carries GPS).
- The agent never writes to shared or production environments.
- A private app exposes no alternate URL that bypasses authentication (platform subdomains, preview URLs, public buckets).

## Learning notes

Recommended:
- A `docs/learning/` folder with its own `AGENTS.md` (and `CLAUDE.md` importing it): write only when the user asks; one file per phase (`NN-<slug>.md`, `00-setup.md` before phase 1) listed in a `README.md`; highlights only, one-line bullets; lessons reusable in other projects; format is a `#` title, bullets and optional `Links` (PRs, docs).
- At the end of each phase, offer to draft the highlights, and propose updates to this skill for lessons that apply to any project.
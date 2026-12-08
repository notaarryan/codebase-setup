---
name: codebase-onboarding
description: Onboard the user to an unfamiliar codebase. Maps the repo, writes a local ONBOARDING.md with Mermaid architecture diagrams, and gets the project running. Use when the user runs /codebase-onboarding, says they're new to a repo, or asks to explain or understand this codebase. Also handles "done" for an existing ONBOARDING.md (quiz, save notes, clean up).
---

# Codebase Onboarding

Gets the user from "just cloned it" to "ready to work". It writes a single local guide, `ONBOARDING.md`, that is never committed and gets deleted when they're done. Then it gets the project running on their machine.

## Step 0: Check for an existing guide

If `ONBOARDING.md` already exists at the repo root:

- If the user said they're **done**, go to [When the user says "done"](#when-the-user-says-done).
- Otherwise ask whether to **refresh** it or **start over**. For a refresh, read the `Generated at commit` line in the guide's header, run `git log --oneline <that-commit>..HEAD --stat`, and regenerate only the sections those changes affect.

## Step 1: Ask what they'll work on

Ask one question (use AskUserQuestion if available): *"What will you be working on? A ticket, a feature, an area of the code, or 'not sure yet'."*

- **A task or area is named**: go deep on that part and give the rest a short map.
- **Not sure yet**: cover the whole codebase at a high level, and skip section 7.

## Step 2: Map the codebase

Start with a quick survey yourself:

- `README*`, `CONTRIBUTING*`, `docs/`, the top-level folder layout
- Manifests: `package.json`, `pyproject.toml`, `pom.xml`, `build.gradle*`, `go.mod`, `Cargo.toml`, `CMakeLists.txt`
- How it runs: `docker-compose*`, `Dockerfile`, `Makefile`, CI config (`.github/workflows/`), `.env.example`
- Size and activity: `git ls-files | wc -l`, `git shortlog -sn --all | head`, `git log --oneline -15`

Never open secret files such as `.env` or keys. Use `.env.example` and the docs to learn which settings exist.

Then go deeper:

- **Small repo** (about 200 tracked files or fewer): read the important files directly.
- **Larger repo**: dispatch the built-in **Explore** agent in parallel, once per major area (for example frontend, backend, data/infra, and the user's focus area). Ask each one to report, in at most 40 lines:
  - what the area does, and its entry points
  - its key files, as `path:line`
  - how it talks to other areas: HTTP endpoints, function calls, queues, database tables, env vars, external services
  - anything surprising: generated code, unusual conventions, dead code
  - for the focus area only: the files and functions a change would most likely touch

Write the guide from these reports, not from re-reading the whole repo yourself, so the main conversation stays small.

## Step 3: Write ONBOARDING.md

Write it at the repo root, then hide it from git without touching the team's `.gitignore`:

```bash
grep -qxF 'ONBOARDING.md' .git/info/exclude 2>/dev/null || echo 'ONBOARDING.md' >> .git/info/exclude
```

If the folder isn't a git repo, tell the user the file won't be hidden automatically.

### Format rules

- Aim for a 15–20 minute read.
- Use at most 4 Mermaid diagrams.
- Point to files as `path:line` instead of pasting code. Quote at most 5 lines when a snippet is essential.
- Skip any section that doesn't apply, and drop its heading.
- Mark anything you couldn't confirm from the code with *(unverified)*.

### Mermaid rules

- Architecture: `flowchart LR`. Request flow: `sequenceDiagram`. Data model: `erDiagram`.
- Keep node labels short, and wrap labels in quotes if they contain spaces, parentheses or symbols: `api["API (Express)"]`.
- Label the edges with how the parts talk: `web -->|REST /api| api`, `api -->|SQL| db`.
- At most about 12 nodes per diagram. If more parts exist, group them.

### Template

````markdown
# Onboarding: <repo name>

> Generated <YYYY-MM-DD> at commit <short hash> for: <focus area, or "whole codebase">
> Local only, never committed. Say "done" to Claude when you've finished.

## 1. What this is
<2–4 sentences: what it does, who uses it, and the main tech stack.>

## 2. Architecture
```mermaid
flowchart LR
  ...
```
<A few lines explaining each part and the arrows that matter most.>

## 3. How a request flows
<One real user action, followed end to end.>
```mermaid
sequenceDiagram
  ...
```

## 4. Folder map
| Path | What lives here | Care level |
|---|---|---|
| `src/api/` | ... | Core / Touch often / Rarely / Generated, don't edit |

## 5. Data model
```mermaid
erDiagram
  ...
```

## 6. Run, test, build
| Task | Command | Status |
|---|---|---|
| Install | `...` | ✅ verified / ❌ failed (see Gotchas) / not run |
| Test | `...` | |
| Run locally | `...` | |
| Build | `...` | |

## 7. Where to start for your task
- Read first: `path:line` (why)
- Your change will probably go in: `path` (why)
- Tests to look at: `path`
- Related past changes: `<commit hash> <message>`

## 8. Gotchas
- <Unusual conventions, generated code, setup failures, things that look wrong but are intentional.>

## 9. Questions to ask your team
- <Things the code can't answer: why something is the way it is, ownership, deploy process, undocumented decisions.>
````

## Step 4: Get the project running

Ask before each step that installs or changes anything. In a team repo (more than one contributor), never change committed project files, such as configs, lockfiles or `.gitignore`, without asking first.

1. **Install dependencies** with the detected package manager or build tool.
2. **Run the tests.**
3. **Start the app** if it can run locally. Start it in the background, confirm it comes up (a log line, a port responding, or a health check), then stop it. Never leave a server running.
4. **Code quality**: if the repo has no formatter or linter, offer to run the `setup-code-quality` skill (as `/setup-code-quality` or `codebase-setup:setup-code-quality`, whichever exists).

If something fails, don't keep trying fixes in silence. Record what failed and the likely cause in section 8 (Gotchas), mark it ❌ in section 6, and move on. Update section 6 with the exact commands that worked.

## Step 5: Hand off

Tell the user, briefly:

- the guide is at `ONBOARDING.md` and is hidden from git
- how to see the diagrams: VS Code's built-in preview needs the "Markdown Preview Mermaid Support" extension (`bierner.markdown-mermaid`). JetBrains IDEs and Obsidian render Mermaid out of the box. Any diagram can also be pasted into mermaid.live.
- what worked and what failed during setup, in one line each
- to say **"done"** when they've finished reading

## When the user says "done"

Go through these in order, asking each time:

1. **Optional quiz**: offer 5 quick multiple-choice questions taken from the guide: architecture, how a request flows, where their task lives, how to run tests, and one gotcha. After each answer, explain the right answer in one or two sentences. Skip this if they decline.
2. **Save the useful bits**: offer to add the verified run, test and build commands and the gotchas, not the whole guide, to `CLAUDE.local.md` under an `## Onboarding notes` heading. Future Claude sessions in this repo read that file automatically. Make sure `CLAUDE.local.md` is git-ignored or listed in `.git/info/exclude`. Never edit the team's shared `CLAUDE.md` without asking.
3. **Keep a copy?** Ask if they want the guide saved outside the repo first, for example `~/Documents/onboarding/<repo>-ONBOARDING.md`.
4. **Delete** `ONBOARDING.md`, remove its line from `.git/info/exclude`, and confirm it's gone in one line.

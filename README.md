# codebase-setup

Two Claude Code skills for getting productive in any codebase quickly.

| Skill | What it does |
|---|---|
| **codebase-onboarding** | Maps an unfamiliar repo and writes you a local guide, `ONBOARDING.md`, with architecture and request-flow diagrams, a folder map, verified run and test commands, and where to start for your task. It also gets the project running. When you're done reading, it quizzes you (optional), saves the useful parts, and deletes the guide. |
| **setup-code-quality** | Sets up a formatter and linter if the project is missing them, plus a hook that formats every file Claude edits and sends lint errors back to Claude so it fixes them right away. |

They work together: onboarding offers to run setup-code-quality when a repo has no formatter or linter.

## codebase-onboarding

```
/codebase-onboarding
```

Or just say *"I'm new to this repo, explain it to me."*

1. **Asks what you'll work on.** If you name a ticket or area, it goes deep there and maps the rest briefly. If you're not sure yet, it covers everything at a high level.
2. **Maps the repo.** For larger repos it sends Claude Code's Explore agent through each area in parallel, so your main conversation stays small.
3. **Writes `ONBOARDING.md`** at the repo root, hidden from git through `.git/info/exclude`. It's never committed, and your team's `.gitignore` isn't touched.
4. **Gets the project running.** It installs dependencies, runs the tests and starts the app, asking before each install. Anything that fails goes into the guide's Gotchas section instead of being fixed quietly.
5. **When you say "done"**, it offers a 5-question quiz, saves the run commands and gotchas to `CLAUDE.local.md` so future sessions know them, and deletes the guide.

What's in the guide:

1. What this is
2. Architecture diagram (what talks to what)
3. How a request flows (sequence diagram)
4. Folder map
5. Data model (ER diagram)
6. Run, test and build commands, each marked verified or failed
7. Where to start for your task
8. Gotchas
9. Questions to ask your team

Sections that don't apply are left out.

**Viewing the diagrams:** the diagrams are Mermaid. In VS Code, install the [Markdown Preview Mermaid Support](https://marketplace.visualstudio.com/items?itemName=bierner.markdown-mermaid) extension and open the preview. JetBrains IDEs and Obsidian show them out of the box.

## setup-code-quality

```
/setup-code-quality
```

| Stack | Formatter | Linter (in the hook) |
|---|---|---|
| JavaScript / TypeScript / React | Prettier | ESLint |
| Python | Ruff | Ruff |
| Java | google-java-format | Not in the hook (offers Checkstyle in your build) |
| C / C++ | clang-format | Not in the hook (offers clang-tidy) |

- **Asks before installing anything.**
- **Personal by default.** The hook goes in `.claude/settings.local.json`, which isn't committed. You can choose to share it through `.claude/settings.json`.
- **Team check.** In shared repos it warns you before installing, because formatting can create large diffs.
- **Never blocks an edit.** It only reports back when the linter finds real problems.

## Install

**As a plugin** (the commands get a `codebase-setup:` prefix):

```
/plugin marketplace add notaarryan/codebase-setup
/plugin install codebase-setup@notaarryan
```

**As personal skills** (short commands such as `/codebase-onboarding`):

```bash
git clone https://github.com/notaarryan/codebase-setup.git /tmp/codebase-setup && mkdir -p ~/.claude/skills && cp -R /tmp/codebase-setup/skills/* ~/.claude/skills/
```

Restart Claude Code or run `/reload-skills`.

**Requirements:** [`jq`](https://jqlang.github.io/jq/) for the code-quality hook (`brew install jq`).

## License

MIT

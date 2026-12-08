# setup-code-quality

A Claude Code skill that sets up a formatter and linter for your project, plus a hook that keeps Claude's code clean as it works.

Run `/setup-code-quality` in a repo and it will:

1. **Look at the project.** It works out the stack and package manager and checks whether you already have a formatter and linter.
2. **Fill the gaps.** If a tool is missing, it recommends one, shows you the install command, and installs it only if you say yes.
3. **Install a hook.** After every file Claude edits, the hook formats that file and then lints it. If the linter finds problems, Claude sees them right away and fixes them before moving on.
4. **Test it.** It writes a deliberately messy file, shows you that it got cleaned up, and deletes it.

## Supported stacks

| Stack | Formatter | Linter (in the hook) |
|---|---|---|
| JavaScript / TypeScript / React | Prettier | ESLint |
| Python | Ruff | Ruff |
| Java | google-java-format | Not in the hook (offers Checkstyle in your build) |
| C / C++ | clang-format | Not in the hook (offers clang-tidy) |

The hook uses your project's own tools (`node_modules/.bin`, `.venv/bin`) first, then global ones.

## Safe by default

- **Personal unless you choose otherwise.** The hook goes in `.claude/settings.local.json`, which isn't committed, so your teammates' setup doesn't change. You can choose to share it through `.claude/settings.json`.
- **Team check.** In repos with several contributors, it warns you before installing, because the first edits to each file can produce large formatting diffs.
- **Never blocks an edit.** Formatting failures are ignored. The hook only reports back when the linter finds real problems.
- **Asks before installing anything.**

## Install

```bash
git clone https://github.com/notaarryan/setup-code-quality.git /tmp/setup-code-quality && mkdir -p ~/.claude/skills && cp -R /tmp/setup-code-quality/setup-code-quality ~/.claude/skills/
```

Then restart Claude Code, or run `/reload-skills`.

Requirements: [`jq`](https://jqlang.github.io/jq/) (`brew install jq`).

## Usage

```
/setup-code-quality
```

To remove the hook later, delete its `PostToolUse` entry from the settings file the skill reported.

## License

MIT

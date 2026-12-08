---
name: setup-code-quality
description: Set up a formatter and linter for the current project and a Claude Code hook that formats every edited file and sends lint errors back to Claude. Use only when the user runs /setup-code-quality or explicitly asks to set up formatting or linting, or when another skill (such as a codebase onboarding skill) tells you to run it.
---

# Setup Code Quality

Gives a project two things:

1. A **formatter and linter**, installed only if missing and only with the user's approval.
2. A **PostToolUse hook**. After every Edit or Write it formats the edited file silently, then lints that file. If the linter finds problems, they go straight back to Claude, which fixes them before moving on. The hook never blocks or fails an edit for any other reason.

The hook script is bundled at `scripts/code-quality-hook.sh` in this skill's folder.

## Step 1: Inspect the project

Find out, without changing anything:

- **Stack**: `package.json` (JS/TS; React if it lists `react`), `pyproject.toml` or `requirements.txt` (Python), `pom.xml` or `build.gradle*` (Java), `CMakeLists.txt` or `Makefile` with C/C++ sources (C/C++). A repo can have more than one.
- **Package manager** (JS/TS): `pnpm-lock.yaml` means pnpm, `yarn.lock` means yarn, `bun.lockb` or `bun.lock` means bun, otherwise npm.
- **Existing formatter**: Prettier config or dependency, `ruff`/`black` in pyproject, Spotless or google-java-format in the build file, a `.clang-format` file.
- **Existing linter**: `eslint.config.*` or `.eslintrc*`, ruff lint settings, Checkstyle, `.clang-tidy`.
- **Contributors**: `git shortlog -sn --all 2>/dev/null | wc -l`
- **Existing hooks**: check `.claude/settings.json` and `.claude/settings.local.json` for a PostToolUse hook that already formats or lints.

Report what you found in a short table: stack | formatter | linter | status. If everything is already in place, including the hook, say so and stop.

## Step 2: Fill the gaps

For each missing tool, recommend the default below and ask the user (use AskUserQuestion if available). Show the exact install command, and run it only after they approve.

| Stack | Formatter | Linter |
|---|---|---|
| JS/TS | Prettier (`<pm> add -D prettier eslint-config-prettier`) | ESLint 9 with a minimal `eslint.config.js`: `@eslint/js` recommended, `typescript-eslint` if TypeScript, `eslint-plugin-react-hooks` if React, `eslint-config-prettier` last |
| Python | Ruff (`uv add --dev ruff`, or `pip install ruff`) | Ruff (same tool) |
| Java | google-java-format CLI for the hook (`brew install google-java-format`); offer Spotless in the build for CI | Offer Checkstyle in the build. The hook does not lint Java, because per-file Java linting is slow |
| C/C++ | clang-format (`brew install clang-format`), plus `clang-format -style=google -dump-config > .clang-format` if the repo has no style file (ask which style) | Offer clang-tidy for manual or CI use. The hook does not run it, because it needs a compile database |

Rules:
- Never run interactive setup wizards such as `npm init @eslint/config`, because they hang. Write the minimal config file yourself.
- Use the project's package manager, and install as dev dependencies.
- For a stack not listed here, say it isn't supported yet and suggest the user's usual tools. Don't guess.

## Step 3: Team check

If the repo has more than one contributor, warn the user before installing the hook:

- The hook reformats every file Claude edits, so the first edit to each file may produce a large formatting-only diff.
- A formatter the team doesn't already use changes style for everyone who touches those files.

Suggest agreeing with the team first, or installing only the linter. Continue only after the user decides.

## Step 4: Install the hook

Ask where it should go. The default is personal:

- **Personal (default)**: copy the script to `~/.claude/hooks/code-quality-hook.sh` (overwrite it if it's older than the bundled one) and add the hook to `.claude/settings.local.json` with the command `~/.claude/hooks/code-quality-hook.sh`. Check that `.claude/settings.local.json` is git-ignored (`git check-ignore -q .claude/settings.local.json`). If it isn't, tell the user and offer to add it to `.gitignore`.
- **Shared** (only if the user chooses it): copy the script to `.claude/hooks/code-quality-hook.sh` in the repo, and add the hook to `.claude/settings.json` with the command `"$CLAUDE_PROJECT_DIR"/.claude/hooks/code-quality-hook.sh`. Both files get committed, so the whole team gets the hook.

Make the script executable (`chmod +x`). The script needs `jq`; if `command -v jq` fails, offer `brew install jq`.

Merge into the settings file, and never overwrite it. Back it up first, then append to the `hooks.PostToolUse` array:

```json
{
  "matcher": "Edit|Write|MultiEdit",
  "hooks": [{ "type": "command", "command": "<command from above>" }]
}
```

If a matching code-quality hook is already there, don't add a second one.

## Step 5: Test

1. Create a scratch file in a language the project uses, e.g. `.claude-quality-test.ts`, written with messy formatting and one obvious lint problem (an unused variable).
2. Read it back and show the user that the formatting was fixed, and that the lint error came back to you.
3. Delete the scratch file.

If formatting didn't happen, check that the tool is installed where the script looks (`node_modules/.bin`, `.venv/bin`, or on `PATH`) and that the hook appears in `/hooks`.

## Step 6: Report

Keep it short:
- Tools installed, and config files created or changed
- Where the hook lives (personal or shared) and which settings file it's in
- How to remove it: delete the PostToolUse entry from that settings file

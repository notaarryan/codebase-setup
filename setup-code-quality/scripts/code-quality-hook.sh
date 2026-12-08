#!/bin/bash
# Claude Code PostToolUse hook for Edit|Write.
# Formats the edited file silently, then lints it. If the linter finds
# problems, they go back to Claude (exit 2) so it fixes them right away.
# It never blocks or fails an edit for any other reason.

INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -z "$FILE" ] && exit 0
[ -f "$FILE" ] || exit 0

cd "${CLAUDE_PROJECT_DIR:-$(pwd)}" 2>/dev/null || exit 0

# Prefer the project's own copy of a tool, then a global one.
tool() {
  if [ -x "node_modules/.bin/$1" ]; then echo "node_modules/.bin/$1"
  elif [ -x ".venv/bin/$1" ]; then echo ".venv/bin/$1"
  else command -v "$1" 2>/dev/null
  fi
}

has_eslint_config() {
  for f in eslint.config.* .eslintrc .eslintrc.*; do [ -e "$f" ] && return 0; done
  [ -f package.json ] && jq -e '.eslintConfig' package.json >/dev/null 2>&1
}

EXT="${FILE##*.}"
LINT_OUT=""
LINT_RC=0

case "$EXT" in
  js|jsx|ts|tsx|mjs|cjs|vue|svelte|json|css|scss|less|html|md|yml|yaml)
    P=$(tool prettier)
    [ -n "$P" ] && "$P" --write --log-level silent "$FILE" >/dev/null 2>&1
    case "$EXT" in
      js|jsx|ts|tsx|mjs|cjs|vue|svelte)
        E=$(tool eslint)
        if [ -n "$E" ] && has_eslint_config; then
          LINT_OUT=$("$E" "$FILE" 2>&1); LINT_RC=$?
        fi ;;
    esac ;;
  py|pyi)
    R=$(tool ruff)
    if [ -n "$R" ]; then
      "$R" format --quiet "$FILE" >/dev/null 2>&1
      LINT_OUT=$("$R" check --quiet "$FILE" 2>&1); LINT_RC=$?
    fi ;;
  java)
    G=$(tool google-java-format)
    [ -n "$G" ] && "$G" --replace "$FILE" >/dev/null 2>&1 ;;
  c|cc|cpp|cxx|h|hh|hpp|hxx)
    C=$(tool clang-format)
    [ -n "$C" ] && "$C" -i "$FILE" >/dev/null 2>&1 ;;
esac

if [ "$LINT_RC" -ne 0 ] && [ -n "$LINT_OUT" ]; then
  {
    echo "Lint problems in $FILE (fix these before moving on):"
    echo "$LINT_OUT" | head -40
  } >&2
  exit 2
fi
exit 0

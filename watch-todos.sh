#!/usr/bin/env bash
#
# watch-todos.sh — monitor TODO.md and dispatch TODO-management skills on change.
#
# Usage: watch-todos.sh [-m|--model NAME] [DIR]
#   NAME model to run the agents with, passed to `claude --model` (an alias
#        like sonnet/opus/haiku or a full ID like claude-opus-4-8). Omit to
#        use claude's own configured default.
#   DIR  source folder whose TODO.md to watch (default: current directory).
#        Install the script once and point it at any project, e.g.
#            ./watch-todos.sh --model sonnet /path/to/my/project
#
# Markers:
#   - [ ]  unhandled          -> no action
#   - [x]  completed          -> no action
#   - [-]  handle next        -> spawn /todos-fix
#   - [?]  needs explanation  -> spawn /todos-explain
#   - [#]  invalid / won't do -> no action
#
# If TODO.md is missing or empty, /todos-create is run to bootstrap it.
#
# Requires `entr` (install with: sudo apt install entr) and `claude`.
#
# Env vars:
#   WATCH_DIR  directory containing TODO.md (overridden by the DIR argument)
#   MODEL      model for the agents (overridden by the --model flag)
#   DRY_RUN    if set, log the agent commands instead of running them

set -uo pipefail

# Pull --model/-m out of the argument list, leaving positionals (DIR or the
# literal "handle") in place. The entr `handle` re-invocation passes no flags;
# it inherits MODEL from the parent via env, like WATCH_DIR.
ARGS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -m|--model)
      if [[ $# -lt 2 ]]; then
        echo "[watch-todos] error: $1 requires a model name" >&2
        exit 1
      fi
      MODEL="$2"; shift 2 ;;
    --model=*)
      MODEL="${1#--model=}"; shift ;;
    *)
      ARGS+=("$1"); shift ;;
  esac
done
set -- ${ARGS[@]+"${ARGS[@]}"}   # set -u-safe when ARGS is empty

# Resolve the directory to watch:
#   - in the `handle` re-invocation, inherit WATCH_DIR from the parent via env
#     (its $1 is the literal "handle", not a directory)
#   - otherwise prefer the DIR argument, then $WATCH_DIR, then $PWD
if [[ "${1:-}" == "handle" ]]; then
  WATCH_DIR="${WATCH_DIR:-$PWD}"
else
  WATCH_DIR="${1:-${WATCH_DIR:-$PWD}}"
fi

# Normalize to an absolute path so entr/claude get a stable location regardless
# of where the script lives or is invoked from.
if ! WATCH_DIR="$(cd "$WATCH_DIR" 2>/dev/null && pwd)"; then
  echo "[watch-todos] error: directory not found: ${1:-$WATCH_DIR}" >&2
  exit 1
fi
TODO="$WATCH_DIR/TODO.md"
export WATCH_DIR             # inherited by the self-invoked `handle` subprocess
export MODEL="${MODEL:-}"    # same — empty means claude's configured default

# Run a single skill, honoring MODEL and DRY_RUN. $1 = slash command
# (e.g. /todos-fix).
run_agent() {
  local model_args=()
  [[ -n "$MODEL" ]] && model_args=(--model "$MODEL")
  if [[ -n "${DRY_RUN:-}" ]]; then
    echo "[watch-todos] DRY_RUN would run: claude -p \"$1\"${MODEL:+ --model \"$MODEL\"} --permission-mode acceptEdits"
    return
  fi
  ( cd "$WATCH_DIR" && claude -p "$1" ${model_args[@]+"${model_args[@]}"} --permission-mode acceptEdits )
}

# Echo the TODO lines matching a marker pattern, so the user can see exactly
# which tasks are being handed to the agent. $1 = grep -E pattern.
show_tasks() {
  grep -E "$1" "$TODO" | sed 's/^[[:space:]]*/  /' >&2
}

# Show an animated "Working..." indicator on stderr until killed. Runs in the
# background while the agent(s) work, giving feedback during the otherwise
# silent gap before the LLM produces output.
spinner() {
  local frames='|/-\' i=0 start
  start=$(date +%s)
  while :; do
    printf '\r[watch-todos] Working... %s (%ds)' \
      "${frames:i++%${#frames}:1}" "$(( $(date +%s) - start ))" >&2
    sleep 0.2
  done
}

# Inspect TODO.md and spawn the matching skills. Blocks until they finish so
# entr won't re-fire mid-run (which is what makes the [-]->[x] edit converge).
run_handler() {
  local pids=()
  if grep -qE '^[[:space:]]*- \[-\]' "$TODO"; then
    echo "[watch-todos] [-] detected -> /todos-fix" >&2
    show_tasks '^[[:space:]]*- \[-\]'
    run_agent "/todos-fix" &
    pids+=($!)
  fi
  if grep -qE '^[[:space:]]*- \[\?\]' "$TODO"; then
    echo "[watch-todos] [?] detected -> /todos-explain" >&2
    show_tasks '^[[:space:]]*- \[\?\]'
    run_agent "/todos-explain" &
    pids+=($!)
  fi
  if [[ ${#pids[@]} -gt 0 ]]; then
    spinner & local sp=$!
    wait "${pids[@]}"
    kill "$sp" 2>/dev/null
    printf '\r[watch-todos] done.%20s\n' '' >&2
  fi
}

# entr re-invokes the script in this mode on each change.
if [[ "${1:-}" == "handle" ]]; then
  run_handler
  exit 0
fi

# --- Startup guards -----------------------------------------------------------
if ! command -v entr >/dev/null 2>&1; then
  echo "[watch-todos] error: 'entr' not found. Install with: sudo apt install entr" >&2
  exit 1
fi
if ! command -v claude >/dev/null 2>&1; then
  echo "[watch-todos] error: 'claude' not found on PATH." >&2
  exit 1
fi

# --- Bootstrap: create TODO.md if missing or empty ----------------------------
if [[ ! -s "$TODO" ]]; then
  echo "[watch-todos] no TODO.md -> /todos-create"
  run_agent "/todos-create"
fi

# --- Watch loop ---------------------------------------------------------------
# -n non-interactive, -d watch the dir & exit on file replace/remove, -p act
# only on change. The while loop restarts entr if TODO.md is recreated.
#
# Run entr in the background and `wait` on it: a foreground command would defer
# our INT/TERM trap (so `while true` just respawns entr and Ctrl-C never takes
# effect), whereas `wait` returns the moment a trapped signal arrives, letting
# the trap stop entr and exit cleanly.
KEEP_WATCHING=1
ENTR_PID=""
stop() {
  KEEP_WATCHING=0
  [[ -n "$ENTR_PID" ]] && kill "$ENTR_PID" 2>/dev/null
  echo; echo "[watch-todos] stopped."
}
trap stop INT TERM

echo "[watch-todos] watching $TODO${MODEL:+ (model: $MODEL)} (Ctrl-C to stop)"
while [[ $KEEP_WATCHING -eq 1 ]]; do
  echo "$TODO" | entr -n -d -p bash "$0" handle &
  ENTR_PID=$!
  wait "$ENTR_PID"
done

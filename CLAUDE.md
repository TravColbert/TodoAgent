# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

An autonomous TODO-driven code-maintenance system. `watch-todos.sh` watches a target project's `TODO.md` and dispatches Claude Code agents (via `claude -p "/skill-name"`) when task markers change. The skills in `skills/` define the agent behaviors. The system is installed once here and pointed at other projects.

## Commands

```bash
./watch-todos.sh /path/to/project              # watch a project's TODO.md
./watch-todos.sh --model sonnet /path/to/proj  # override the agent model (-m, --model, --model=, or MODEL env; flag wins)
DRY_RUN=1 ./watch-todos.sh ...                 # log agent commands instead of running them
bash -n watch-todos.sh                         # syntax check
```

Test the dispatch logic without the watch loop by invoking `handle` mode directly, the same way entr does:

```bash
tmp=$(mktemp -d); printf -- '- [-] task\n' > "$tmp/TODO.md"
DRY_RUN=1 WATCH_DIR="$tmp" bash watch-todos.sh handle
```

Runtime dependencies: `entr` and `claude` on PATH.

## Architecture

**Marker state machine.** TODO.md lines use checkbox markers that both humans and agents edit. The human marks intent; the watcher dispatches; the agent marks completion:

| Marker | Meaning | Watcher action |
|---|---|---|
| `- [ ]` | unhandled | none |
| `- [-]` | human approved: fix it | spawn `/todos-fix` (marks `[x]` when done, `[#]` if invalid) |
| `- [?]` | human wants explanation | spawn `/todos-explain` |
| `- [x]` | completed | none |
| `- [#]` | invalid / won't do | none |

Missing or empty TODO.md at startup triggers `/todos-create` to bootstrap it. `/todos-prioritize`, `/todos-verify`, and `/todos-slop` are manual-only skills — the watcher never dispatches them.

**Self-re-invocation via entr.** The watch loop runs `entr ... bash "$0" handle` — entr spawns a *fresh process* of the same script with the literal argument `handle` on each file change. Two consequences:

- State must propagate through the environment, not arguments: `WATCH_DIR` and `MODEL` are `export`ed for the `handle` subprocess. Any new per-invocation setting must follow this pattern.
- `run_handler` blocks (`wait`) until spawned agents finish, so entr can't re-fire mid-run. This is what makes the agent's own `[-]` → `[x]` edit converge instead of triggering another dispatch.

The `[-]` and `[?]` handlers run as parallel background jobs within one dispatch.

**Skills deployment.** `skills/*.md` is the source of truth, but Claude Code reads them from `~/.claude/commands/` — they are plain copies, not symlinks. After editing a skill, re-copy it:

```bash
cp skills/*.md ~/.claude/commands/
```

Editing `skills/` alone has no effect on the running agents.

## Known quirk

Under `DRY_RUN` with no TODO.md, the bootstrap never actually creates the file, so entr loops printing "unable to stat" until killed.

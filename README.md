# todo-agent

Autonomous TODO-driven code maintenance. `watch-todos.sh` watches a project's
`TODO.md` and dispatches [Claude Code](https://claude.com/claude-code) agents
to fix, explain, or audit tasks as you mark them — you steer the work by
editing checkbox markers; the agents do the rest.

## Requirements

- [`claude`](https://claude.com/claude-code) on your PATH
- [`entr`](https://eradman.com/entrproject/) — `sudo apt install entr`

## Setup

Install the skills as Claude Code slash commands (one-time, and again after
editing any skill):

```bash
cp skills/*.md ~/.claude/commands/
```

## Usage

```bash
./watch-todos.sh /path/to/your/project
```

If the project has no `TODO.md` (or it's empty), the agent first audits the
codebase and creates one. The script then watches the file and reacts whenever
you save a marker change. Stop with `Ctrl-C`.

### Workflow

`TODO.md` entries are markdown checkboxes. You hand work to the agents by
changing a task's marker:

| Marker  | Meaning                  | What happens on save                                  |
|---------|--------------------------|-------------------------------------------------------|
| `- [ ]` | open task                | nothing — waiting for your decision                    |
| `- [-]` | **fix this**             | agent validates, tests, fixes, then marks it `[x]`     |
| `- [?]` | **explain this**         | agent explains the issue and suggests fixes (no edits) |
| `- [x]` | done                     | nothing                                                |
| `- [#]` | invalid / won't do       | nothing                                                |

A typical loop: the agent populates `TODO.md` with findings → you review and
mark a task `[-]` (or `[?]` if you want context first) → save → the agent
handles it → repeat.

### Choosing a model

By default agents run on whatever model your Claude Code is configured to use.
Override it per invocation:

```bash
./watch-todos.sh --model sonnet /path/to/project   # alias or full model ID
MODEL=claude-opus-4-8 ./watch-todos.sh /path/to/project
```

The `--model` (or `-m`) flag takes precedence over the `MODEL` env var.

### Dry run

See what would be executed without spending tokens:

```bash
DRY_RUN=1 ./watch-todos.sh /path/to/project
```

## Skills

The watcher dispatches the first three automatically; run the rest yourself as
slash commands inside a Claude Code session:

| Skill               | Trigger          | What it does                                              |
|---------------------|------------------|-----------------------------------------------------------|
| `/todos-create`     | missing TODO.md  | audits the codebase and writes an initial TODO.md          |
| `/todos-fix`        | `[-]` marker     | validates, tests, and fixes the task                       |
| `/todos-explain`    | `[?]` marker     | explains the issue with code and examples, changes nothing |
| `/todos-prioritize` | manual           | ranks open `[ ]` tasks and makes a case for the top one    |
| `/todos-verify`     | manual           | re-checks `[x]` tasks; reopens any not fully resolved      |
| `/todos-slop`       | manual           | audits for AI-generated anti-patterns, appends findings    |

## Notes

- Fix and explain agents run with `--permission-mode acceptEdits` inside the
  watched project directory.
- The watcher blocks while agents work (a spinner shows progress), so the
  agent's own edits to `TODO.md` don't re-trigger it.
- Under `DRY_RUN` with no `TODO.md`, no file is ever created, so entr will
  loop complaining it can't stat the file — expected; Ctrl-C to stop.

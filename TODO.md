# TODO

## Security

- [x] `run_agent` hardcodes `--permission-mode acceptEdits`, meaning every dispatched agent auto-accepts all file edits with no confirmation — a malicious or erroneous TODO entry could cause an agent to destructively modify the target project without any prompt (`watch-todos.sh:80`). Add a .env var and CLI flag that allows the operator to explicitly opt-in to `acceptEdits`. The new flag or .env var does not affect the ability of the script to create a new TODO.md if none exists or for the script to respond to prompts for explanations (`- [?]`). It only affects the script's ability to begin acting upon the TODO.md and invoking changes to the codebase (`- [-]`).
- [#] No validation of the skill-name argument passed to `run_agent` — if the call sites ever become dynamic, unsanitized input could reach the `claude` invocation (`watch-todos.sh:73-81`)

## Logic Errors

- [x] Race condition in the `stop()` signal handler: `ENTR_PID` is assigned on the line _after_ `entr ... &` (lines 167-168), so a `SIGINT`/`SIGTERM` arriving between those two lines sees an empty `ENTR_PID` and fails to kill the entr process (`watch-todos.sh:158-169`)
- [x] Agent failures inside `run_agent` are fully silent — the subshell's exit code is discarded, so a crashed or refused-permission `claude` run looks identical to a successful one; the watcher continues and the marker is never updated (`watch-todos.sh:80`)
- [x] `run_handler` dispatches `[?]` and `[-]` agents in parallel background jobs; if both are present and the fix agent modifies TODO.md while the explain agent is still running, the explain agent may read a partially-updated file (`watch-todos.sh:104-124`). For the commands that are driven by edit events on the TODO.md maybe tasks that invoke those commands (e.g. todos-fix and todos-explain) should not run parallel. Maybe those tasks invoking the same command can run parallel but not two tasks from invoking different commands. Perhaps there should be an order to when event-driven commands are invoked: todos-explain -> todos-prioritize -> todos-fix -> todos->verify.

## Code Quality

- [x] `spinner & local sp=$!` on a single line (line 119) is non-obvious and fragile — `local` should be on its own line after the background job so intent is clear and `$!` is unambiguous (`watch-todos.sh:119`)
- [x] The `while` watch loop silently restarts `entr` on any exit, including error exits — a misconfigured `entr` (e.g., missing file after TODO.md is deleted) will spin indefinitely with no diagnostic output (`watch-todos.sh:166-170`)
- [x] No `.gitignore` in the repo — editor swap files, OS metadata files (`.DS_Store`, `Thumbs.db`), and shell history could be accidentally committed

## Maintenance

- [x] Skill files must be manually copied to `~/.claude/commands/` after every edit — there is no `Makefile`, `install.sh`, or `npm run install-skills` target to automate or verify this, making it easy to run stale skills without realizing it
- [ ] `todos-fix.md` instructs the agent to "build a test" before fixing, but specifies no test framework — on projects with no existing test suite the agent will invent one, producing tests that may never be run again
- [x] No minimum version documented for `entr` or `claude` CLI dependencies — behavior differences across versions (e.g., `entr -d` semantics) can cause silent failures without a version guard

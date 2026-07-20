# Embellish TODOs Marked: [!]

Read TODO.md and act on every task marked `[!]`, one at a time. These are tasks
that were jotted down quickly and are under-specified — they need an interview
step before their scope is precise enough to act on. For each:

1. **Investigate.** Locate the code the task refers to and read enough of it to
   understand the current behavior, the constraints, and what a real solution
   would touch. Mark it `[#]` (and note why in the line) if the referenced code
   doesn't exist, the condition can't actually occur, or it's already handled.

2. **Interview me.** Ask focused questions to pin down the scope: what the
   desired behavior is, what success looks like, which cases matter and which are
   out of scope, and any constraints or preferences. Ground each question in what
   you found in step 1 — reference specific files and code rather than asking in
   the abstract. Ask only what you genuinely can't settle from the code; keep it
   to the few questions that actually change the task.

3. **Rewrite the task.** Replace the vague line with a precise, highly-specified
   description of the work: what to change, where, and the criteria that decide
   success or failure. Keep it to a task, not a plan — enough that `/todos-fix`
   could act on it without guessing. If the answers reveal it should be several
   distinct tasks, split it into multiple lines.

4. **Mark `[ ]`.** The refined task is now ready for me to approve with `[-]`.

Do not change any code — this skill only sharpens the task description. Prefer
simple, small scopes over large, complicated, or over-modularized ones; the
embellished task should describe the simplest thing that works well.

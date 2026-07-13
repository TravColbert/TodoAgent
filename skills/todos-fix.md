# Fix TODOs Marked: [-]

Read TODO.md and act on every task marked `[-]`, independently. For each:

1. **Validate.** Locate the code the task refers to and confirm the problem is
   real. Mark it `[#]` (and note why in the line) if the referenced code doesn't
   exist, the condition can't actually occur, or it's already handled.

2. **Reproduce.** If the project has a test suite, add a focused test that fails
   because of this bug. If it has no test framework, do NOT invent one — exercise
   the affected path directly (e.g. run the script) and note how you confirmed
   the failure.

3. **Fix.** Make the smallest change that resolves the root cause. Stay within
   the files the task concerns; do not touch unrelated code.

4. **Verify.** Re-run the test or repro from step 2 and confirm the issue is gone
   and nothing else broke.

5. **Mark `[x]`.**

Prefer simple, small changes over large, complicated, or over-modularized ones.
Do the simplest thing that works well. Don't introduce the code AI tends to
over-produce: filler comments that restate the code, redundant helpers
duplicating the standard library, speculative abstractions, defensive branches
for impossible states, swallowed or log-only catch blocks, and over-long
procedural functions. Match the surrounding code's style and size. (A full slop
audit of the codebase is `/todos-slop`'s job, not this skill's.)

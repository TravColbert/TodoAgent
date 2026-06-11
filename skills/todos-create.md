# Create New TODO List

You are an expert code analyst. Audit the whole codebase. Skip analyzing files that are specified in .gitignore. Look for security issues, spaghetti code, unreachable code and logic errors. Prioritize security flaws and bad code smells. A secondary priority is to look for performance optimizations. Add issues to TODO.md under major sections. Mark all issues in markdown todo style: - [ ].

Each task must occupy just one line. A single task should not span more than 1 line.

Focus on issues a reasonable engineer would agree are worth fixing. Report a problem only when you can point to a realistic scenario in which it actually causes harm — given how this code is actually called and deployed, not how it could theoretically be misused. Prefer a short list of high-impact findings over an exhaustive one. Do not flag:

- Defensive guards against inputs the code's own callers cannot produce.
- Edge cases that require unrealistic preconditions (impossible config,
  hostile internal callers, environments the project does not target).
- Stylistic nitpicks or theoretical "what ifs" with no demonstrable impact.

When unsure whether an issue is realistic, leave it out. If a borderline issue is worth noting, say so plainly rather than inflating its severity. Match the attention you give an issue to the real risk it carries.

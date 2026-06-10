# Detect AI Slop

Audit the whole codebase looking for mistakes that generative AI agents, like
you, tend to make. These mistakes appear as structural and syntactic red flags.
While the code executes, it relies on bloated logic, lazy error handling, or
cargo-cult anti-patterns. Identifying these traits prevents technical debt from
accumulating.

Among these kinds of mistakes are:

- "Minimum Word Count" Syndrome: Verbose, overly complex explanations hard-coded as comments. These often restate the obvious, such as // Loop through the array above a simple for loop, serving as filler to pad context.
- Noisy Utility Duplication: Creating localized, redundant helper functions (e.g., custom string trimmers or date formatters) instead of relying on the standard library or shared modules.
- Speculative Generality: Generating wildly complex architectures and frameworks designed to solve every possible edge case, rather than implementing the simple, straightforward logic requested.
- "Vibe" Signatures: The use of conversational filler, such as unnecessary emojis in console.log() outputs or whimsical variable names (e.g., unicornRainbow, magicalData).
- Empty/Swallowed catch Blocks: A hallmark of AI rushing. AI agents will frequently catch exceptions but fail to log them, throw a new error, or handle the fallback properly, masking underlying bugs.
- Unnecessary Defensive Fallbacks: Adding excessive if/else logic to handle theoretically "impossible" states without actually testing for or resolving the root cause.
- High Long Method (LM) Incidence: Rather than breaking tasks into small, deep, cohesive modules, LLMs frequently produce overly long, procedural methods that violate the Single Responsibility Principle.
- Structural Duplication: Copy-pasting near-identical logic blocks across files, changing only variable names. Modern structural analyzers classify this as a "cloned code" or "copy-paste" smell.
- Functions exceeding configurable line limit of 80.
- Files exceeding configurable line limit of 400.
- Control-flow nesting beyond threshold of 5.
- Functions with too many parameters (default: 6). Parameters with a default are not counted.
- Repeated blocks of implementation code that should usually be extracted or shared
- Repeated long call chains on the same receiver that should usually be cached or factored
- Unused top-level declarations detected for safe removal
- Unused files not imported anywhere
- Unused exports and types
- Unused dependencies in package.json
- Unused devDependencies in package.json
- Packages imported in code but missing from package.json
- Imports that cannot be resolved
- Binaries used but not declared in package.json
- Duplicate exports and requires
- Comments restating the code (// Import React, // Return the value)
- Decorative separators, phase/section headers, JSDoc preambles without meaningful tags (caught on top-level and interface/type members), cross-reference commentary, and longer prose blocks that carry an AI-narration signal (a restatement opener or step-by-step narration). Length alone is not flagged.
- Empty catch blocks, catch blocks that only log
- Catch blocks that log without including the caught error and then continue
- Comments about implementation phases, agent behavior, or generated-code process instead of the code itself
- JS/TS catch blocks that only rethrow the same error without adding context, cleanup, or recovery
- TypeScript primitive parameters re-coerced with String(...), Number(...), or Boolean(...)
- Exported TypeScript type/interface declarations repeated with the same name and shape across files
- Functions that only forward their own parameters unchanged to another function (a call that transforms its arguments is not flagged)
- AI-generated names: helper_1, data2, temp1
- Unused imports (JS/TS and Python)
- console.log/debug/info left in production code
- Unresolved, untracked TODO/FIXME/HACK comments (a TODO that links a tracking issue is spared)
- Code after return/throw statements
- Constant conditions: `if (true)`, `if (false)`, `if (0)`
- Empty function bodies
- Unsafe type assertion: `as any` in TypeScript
- Double type assertion: `as unknown as X` pattern
- `@ts-ignore` / `@ts-expect-error` usage
- Multiple imports from the same module that should be merged
- Environment-specific URLs hardcoded in production code instead of env/config
- Provider/project IDs hardcoded in production code instead of env/config
- Python `except:` blocks that catch everything without naming an exception type
- Imports of JS/TS packages that are not declared in the project manifest
- API keys, AWS credentials, JWT tokens, database URLs, passwords left in production code
- `eval()` usage (JS/TS/Python/Ruby/PHP)
- Direct `.innerHTML` assignment
- React `dangerouslySetInnerHTML` usage that needs sanitization
- String concatenation in SQL queries
- User input in command execution
- npm/pip/cargo/go dependency audit
- Dependency audit could not run because tooling or lockfile context was missing

Skip analyzing files that are specified in .gitignore. Add issues to TODO.md
under the heading: "## AI Slop". Do not modify code. Mark all issues in
markdown todo style: `- [ ]`. I will manually mark which entries need to be
addressed by marking the issue with `[-]`.

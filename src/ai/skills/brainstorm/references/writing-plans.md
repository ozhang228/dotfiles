# Writing Plans

Format and rules for the implementation plan produced at the end of brainstorming. The plan is a step-by-step document for an agent with zero codebase context. Oscar reads `tmp/plan.html` instead, so put every implementation detail here.

## What the plan contains

- **Approved behaviors** — the full test tree from `plan.html` with its given/when/then values, plus the assumptions, invariants, and manual checks. Copy them unchanged; this file must stand alone.
- **Design** — interfaces and types, data and schema changes, request and response shapes, failure handling, and the reason for any choice an implementer might otherwise undo
- **Existing code to use** — paths and names of the helpers, components, and patterns to build on

- **File structure** — exact paths for files to create or modify, locked in before tasks are written
- **TDD tasks** — each task names the tree entries it covers and follows: write failing test → run to confirm fail → implement → run to confirm pass. Do NOT include "stop for user review" between tasks — the default is to run the full plan end-to-end with a single review at the end. The user handles all commits, so never include commit steps in the plan.
- **No placeholders** — every step has exact commands and expected output. Include code only when it clarifies a non-obvious contract; do not duplicate the implementation in the plan.

## Where plans are saved

`cwd/tmp/PLAN.md`

## Key quality rules

- Start with the work itself. Leave out planning steps such as "settle open questions" and lists of what was already settled; state each decision once, in the section that uses it
- Every automated test in the tree belongs to exactly one task
- Each task produces working, testable software on its own
- If the spec covers multiple independent subsystems, split into separate plans
- Exact file paths always — no `path/to/file.py`
- Keep each step concrete enough to execute without rediscovering the design

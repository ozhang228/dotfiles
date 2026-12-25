# Local Visual Plan Authoring

Use this reference when authoring the plan page for the brainstorm skill.

Brainstorm produces two files with different readers:

- `tmp/plan.html` is for Oscar. It states the behaviors, briefly.
- `tmp/PLAN.md` is for the agent that implements. It carries the file paths,
  interfaces, data changes, and steps. See `references/writing-plans.md`.

Keep implementation detail out of `plan.html`. If Oscar needs a technical fact to
approve a behavior, state it in that behavior's details.

## Before writing the page

Resolve every question with Oscar in chat, one at a time. The page contains only
decided behavior: no open questions, options, or placeholders. If writing the page
exposes a new question, return to chat and settle it first.

## Page structure

Use exactly these sections, in this order:

1. **Summary.** The feature as the title, then two or three sentences on what we
   are building and what Oscar will be able to do. No background or rationale.
2. **Assumptions** and **Invariants**, side by side. Neither gets a new test.
   - An assumption is something we believe that nothing enforces, so it could be
     wrong. Details: `Based on`, `If wrong`. Say plainly when it is a guess.
   - An invariant is something the design keeps true. Details: `Kept by`, naming
     the type, constraint, or existing test that enforces it, and `Protects`. If
     nothing enforces it, it is an assumption or it needs a test.
3. **Automated tests.** A tree nested like the test file: each group is a
   `describe`, each leaf an `it`. Details: `Given`, `When`, `Then`, `Why`.
4. **Manual checks.** What only a person can confirm. Details: `Do`, `Expect`.

After Assumptions and Invariants, and after each top-level test group, add one `check`
block. It gives a new situation and asks what the planned behavior would do, so Oscar
finds out before approving whether the plan means what they think it means. Checks
are not open questions: every answer is already decided on the page.

Do not add a file map, diagram, options comparison, or API section. Add a
diagram only when Oscar asks for one or a behavior cannot be understood without it.

## Writing the entries

- A leaf reads as a sentence with its groups: "Shopping cart,
  shipping cost, is free from $50".
- Describe what the user sees or receives, in plain words. No function names, file
  paths, or library names.
- Put concrete values in `Given` and `Then`, but make them simple and general. Do not
  copy real records, people, dates, or counts from the current situation. The behavior
  should read the same for any user on any day.
- Keep each detail to one sentence. Choose entries using `references/testing.md`.

## Layout

- Build the page from `references/structured-blocks.md`: the tokens, base styles,
  and the `behavior-tree` and `check` blocks. Copy only the CSS the page uses.
- Use `.page-wide` and `.cols` so the page grows sideways before it grows down.
  Balance the test columns by height.
- Groups start open and leaves start closed, so the page can be skimmed without
  clicking.
- Keep the page self-contained: no packages, remote scripts, or published content.

## Validation

- Every section is present and holds only decided behavior.
- Every check has exactly one correct choice, and the page supports it.
- Every class used is defined in the page's own `<style>`.
- In a browser, leaves open and close, and nothing overflows on a narrow screen.
  If no browser is available, report that.
- Serve `tmp/` with an already-available static server bound to `0.0.0.0`, and
  report the URL and the file path.

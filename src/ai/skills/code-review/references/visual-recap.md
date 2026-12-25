# Local Visual Recap Authoring

Use this reference when authoring the review page for the code-review skill.

A review produces two files with different readers:

- `index.html` is for Oscar. It explains the change, then lists the fixes.
- `review.md` is for the agent that applies the fixes. It holds every finding in
  full, in the format given in `SKILL.md`.

Both live in `./tmp/review-<branch-name>-recap/`. Use `plans/<slug>/` only when
Oscar explicitly wants the review checked in.

## Page structure

Use exactly these sections, in this order:

1. **Summary.** Two to four sentences: what changed, whether the approach is
   sound, and the most important thing to fix, or that there is nothing to fix.
2. **Understanding the change.** One sentence saying where to start, then a
   `walkthrough` block.
3. **Fixes.** A `fixes` block with one section per category.

Do not add a separate file map or a modeling section. Add a diagram only
when Oscar asks for one, or beside a file whose behavior cannot be understood
without it, such as a state machine or a concurrent flow. Follow the `check`
rules in `references/structured-blocks.md` for the questions.

## Understanding the change

- **Find the core first.** It is the smallest piece that everything else in the
  change exists to support: usually a type, function, schema, or rule. It is often
  not the largest diff. If a change has two unrelated cores, say so in the summary
  and recommend splitting it.
- **Step outward by dependency.** Group files by distance from the core: what uses
  it directly, then what uses those. Name each group after what it is, such as "Checkout page". Use
  two to five groups.
- **Never put tests here**, including test helpers, stories, fixtures, and checks
  about them. The behaviors were settled during `brainstorm`; this section shows the
  code that causes them. Problems with tests belong in Fixes.
- **Leave out files unrelated to the change.** They appear only in Fixes, under
  Simplification, as something to take out.
- **Include every other changed file**, including deleted ones. Files that changed the
  same mechanical way may share one entry that lists them.
- **Say what changed, not what the file is.** Oscar should leave each file able to
  say what it was like before, what it is like now, and why. Give each file:
  - One sentence with the point: the single thing to take away, stated as an effect
    ("A cart of exactly $50 now ships free"), not a description ("Calculates
    shipping").
  - Before and now, side by side, in terms someone could observe: real values, real
    output, or a small rendering of the interface. Not a paraphrase of the code.
  - One or two sentences on why it was changed or what it causes elsewhere. Explain
    a term the first time it is needed. Leave this out when the point says it all.
  - What causes it: the exact names or lines responsible for the difference, and
    what they do, in one or two sentences directly above the diff ("`total > 50`
    became `total >= 50`, so $50 itself now counts"). For logic, follow one
    input through the lines that now treat it differently. When a file has several
    separate causes, number them and put the same number on the lines each one
    explains, so every changed line belongs to a point.
  - The diff, taken mechanically from the real change. For a long file, show the
    lines that matter and say how many were left out.
- **End each group with a `check`** as its own entry in the walkthrough, so `Next`
  leads into it. It asks Oscar to use what that group just showed.
- Before finishing, reread each entry as someone who has never opened the project.
  If the honest reaction is "so what?", rewrite it.
- Read in order, the entries should tell one story. Each should need only what came
  before it.

## Fixes

- Categories, in this order: Bugs, Testing, Performance, Simplification, Nits.
  Show only categories that have findings. With no findings at all, say so in one
  sentence.
- Number the fixes in one sequence across all categories, so Oscar can say "do 2
  and 4". Use the same numbers in `review.md`.
- The title says what is wrong or what to do, in plain words.
- Opening a fix shows `Why` (the concrete consequence), `Where` (`file:line`,
  linked to that file in the walkthrough when it is there), and the proposed change as removed and
  added lines. A finding that needs an answer shows the question instead.
- Say when a proposed change relies on something that does not exist yet.
- A bug's `Why` includes the input that triggers it and what happens.
- Do not leave a finding out of either file.

## Building the page

- Build from `references/structured-blocks.md`: the tokens, base styles, and the
  `walkthrough`, `check`, `behavior-tree`, and `fixes` blocks. Copy only the CSS and script
  the page uses. Use `.page-wide`.
- `api-endpoint`, `columns`, and `boundary-matrix` may appear inside a file's entry
  when the change is to an API, a data shape, or failure handling.
- Keep the page self-contained: no packages, remote scripts, fonts, or published
  content. Read diffs and source from local files and commands only.
- Mark anything inferred rather than read from the code. Replace credentials with
  obvious placeholders (`sk-•••`).

Skip the page for a tiny diff that reads faster as plain text.

## Validation

- `index.html` and `review.md` exist and agree, with no placeholders.
- Every changed file appears in the walkthrough, except tests and unrelated files.
  Every group ends in a check with exactly one correct choice.
- Every unrelated file has a fix.
- `review.md` names the changed test files, so none go unmentioned.
- Every class used is defined in the page's own `<style>`.
- In a browser, every file opens, `Next` reaches the last file, each fix links to
  its file if the walkthrough has it, and nothing overflows on a narrow screen. If no browser is available,
  report that.
- Serve the folder with an already-available static server bound to `0.0.0.0`, and
  report the URL and the file path.

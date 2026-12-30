---
name: brainstorm
description: 'Use before creative implementation with real design space: features, components, scripts/tools, system designs, or proposal planning. Also trigger on "grill me", "stress-test this", and "interview me". Challenge the premise, ask one question at a time without proposing an answer, define expected behaviors, and get approval before coding. Skip purely mechanical changes with no design decisions, throwaway experiments, and handoff summaries.'
---

# Brainstorming

- Help turn ideas into fully formed specs through collaborative dialogue.
- Understand the current project context, then ask questions one at a time to refine the idea. Afterwards, present the design and get user approval.
- Skip purely mechanical changes with no design decisions.
- Skip when the user just wants to *try something out* — a throwaway probe, a `tmp/` experiment, a "let me see if this works" spike with no intent to ship. 
- A specific request or existing example doesn't necessarily mean the approach is settled. When unsure, briefly raise the approach with Oscar before making changes.

## Chat output

Follow the Communication rules in the global instructions; this skill does not relax them. `tmp/plan.html` holds the behaviors, `tmp/PLAN.md` holds the implementation detail, and chat stays short.

- Start with the substance: the context for the first question, then the question. Do not announce the process, outline upcoming phases, or list "settle open questions" as a step; resolving questions is what brainstorming is.
- Do not recap what is already settled. Mention an earlier decision only when the current question depends on it.
- A grilling turn is at most 3 lines of context, then one question.
- Approaches are 2–4 ranked options, one line of trade-off each, recommendation first when Oscar asks for one.
- After writing the plan: served URL and the next action. The page already lists the behaviors, so do not repeat them.
- Give the context below in chat, only as much as the current question needs. Do not put it in the plan page.

## Tests before code

Do not create or edit any test or source file until Oscar has approved the test list in chat. "Let's start" means start on the test list, not the code.

1. Propose the tests for one component or behavior group, as plain sentences with given / when / then.
2. Go through them with Oscar: what is missing, wrong, or not worth testing.
3. After approval, write those tests, show them failing, and stop for the go-ahead before implementing.
4. Implement, show them passing, then move to the next group.

Small work may skip the plan page, never this section.

## Explain the context before designing

- Assume Oscar has no prior knowledge of this repository, domain, or earlier discussion. Define the concepts and vocabulary needed for this decision without turning the explanation into a general tutorial.
- Explain what exists today, who uses it, and the smallest concrete scenario that exposes the problem or unmet need. State why it matters before discussing a fix or asking a design question; do not ask Oscar to reconstruct context you can establish from the code.
- Distinguish existing behavior and interfaces from proposed additions. Trace an example through inputs, important functions, dependencies, and outputs so the proposed change has a clear place in the system.
- Draw a self-contained HTML diagram only when a question is hard to follow without one. Follow the shared rendering guidance in `references/structured-blocks.md`.
- For a question about how a UI should look or behave, build a clickable HTML mockup before asking it. Show 2–3 layouts on one page with a switcher, use the app's real theme colors and made-up data, and serve it from `tmp/`. This is separate from `plan.html`, which still holds only decided behavior.

## Challenge the premise first

Before design, sanity-check the work itself. The user often has a thread to pull but hasn't decided whether the work is worth doing, surface that 

- Is the request redundant with an existing system? 
- Is the user's framing the right one, or is there a simpler interpretation of their goal?
- Is there an existing solution they don't know about?

If the premise looks shaky, raise it early. 

## References

| Topic              | Reference                            | When                                      |
| ------------------ | ------------------------------------ | ----------------------------------------- |
| Testing            | `references/testing.md`              | Defining behavior contracts and deciding verification |
| Writing Plans      | `references/writing-plans.md`        | How to write plans for implementation     |
| Local Visual Plans | `references/visual-plan.md`          | Authoring self-contained local plans      |
| Structured Blocks  | `references/structured-blocks.md`    | Component library (shared with `code-review`) |

## Workflow

Follow these phases in order:

### Model routing

- Keep discovery, grilling, design, behavior contracts, plan authoring, and plan review in the primary thread on the user's selected model and reasoning effort. Do not delegate planning to a cheaper model.
- After design approval, delegate nontrivial implementation to one implementation-focused subagent on the host's faster implementation-tier model (inherit the primary model when the host offers no cheaper tier) with high reasoning effort. Give it the approved plan page, `tmp/PLAN.md`, and instruction to edit the working tree and run the relevant tests. Delegate one approved group at a time, after Oscar has seen its tests fail.
- Keep a clearly mechanical edit in the primary thread when spawning an agent would cost more than the work. If delegation is unavailable or subagents cannot write, implement in the primary thread; use read-only subagents only for focused review or verification.
- The primary thread owns acceptance: inspect the worker's complete diff, verify it implemented the approved design, run the test suite and static checks, and send defects back to the same worker when practical. Do not accept a worker's summary as verification.

- Explore project context - check files. Look for sibling/reference implementations in user repos. Do not accept them at face value, for each pattern you'd borrow, ask "why did they do it that way, and does that reason apply here?" If the answer is "because X does it this way," that's not a justification. Expect to argue the pattern's merits before adopting it.
  - Verify the rails the design will stand on, don't assume them. Two recurring misses: (1) designing a new field/column/plumbing path when an existing one already carries the value — grep for the canonical field first. (2) designing on top of a claim like "downstream X handles entity Y" or "this value has one consumer" — read X's actual code path and trace every consumer before building on it. 
  - Audit ownership before proposing the file map. For every new or moved file, ask whether the capability belongs in this repository, package, and module; whether its directory makes the conceptual owner obvious; and whether an existing owner should be extended instead. Use import direction and cycle avoidance as tie-breakers, not as the primary placement rationale.
- Grill the design, this is the default phase before any coding. Interview the user about every aspect of the plan until you reach a shared understanding. Walk down each branch of the design tree, resolving dependencies between decisions one-by-one (answer the decision an upstream choice depends on before the choices that hang off it). Don't stop at the first layer of questions; keep going until there's nothing load-bearing left unresolved.
  - If a question can be answered by exploring the codebase, explore instead of asking.
  - **Ask without proposing an answer.** Let the user reason through it first — this is a two-way discussion, not the user rubber-stamping a recommendation: it tests their own understanding of the design, and their answer (including the reasoning behind it, and any constraints or context you didn't have) is what should actually shape the decision. Only give your own recommendation if the user asks for one or says they're unsure; even then, give it as a reaction to what they've said so far, not a default opener.
  - Ask one question at a time, and wait for the answer before the next.
  - Default to prose questions instead of requesting user input. 
  - Collapse scope the moment grilling reveals the work is small. Don't run the whole workflow for a trivial change, but always keep Tests before code
- Present suggested approach - talk about tradeoffs and if there are any other possible approaches that have different tradeoffs. If correctness depends on a tradeoff phrased as present-tense fact ("X is true in practice"), verify it or flag it as `todo` in the assumption-list — never accept it silently. 
- When explaining a function in a design, lead with a concise signature showing named inputs and output, followed by one sentence describing its purpose or side effects. Use the real interface and types where known; do not invent a signature for behavior that has not been designed yet.
- Make the mechanism concrete before presenting files. Name the durable unit of work, success, failure/retry, and ordering. For stateful, concurrent, or partial-failure designs, walk through the smallest example that distinguishes the proposed behavior from the current behavior.
- Map failure boundaries when errors can be handled at different scopes. Turn what the user sees into tests, and record the handling scope and why it is safe in `tmp/PLAN.md`. Do not imply partial recovery when identity or ordering is no longer trustworthy.
- Define the behaviors as a test tree. This is the center of the plan. Work through it with Oscar in chat, turning each unclear behavior into a question with a concrete example, until every one has a decided outcome. Classify each as a new `test`, an `invariant`, an `assumption`, or a `manual check`, using `references/testing.md`. **Do not turn every desired behavior into a test.** Existing framework validation, types, stronger tests, and runtime measurements often make another test redundant.
- Write the plan page - read `references/visual-plan.md` in full, then create `tmp/plan.html`: a short summary, assumptions and invariants, the automated test tree, and manual checks. It holds only decided behavior, never open questions.
- Self-review - check `plan.html` for undecided behavior, placeholders, contradictions, scope drift, and missing sections.
- Oscar reviews the plan page - report the served URL and wait for approval before proceeding.
- Transition to implementation with `tmp/PLAN.md` - follow `references/writing-plans.md`. This file is for the agent and holds the implementation detail that the plan page leaves out.
  - start from the approved test tree and write those tests with the same nesting and names
  - Save it to `cwd/tmp/PLAN.md`. Once Oscar has approved the plan page, this file needs no second approval; execute it one group at a time, following Tests before code.
  - When executing a task: follow TDD (test red → Oscar's go-ahead → implement → test green → make fmt/check/test passing).
  - Bring down the local plan server the moment execution starts.

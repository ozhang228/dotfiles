# Behavior Contracts and Verification

Use this during brainstorm to define what must be true before deciding how each behavior should be verified. The result is a behavior contract, not automatically a test plan.

For the test-quality bar itself (tautological tests, vacuous assertions, brittle-to-refactor tests, and the rest), see `~/dotfiles/src/ai/rules/testing.md`. Its "Tests as documentation" guidance is why the `what`/`why` format below doubles as readable feature documentation without opening any code.

## Verification classes

- `test`: Write a new automated test because it uniquely exercises behavior worth pinning.
- `assumption`: Record something the design relies on that nothing enforces, such as how a person works or how accurate an input is. State what it is based on and what breaks if it is wrong. When being wrong would lose data or be hard to notice, enforce it or test it instead.
- `invariant`: Preserve the behavior in the design, but do not add a test. Use this when types, framework validation, existing coverage, or a stronger test already enforces it, or when the statement guides implementation without needing independent executable coverage.
- `manual check`: Verify through a running system, visual inspection, metrics, or another environment-dependent workflow that a unit test cannot represent honestly.

Classify before naming. Only `test` entries enter the TDD implementation plan.

## Format

Tests form a tree that matches the test file: groups become `describe` blocks (or a test class or module in Python) and each leaf becomes one test. Group by what the user is doing or looking at, at most three levels deep.

```
Shopping cart
  shipping cost
    is free from $50
      given: the cart holds one $50 lamp
      when:  checkout opens
      then:  shipping shows $0
      why:   the banner promises free shipping from $50
```

Every other entry uses this form:

```
verification: assumption | invariant | manual check
name: <short behavior label>
  what: <the exact scenario — inputs and the specific expected observable outcome>
  why: <why the behavior matters and why this verification class is sufficient>
```

`what` and `why` answer different questions. `what` commits to a concrete outcome, even for an invariant. `why` justifies both the behavior and its verification class. If an invariant cannot name what already covers it or why automation adds no value, reconsider whether it needs a test.

## Rules

- Write each behavior as a general rule, not a record of the current situation. See "Test the general behavior" in `rules/testing.md`.
- `given` lists only the values that decide the outcome. The written test uses random values for everything else, as described in `rules/testing.md`.
- Work that runs once, such as cleaning up old data, gets a `manual check`, not a lasting test. If the result must stay true, record that as an `invariant` and name what enforces it.
- One entry per behavior. If `why` reads "covers X and also Y", split it.
- Classify framework behavior, trivial getters, type-enforced wiring, and duplicate coverage as invariants or omit them. Do not create tests for them.
- A behavior can remain in the contract even when it should not become a test. This keeps design intent visible without manufacturing low-value coverage.
- Describe observable behavior — what the user sees, receives, or what the public API returns — not how the code achieves it.
- Don't test private functions. If a function is worth testing, make it public first.
- When the unit under test is a plain function, name happy-path tests after the function/mode under test, not the scenario. Prefer `test_normalize_roll` and `test_normalize_fly` over `test_normalize_roll_uses_per_product_ytes` and `test_normalize_fly_linear_term_structure_is_zero`. Composed scenario names overload one test with a claim ("this proves X uses Y") 

## Example

```
verification: assumption
name: every customer pays in US dollars
  what: prices are shown and charged without a currency choice
  why: the shop only ships within the US today; if that changes, totals would be wrong

verification: invariant
name: unknown configuration keys fail validation
  what: config parsing rejects unknown keys before application startup
  why: the shared strict Pydantic base already enforces this, so another app-level test would duplicate framework coverage
```

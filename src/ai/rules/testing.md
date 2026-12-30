---
applies_to: Writing or reviewing tests in any language
skip_if: The task does not add, change, or review tests
---

# Testing

Run the repository's build test recipe before reporting push readiness. A
targeted source type check can miss protocol mismatches and method assignments
in tests; include test-directory type checks when the build recipe requires them.

## Proportionate coverage

- Before adding a test, inspect the existing tests for the behavior being changed. Prefer extending an existing test's inputs and expected output when its contract already covers the change. For example, add a new rendered element to an existing rendering test rather than creating another rendering test. Add a separate test only for a distinct behavior or failure mode that would make the existing test unclear.
- For a narrow behavior change, default to one or two focused regression tests. Add another only for a distinct failure mode that existing tests cannot catch. When Oscar supplies a reference PR, use its test scope as the starting point.
- Prefer coverage through the public API used by the caller. Do not mirror detailed scenarios and field-by-field assertions across implementation and binding layers unless each layer exercises a distinct contract.
- Keep scenarios small: use representative inputs rather than every supported variant or a long chain of operations. Before finishing, remove duplicate assertions and setup that does not help catch the changed behavior.

## Tests as documentation

For most features, a test suite's secondary job is documentation: someone unfamiliar with the code should be able to learn what a function does and doesn't guarantee by reading test names and bodies alone, without opening the implementation. That means naming and structuring each test around one specific, observable behavior, and writing the assertion so the expected outcome is legible on its own (a pinned literal, not an expression the reader has to evaluate). If you can't tell what behavior broke from a failing test's name and body without reading the code under test, the test isn't pinning down behavior, it's just exercising code, rewrite it.

A test must make sense read top to bottom: every input that determines the asserted value (props, builder overrides, the current time, fixture fields) is set in the test body. Render-helper defaults, builder defaults, and `beforeEach` setup may only supply inputs the assertion doesn't depend on. If the expected literal mentions a value, the reader should see where that value came from without leaving the test.

Test the general behavior, not the situation that prompted it. Someone who never saw the bug report, the current data, or the conversation should understand why the test exists. Do not copy real records, names, dates, or row counts into a test, and do not name a test after an incident.

- Too specific: "Maria's March order of $53.20 ships free".
- General: "ships free from $50".

For a bug fix, find the rule that was broken and test that, using the simplest input that breaks it. If a test only makes sense for data that exists today, it is a one-time check, not a test. Checking names and assumptions against real data is still right; copying that data into the test is not.

Use random values for every input the assertion does not depend on, and literals only for the ones it does. The literals then show the reader what matters, and each run checks that nothing else does.

```ts
it("ships free from $50", () => {
  const cart = makeCart({ total: 50 }); // customer, item names, and address are random
  expect(shippingCost(cart)).toBe(0);
});
```

- Before finishing, reread every default in the render helpers and builders you wrote. A fixed default the assertion does not depend on, such as `title = "Orders"`, should be random.
- Put the random values in builder defaults, so a test passes only what matters. A test that passes by luck with a fixed default will then fail.
- Keep random values valid and realistic: any name, but not an empty one if the type forbids it. If a value could change the result, it is not irrelevant, so set it in the test. Boundaries and special cases get their own named tests with literals.
- When a rule covers a whole range, also draw the relevant input from that range if the expected result stays a known literal, such as any total from 50 up costing 0 to ship. Never compute the expected value with the logic under test.
- Keep the generators simple. The language's ordinary random function is enough, so do not build a seeded one. Use the repository's fake-data library if it has one; otherwise share small helpers for primitives only, such as `randomInt` and `randomString`, and add them if they are missing.
- Define random domain builders, such as `randomCart()`, in the test file that uses them. Do not create a separate file for one builder, even when a second test file needs it: repeat the small builder there. Move it out only into an existing shared test library, and keep the shared primitives free of domain objects.
- Treat a test that fails only sometimes as a real finding. Work out which value mattered, then fix the code or set that value in the test. Do not rerun until it passes.
- Use fixed values where output is compared as a whole, such as snapshots and screenshots.

Make each test's dependencies explicit at the call site. Create the subject, fakes, and test data by calling plain helper functions in the test body (`make_client()`, `renderButton(...)`), not by having the test framework inject them by parameter name or set them up in hidden hooks. Shared hooks and setup files are only for environment resets no assertion depends on, such as unmounting, restoring timers, or clearing registered mock handlers.

A setup helper returns the one thing it is named for, exactly as that thing's own factory built it. Do not wrap or spread it to bolt on recorders, fakes, or extra methods. Whatever belongs to the subject goes in its factory; whatever does not is created in the test body, passed in, and asserted on directly. A factory composing smaller ones is the intended use, not this smell: a checkout page object may build itself from the cart and address page objects.

```ts
// Avoid: the checkout did not come with getOrders
return { ...createCheckout(cart), getOrders: () => orders };

// Prefer
const placeOrder = vi.fn();
const checkout = renderCheckout({ placeOrder });
await checkout.submit();
expect(placeOrder).toHaveBeenCalledWith({ total: 50 });
```

Name test-helper methods that read something `getXyz`, in the language's own casing, and return the value itself rather than whether it exists: `getErrorMessage()` returning `"Card declined"`, not `hasError()` returning `true`. The assertion then also catches the wrong value being shown. Return the language's absent value when there is nothing to read, and keep `isXyz` for the state of something, such as `isOpen()`, never for whether it exists: assert that `getErrorMessage()` is absent rather than adding `isErrorVisible()`. Helpers only read and interact; the test decides what is correct.

Prefer realistic user interactions and their observable consequences. For UI behavior, use the testing library's user interaction helpers and assert the visible or behavioral side effect, rather than dispatching a synthetic event and inspecting an implementation detail such as `defaultPrevented`. Dispatch events directly only when the event itself is the public behavior and no user-visible consequence can express the contract.

Test the behavior a user experiences directly. Prefer accessible names, visible content, resulting actions, and rendered layout or styles over class names, DOM structure, component internals, or implementation markers. For visual-only behavior, use browser assertions when that infrastructure is warranted; otherwise leave it untested rather than infer it from markup. Keep unavoidable selectors inside the page object, and make them describe the user-facing element as closely as possible.

## Recurring bad-test patterns

These apply in any language. The failure is in the test's logic, not a language-specific idiom.

- **Trivial no-op test:** testing a function whose entire body is a stub (`raise NotImplementedError(...)`, `TODO`, a bare pass-through). There's no logic to verify, only the literal you just wrote. Delete the function or delete the test, don't write a test that re-asserts the stub.
- **Trivial-by-default test:** an argument passed into the constructor/helper under test happens to equal that helper's own default value, so the assertion holds whether or not the code path being tested is real. Caught example: a Python test called `_skew(rate_floor=0.026)` where the builder's own default `rate_floor` was already `0.026`. The assertion passed identically whether the property under test actually read `self.rate_floor` or returned a hardcoded `0.026` literal. Fix: pick an input value that differs from every default in the builder/fixture, so the assertion can only hold if the real wiring executed. If a value coincidentally matches a default, change it, don't accept the coincidence.
- **Tautological-by-construction test:** the "expected" value is derived by calling the same function (or its exact inverse) under test or copying its calculation, rather than an independently known number or reference. Round-trip tests (`f(g(x)) == x`) are the classic case. A consistent bug present in both directions (for example, a sign flip in both a forward and inverse conversion) cancels out and the round trip still passes. One codebase hit exactly this class of bug (an SD sign-convention error) and then reintroduced a round-trip-only test in the same file later. Fix: pin the intermediate value too, with a literal computed once and reviewed, in addition to, not instead of, the round-trip check.
- **Vacuous success-shape test:** asserting only that a call succeeded (`isinstance(result, Ok)`, `assert response.status == 200`, `np.isfinite(x)`, `assert result`, `assert len(result)`, `assert result is not None`) when the function has a real, computable expected value. Any wrong-but-successfully-shaped output satisfies these. Replace with the actual pinned value (`assert result == expected_value`) once you know what correct looks like. Reserve success/error-shape assertions for cases where no single correct value exists (for example, "this must error, but any error message is acceptable").
- **Unverified-assumption test name:** naming a test after an assumption about the system that was never checked against real data. Caught example: a test named `..._uses_libor_fixing_path` when the model's real `FundingIndex` was `USD-SOFR`, not LIBOR. Before finalizing a test name, check the real data (fixture, config, prod state) the test exercises to confirm the name's claim is actually true, not just plausible.
- **Unverified secondary input:** when a test isolates one input to prove behavior is independent of it (for example, "vol is normal regardless of beta"), the other inputs in the setup must be load-bearing, not decorative. Run the test with a default/simplified value for each supporting input and confirm it actually fails. If it still passes, that input isn't proving anything and should either be justified or removed. A "regardless of X" test with an unverified secondary input can pass by construction rather than by the invariant it claims to check.
- **Redundant test coverage:** two tests that would fail for the same reason test nothing extra. Merge their useful assertions into the better-named test and remove duplicate setup; keep separate tests only when they pin distinct contracts.
- **Brittle-to-refactor test:** asserting on implementation details (mock call counts, private/internal state, exact intermediate data structures) instead of observable output makes a test fail on a harmless refactor even though behavior didn't change. A test should only break when the public, observable contract changes, not when you rename a helper, reorder internal calls, or swap an internal data structure that isn't part of the return value.
- **Shared mock mutation:** don't mutate a mock response after passing it to a fake server or test harness. Build and register a new response for the next test phase so behavior doesn't depend on shared object identity or mutation timing.
- **Routing-only test:** don't test that a value was routed through a particular field, config object, dependency, or helper when the type system already proves the wiring and a happy-path test pins the resulting value. Put a distinctive input into the happy path and assert the public output instead. Keep a dedicated routing test only when routing itself is runtime behavior with independently observable branches that the happy path cannot distinguish.
- **Statically guaranteed behavior test:** trust the type system for correctly typed internal code. Don't test declared field or return types or manufacture impossible inputs with casts, `Any`, or monkeypatching merely to exercise defensive handling. Before adding an error-path test, identify a supported runtime input that can reach it. Test untrusted-input handling at the boundary that owns it.
- **Config-shape test:** don't add tests that only construct or parse typed configuration and assert that validation succeeds. Static type checking covers code-owned construction, while the application startup path covers deployed serialized config. Add a config test only for custom validation or transformation logic with behavior beyond the declared types.
- **Upstream-contract test:** don't retest library or framework invariants, such as Pydantic rejecting missing required fields, wrong types, or invalid discriminator values. Avoid construction or round-trip checks that merely prove an upstream model behaves as documented. Test our custom validators, transformations, and handling of upstream results or errors. Keep dependency regression tests only when they exercise a concrete integration failure affecting our consumer's observable behavior.
- **Implicit live dependency:** trace constructors and `load()` calls before using them in unit tests. A loader that fetches credentials or queries a production database by default must be stubbed in unit tests; verify the real path separately with a read-only check.
- **Untestable-by-construction test:** before trusting a test, check whether it can actually fail given the available stubs/fixtures. If a stub returns identical data across the branches a test is meant to distinguish, any assertion comparing them is trivially green regardless of whether the code under test is correct. A test that cannot fail is worse than no test, it looks like coverage without being any.

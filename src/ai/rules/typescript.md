---
applies_to: TypeScript and React projects (*.ts, *.tsx)
skip_if: Working in Python, C++, or any non-TypeScript/JavaScript language
---

# TypeScript

- Prefer `type` over `interface`.
- No anonymous functions at module level.
- Avoid IIFEs. Prefer a named function or direct initialization so the control flow is explicit.
- Functions with two or more parameters of the same type must take a single options object instead, so a call cannot swap them silently: `randomInt({ inclusiveMin: 1, inclusiveMax: 6 })`, not `randomInt(1, 6)`.
- No default exports.
- Prefer pure, framework-agnostic functions over hooks.
- Destructure props in React component signatures.
- Self-close React components that have no children.
- Prefer `undefined` over `null`. Convert `null` from browser/library APIs to `undefined` at the boundary.
- Prefer default parameter values over nullish coalescing (`??`) when possible.
- Never use type assertions (`as`, `var!`). Maintain type safety. 
- Always annotate caught errors as `unknown` and assert them through a type-guard helper before using them.
- Be intentional with optional properties:
  - `{ lines?: ConstructedLine[] }` — the key may be omitted.
  - `{ lines: ConstructedLine[] | undefined }` — the key must exist, but may be `undefined`.

## React State

- Don't sync state with `useEffect`. If a child's state change needs to affect a sibling or parent, hoist the state up to their common ancestor.
- Reserve `useEffect` for synchronizing with something truly external (a subscription, a DOM API, a non-React library) 
- Don't call `setState` inside a loop. Compute the final value first, then call `setState` once
- If you notice a single user action driving more than two or three state variables through a chain of effects and handlers, that's a sign the state is split across too many places, look for a way to collapse it into fewer, more directly-derived pieces of state 

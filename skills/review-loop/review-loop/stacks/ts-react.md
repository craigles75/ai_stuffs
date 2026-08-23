# Stack supplement: TypeScript / React (+ Next.js)

Layer these idiom-specific checks on top of the base review. Apply the ones
relevant to the diff; don't force items the code doesn't touch.

## Code review
- **Type safety:** no unjustified `any` or `as` casts; prefer discriminated
  unions and exhaustive `switch` (a `default: assertNever(x)` that fails to
  compile when a variant is added); narrow instead of widening; `unknown` over
  `any` at boundaries.
- **Hooks correctness:** dependency arrays complete and honest; no stale
  closures over state/props; effects clean up (timers, subscriptions,
  listeners, `AbortController`); refs not read during render; no conditional
  hooks. Stable list `key`s (not array index when items reorder).
- **Re-renders & memo:** memoize (`useMemo`/`useCallback`/`React.memo`) only
  where a real render cost or referential-identity dependency warrants it —
  flag both missing memo on hot paths *and* pointless memo that adds noise.
- **Next.js boundaries:** server vs client components correct (`'use client'`
  only where needed); no server-only secrets imported into client code; data
  serialized across the boundary is minimal and JSON-safe; `use`/async
  components and caching (`fetch` cache, `revalidate`) used correctly.
- **State:** derived state not duplicated in `useState`; effects not used where
  a render-time computation would do.

## Security
- **XSS:** `dangerouslySetInnerHTML` only with sanitized input; no unescaped
  user data in HTML sinks; URL/`href` values validated (no `javascript:`).
- **Client exposure:** no secrets in the client bundle; `NEXT_PUBLIC_*` vars and
  serialized props carry nothing sensitive; error objects not leaked to the
  client.
- **Prototype pollution:** object-merge/`assign` over untrusted keys guarded.
- **Redirects & CSP:** no open redirects from user-controlled routes; CSP/headers
  intact where the project sets them.
- **Deps:** new npm packages checked for known CVEs and reasonable scope.

## Testing
- React Testing Library asserting **behavior**, not implementation detail or
  snapshots-only. No unresolved `act()` warnings. A regression test must fail
  against the bug it guards.

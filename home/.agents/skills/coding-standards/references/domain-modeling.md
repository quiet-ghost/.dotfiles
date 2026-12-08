# Domain Modeling

Make illegal states unrepresentable where practical. Put domain rules in the module that owns the concept, not in scattered callers.

## Rules

- Prefer discriminated unions for finite states, lifecycle phases, and mutually exclusive shapes.
- Prefer domain-specific values over strings, booleans, nullable bags, and loose option objects.
- Use smart constructors or parsers for values with invariants.
- Keep optionality meaningful: absent, unknown, unavailable, and intentionally empty are different states.
- Avoid `Partial<T>` as operation input unless the operation truly accepts any subset.
- Avoid boolean flag combinations when variants communicate intent better.
- Make state transitions explicit functions with typed inputs and failures.
- Persist canonical state, not caller convenience shapes.
- Store each fact once and derive everything else.

## Strong Defaults

- Name domain operations by the domain transition: `activate`, `expire`, `recordPayment`, not generic `update` when rules exist.
- Keep parsing and constructors near the primary domain type.
- In TypeScript, prefer the namespaced module pattern when the repo permits it: `export type UserId = ...` plus `export const UserId = { parse, unsafeFromTrusted }`.

## Store or Derive

Test: if the inputs change later, should this value change too? Yes: compute it. No: it is a historical fact, so store it. A private, rebuildable cache is fine.

```ts
// Before: total is a second copy of items, free to disagree
type Cart = { readonly items: readonly Item[]; readonly total: number };

// After: derived on demand; the receipt freezes what was actually charged
type Cart = { readonly items: readonly Item[] };
const total = (cart: Cart): number => cart.items.reduce((sum, item) => sum + item.price * item.qty, 0);
type Receipt = { readonly items: readonly Item[]; readonly paid: number };
```

## Review Checks

- Can invalid state be constructed from changed code?
- Is a stored field a second copy of something derivable from other state?
- Are invariants repeated across callers?
- Does a persistence/API DTO leak inward where a domain value should exist?
- Is a boolean or nullable field hiding several cases?
- Does test data bypass constructors/parsers and create impossible states?

# Designing Modules

Design deep modules: cohesive behavior behind low-burden interfaces at intentional seams. A module earns its keep when deleting it would push meaningful complexity into callers.

## Rules

- A module owns one cohesive capability, concept, or policy.
- Interfaces should let callers say what they want, not orchestrate incidental steps.
- Dependency-bearing modules accept dependencies explicitly through intentional seams.
- Domain logic and pure decisions live in the functional core.
- Entrypoints translate protocols; shared business policy belongs in domain or service modules.
- External adapter modules translate framework, persistence, network, SDK, runtime, time, randomness, and telemetry boundaries.
- Avoid pass-through wrappers and future-flexibility interfaces.
- Keep independent axes independent in the call shape.
- Choose the write shape by who owns the state and what governs the change.

## Call Shape

Complecting shows up as a sibling function per combination, two concerns braided into one flag, or a positional boolean tail. Prefer one explicit, regular call shape with a named argument per axis over convenience wrappers.

```ts
// Before: a sibling per combination, then a boolean tail for the rest
exportUsersCsv();
exportOrdersCsv();
exportData("orders", true, false);

// After: one named argument per axis
exportData({ table: "orders", format: "csv", gzip: true });
```

## Write Shape

- Domain rules govern the change: a named transition such as `activate` or `recordPayment` (see [domain-modeling.md](./domain-modeling.md)).
- One owner holds the full state and no transition rule applies: set the whole value. Retries are safe and half-applied states cannot exist.
- Several concurrent writers each contribute (counters, spend, logs): send idempotent deltas or events (see [workflows-transactions-and-idempotency.md](./workflows-transactions-and-idempotency.md)). A whole-value set would erase another writer.

```ts
// Before: a retry inserts twice; a crash between the calls leaves half a change
await layout.insert(dashboard, 1, chart);
await layout.remove(dashboard, 3);

// After, single owner: set the whole value
await layout.set(dashboard, [header, chart, table]);

// After, concurrent writers: an event deduplicated by id
await spend.record({ id: chargeId, account, cents: 500 });
```

## Dependency Defaults

- Outside Effect, prefer constructor injection for dependency-bearing modules.
- Inside Effect, use Services/Tags/Layers instead of dependency bags.
- Depend on the narrow behavior the service consumes, not a mega-repository.
- Add or extend adapters only after auditing existing local modules.

## Seam Test

One production adapter plus one test fake, or two real production adapters, usually makes a seam real. One hypothetical interface is often accidental.

## Review Checks

- Does deleting the module remove complexity instead of relocating it?
- Do callers need to know raw DTOs, framework types, or operation order?
- Is there a sibling function per combination, or a boolean tail, where one named argument per axis would do?
- Can a retry or a crash between calls leave half-applied state that a whole-value set would rule out?
- Are time/randomness/IDs hidden in service logic?
- Are tests forcing internals public?
- Is domain policy living in `utils.ts`, handlers, or adapters?

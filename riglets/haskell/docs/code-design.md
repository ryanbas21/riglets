# Haskell Code Design

Use these guidelines when writing, reviewing, or refactoring Haskell code; adding domain types; introducing internal seams around wire types; or consolidating repeated logic in Haskell applications, libraries, sync pipelines, or backtests.

## Quick start

1. Prefer small, green, behavior-preserving refactors.
2. Extract duplication before adding abstraction.
3. Add typed wrappers at internal seams, not storage/API boundaries first.
4. Keep modules navigable: domain types, combinators, orchestration, adapters.
5. Rebuild after each meaningful step.

## Algebra-driven design

For feature-building, request-building, or other orchestration-heavy Haskell:

1. **Find the algebraic core first.** Extract the smallest pure operation that captures repeated behavior: side-aware mapping, attempted/landed percentages, diff computations, or fallback selection.
2. **Hide noisy record plumbing behind internal seam types.** Keep external DTOs and JSON/wire contracts stable. Introduce small internal bundle/input records for construction and composition.
3. **Use deep modules with small public surfaces.** Split large orchestration files into narrower internals; keep a facade module when callers should remain stable.
4. **Prefer lawful combinators over ad hoc updates.** If multiple patches compose, give them `Semigroup`/`Monoid` structure when appropriate. Centralize field-setting helpers instead of repeating mirrored updates.
5. **Write law-style tests** for identity, associativity, antisymmetry, fallback behavior, and invariants preserved by composition.

## Default refactor order

1. **Structural patterns:** replace mirrored `A/B`, `red/blue`, or `landed/attempted` shapes with shared structures such as `BoutSide` or `Attempted a`.
2. **Combinators:** extract repeated pure logic into shared modules (metrics, rendering helpers, request builders, normalization helpers).
3. **Typed wrappers:** introduce types such as `Percentage`, `Seconds`, or `PositiveInt`; keep DB/JSON/wire types stable and convert at boundaries.
4. **Monad-transformer seams:** add `ReaderT`/`ExceptT` only where dependency plumbing or error flow is already noisy. Prefer thin seams over whole-program rewrites.
5. **DSLs:** only after repeated orchestration steps are obvious and stable.

## Module boundaries

Prefer:

- `UFC.Domain.*` — small types and invariants
- `UFC.Analytics.*` — pure feature/math/report combinators
- `UFC.Sync.*` — orchestration and normalization
- `UFC.Sync.Adapter.*` — source-specific parsing
- `UFC.DB.*` — persistence boundaries

If a file mixes parsing, math, rendering, and IO, split pure pieces out first.

## Boundary rule

Prefer rich internal types, plain external representations, and explicit conversion at boundaries. Examples include `Percentage` to `Double`, `Seconds` to `Int`, typed source IDs to `Text`, and internal request/feature bundles to external worker DTOs. Keep API/worker contracts stable while improving internal construction.

## Safety checklist

- [ ] Behavior unchanged unless requested.
- [ ] Build passes.
- [ ] Tests updated if constructor/field shapes changed.
- [ ] Duplication reduced, not merely moved.
- [ ] New module name reflects one responsibility.
- [ ] Abstractions are used at least twice or clearly define an invariant.

Prefer total helpers, constructors that make invalid states harder, pure functions extracted from IO-heavy code, one seam at a time, and facade modules when splitting internals. When introducing composition, add at least one law-style test. If uncertain, choose the more boring refactor.

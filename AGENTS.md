## Engineering Principles

- Do not preserve backward compatibility unless explicitly required.
- Replace obsolete implementations instead of adding compatibility layers, shims, or legacy fallbacks.
- Prefer a single canonical implementation over parallel code paths.
- Update callers and tests directly when changing internal interfaces.
- Fail fast rather than silently falling back.
- Do not introduce speculative abstractions or configuration.
- Prefer the simplest implementation that satisfies the current requirements.
- Ask before breaking public APIs or persisted data contracts.
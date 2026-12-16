# Code checks

Review the diff. Read callers, tests, and the surrounding code when a finding depends on them; do not audit code the diff does not touch.

## Security

- SQL injection, XSS, CSRF
- Authentication and authorization flaws
- Secrets or credentials in code
- Insecure deserialization
- Path traversal
- SSRF

## Performance

- N+1 queries
- Unnecessary memory allocations
- Algorithmic complexity (O(n²) in hot paths)
- Missing database indexes
- Unbounded queries or loops
- Resource leaks

## Correctness

- Edge cases (empty input, null, overflow)
- Race conditions and concurrency issues
- Error handling and propagation
- Off-by-one errors
- Type safety
- Related updates that can leave state half-applied when one of them fails

## Simplicity

Code the change does not need, for example options nobody asked for, handling for a case that cannot happen, an abstraction with one user, or code that an existing helper already does. A retry around a network call stays, because the call can fail; a try/catch around a pure function that cannot throw goes. For each finding, name what to delete and confirm that no behavior the request or a caller relies on goes with it.

## Structure

Judge whether the diff leaves the code it touches as easy to follow as before. Working code that makes its surroundings harder to follow is a request-changes finding, not a nit. Each finding names the better shape; "could be cleaner" alone is not a finding.

- A special case added into an existing flow: a new condition, flag, or nullable mode in a function that served other cases. Propose a home of its own, such as a separate function, a model of the cases, or the module that owns the concept.
- A refactor that moves complexity without removing any: the reader holds as many concepts as before.
- Logic in the wrong layer: feature code in a shared module, or an internal detail that leaks through an API.
- A type that hides the real contract: casts, `any`, needless optional fields, or a silent fallback around a case the code does not understand.

When a different shape of the change would make several of these branches unnecessary, report it as one finding about the code the diff touches. A redesign of other code goes under "Also found".

## Maintainability

- Naming clarity
- Single responsibility
- Duplication
- Test coverage
- Documentation for non-obvious logic

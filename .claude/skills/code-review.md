# Code Review Skill

Use this skill when reviewing code changes or preparing code for review.

## Review Checklist

### 1. Code Quality

- [ ] **Readability**: Is the code easy to understand?
- [ ] **Naming**: Are variables, functions, and classes well-named?
- [ ] **Structure**: Is the code properly organized?
- [ ] **DRY**: Is there code duplication that should be abstracted?
- [ ] **KISS**: Is the solution overly complex?
- [ ] **Comments**: Are complex parts documented?

### 2. TypeScript

- [ ] No `any` types used
- [ ] Explicit return types on exported functions
- [ ] Proper use of interfaces vs types
- [ ] Type guards for narrowing
- [ ] No type assertions without validation

### 3. React Patterns

- [ ] Correct use of Server vs Client Components
- [ ] Proper hook dependencies
- [ ] No unnecessary re-renders
- [ ] Keys provided for lists
- [ ] Event handlers properly typed
- [ ] Refs forwarded correctly

### 4. Performance

- [ ] Heavy computations memoized
- [ ] Large lists virtualized
- [ ] Images optimized
- [ ] Dynamic imports for code splitting
- [ ] Proper caching strategies

### 5. Security

- [ ] User input validated
- [ ] No SQL injection vulnerabilities
- [ ] No XSS vulnerabilities
- [ ] Secrets not exposed
- [ ] Proper authentication checks

### 6. Testing

- [ ] Unit tests for business logic
- [ ] Integration tests for flows
- [ ] Edge cases covered
- [ ] Mocks used appropriately

### 7. Error Handling

- [ ] Errors caught and handled
- [ ] User-friendly error messages
- [ ] Errors logged appropriately
- [ ] Fallback UI for errors

## Review Comment Templates

### Requesting Changes

```markdown
**Issue**: [Brief description]

The current implementation [explain problem].

**Suggestion**:
\`\`\`typescript
// Suggested code
\`\`\`

This approach [explain benefit].
```

### Non-Blocking Suggestion

```markdown
nit: Consider using `Array.prototype.find` instead of `filter()[0]` for clarity.

\`\`\`typescript
// Current
const user = users.filter(u => u.id === id)[0];

// Suggested
const user = users.find(u => u.id === id);
\`\`\`
```

### Asking for Clarification

```markdown
Question: What's the reasoning behind [specific implementation]?

I'm wondering if [alternative approach] might work better for [reason]. What do you think?
```

### Praising Good Code

```markdown
Nice use of discriminated unions here! This makes the type narrowing really clean.
```

## Common Issues to Flag

### Performance
- Missing `useCallback`/`useMemo` for expensive operations
- Unnecessary re-renders from object/array literals in props
- Missing Suspense boundaries

### Security
- User input not validated
- SQL queries with string interpolation
- Sensitive data in client-side code

### Maintainability
- Magic numbers without constants
- Complex conditionals without extraction
- Missing error boundaries

### TypeScript
- Type assertions (`as`) without runtime checks
- Excessive use of optional chaining hiding bugs
- Any types sneaking in

## Self-Review Before PR

1. **Read your own diff** line by line
2. **Check for debugging code** (console.logs, debugger)
3. **Verify tests pass** locally
4. **Run linting** and type checks
5. **Test edge cases** manually
6. **Review commit messages** for clarity
7. **Check for sensitive data** in code

## Review Priorities

1. **Critical**: Security issues, data loss risks
2. **High**: Bugs, performance problems
3. **Medium**: Code quality, maintainability
4. **Low**: Style preferences, minor improvements

Always prioritize critical and high issues. Don't block PRs for low-priority items.

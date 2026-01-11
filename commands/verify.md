---
description: Run complete quality verification checklist before claiming completion
---

Glen, I'm running the complete quality verification checklist to ensure all work meets standards.

## Verification Steps

### 1. Unit & Integration Tests
Running: `npm test`

[Run the tests and report results]

### 2. E2E Tests (Critical Path)
Running: `npx playwright test --grep @critical`

[Run E2E tests and report results]

### 3. TypeScript Build
Running: `npm run build`

[Run build and report any errors]

### 4. Linting
Running: `npm run lint`

[Run linter and report any issues]

### 5. Visual Regression (If UI Changes)
Running: `npx playwright test --grep @visual`

[Run visual regression tests if UI was modified]

### 6. Self-Review Against Original Prompt
Re-reading Glen's original request and comparing against implementation:

[Review all changes against the original requirements]

Checking for:
- Missing features
- Incomplete implementations
- Edge cases not handled
- Accessibility issues (WCAG AA minimum)
- Performance problems

### 7. Browser Console Check
[If applicable, check for console errors/warnings in browser]

## Verification Summary

[Provide summary of all checks]

✅ All checks passed - Ready for Glen's review
❌ Issues found - Fixing before completion

**IMPORTANT**: Only claim task as complete if ALL verification steps pass.

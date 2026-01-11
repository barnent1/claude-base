---
description: Run tests for areas affected by recent changes
---

Glen, I'm identifying affected areas based on recent changes and running relevant tests.

## Step 1: Analyze Changed Files

Running: `git diff --name-only`

[List all changed files]

## Step 2: Identify Affected Features

Based on changed files, the affected features are:

[Analyze file paths to determine features - e.g.:]
- Authentication (`/app/auth/`, `/lib/db/queries/users.ts`)
- Checkout (`/app/checkout/`, `/components/cart/`)
- Admin Panel (`/app/admin/`)
- UI Components (`/components/ui/`)

## Step 3: Run Relevant Test Suites

### Authentication Changes Detected
Running: `npx playwright test --grep @auth`

[Run tests and report results]

### Checkout/Payment Changes Detected
Running: `npx playwright test --grep "@checkout|@payment|@cart"`

[Run tests and report results]

### Admin Changes Detected
Running: `npx playwright test --grep @admin`

[Run tests and report results]

### UI Component Changes Detected
Running: `npx playwright test --grep @visual`

[Run visual regression tests and report results]

### Database Schema Changes Detected
Running: `npm test` (to catch integration test failures)

[Run unit/integration tests and report results]

## Step 4: Critical Path Verification

Always run critical path tests regardless of changes:
Running: `npx playwright test --grep @critical`

[Run critical tests and report results]

## Test Summary

**Tests Run:**
- [List all test suites executed]

**Results:**
- ✅ All tests passed
- ❌ Failures detected (details below)

**Failed Tests:**
[If any tests failed, list them with error messages]

**Next Steps:**
[If tests failed, describe fixes needed]

**IMPORTANT**: All affected tests must pass before claiming completion.

# Fix Linting Issues

Analyze and fix ESLint and TypeScript errors in the codebase.

## Instructions

1. **Run linting to identify issues**:
   ```bash
   npm run lint 2>&1
   npm run type-check 2>&1
   ```

2. **Auto-fix what's possible**:
   ```bash
   npm run lint:fix
   npm run format
   ```

3. **For remaining issues, fix them following these patterns**:

### Common ESLint Fixes

#### `@typescript-eslint/no-explicit-any`
```typescript
// Before
function process(data: any) { }

// After - use unknown and narrow
function process(data: unknown): void {
  if (isValidData(data)) {
    // Now data is typed
  }
}

// Or use proper generic
function process<T extends Record<string, unknown>>(data: T): T {
  return data;
}
```

#### `@typescript-eslint/no-unused-vars`
```typescript
// Before
const { unused, used } = object;

// After - prefix with underscore
const { unused: _unused, used } = object;

// Or destructure only what's needed
const { used } = object;
```

#### `react-hooks/exhaustive-deps`
```typescript
// Before
useEffect(() => {
  fetchData(userId);
}, []); // Missing userId

// After
useEffect(() => {
  fetchData(userId);
}, [userId]);

// Or use useCallback for stable references
const fetchUserData = useCallback(() => {
  fetchData(userId);
}, [userId]);

useEffect(() => {
  fetchUserData();
}, [fetchUserData]);
```

#### `@typescript-eslint/no-floating-promises`
```typescript
// Before
async function handleClick() {
  doAsyncThing(); // Unhandled promise
}

// After - await or void
async function handleClick(): Promise<void> {
  await doAsyncThing();
}

// Or explicitly ignore
function handleClick(): void {
  void doAsyncThing();
}
```

#### Import order issues
```typescript
// Before (incorrect order)
import { Button } from '@/components/ui/button';
import React from 'react';
import { z } from 'zod';
import type { User } from '@/types';

// After (correct order)
// 1. React/built-in
import React from 'react';

// 2. External packages
import { z } from 'zod';

// 3. Internal imports
import { Button } from '@/components/ui/button';

// 4. Type imports
import type { User } from '@/types';
```

### Common TypeScript Fixes

#### Missing return type
```typescript
// Before
function getUser(id: string) {
  return db.user.findUnique({ where: { id } });
}

// After
function getUser(id: string): Promise<User | null> {
  return db.user.findUnique({ where: { id } });
}
```

#### Type assertion issues
```typescript
// Before - unsafe assertion
const user = data as User;

// After - validate first
const user = userSchema.parse(data);
// or use type guard
if (isUser(data)) {
  const user = data;
}
```

#### Implicit any in callbacks
```typescript
// Before
items.map(item => item.name);

// After
items.map((item: Item) => item.name);
// or ensure items is typed
const items: Item[] = [];
items.map(item => item.name); // item is inferred
```

4. **Verify fixes**:
   ```bash
   npm run lint
   npm run type-check
   npm run test
   ```

5. **Commit the fixes**:
   ```bash
   git add .
   git commit -m "fix: resolve linting and type errors"
   ```

## Batch Fix Patterns

For multiple similar issues, use search and replace carefully:

```bash
# Find all console.log statements
grep -rn "console.log" src/

# Find all any types
grep -rn ": any" src/
```

## Suppressing Rules (Use Sparingly)

```typescript
// Disable for single line
// eslint-disable-next-line @typescript-eslint/no-explicit-any
const legacy: any = oldApi();

// Disable for block
/* eslint-disable @typescript-eslint/no-explicit-any */
// ... legacy code ...
/* eslint-enable @typescript-eslint/no-explicit-any */

// TypeScript ignore (avoid if possible)
// @ts-expect-error - Legacy API returns unknown shape
const data = legacyCall();
```

## Example Usage

User: /fix-lint after adding new code
User: /fix-lint focus on TypeScript errors
User: /fix-lint in src/components folder

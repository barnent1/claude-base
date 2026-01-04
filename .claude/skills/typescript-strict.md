# Strict TypeScript Skill

Use this skill when working with TypeScript in strict mode.

## Strict Mode Principles

All code must satisfy these compiler options:
- `strict: true`
- `noUncheckedIndexedAccess: true`
- `noImplicitReturns: true`
- `exactOptionalPropertyTypes: true`

## Type Patterns

### Never Use Any

```typescript
// NEVER
function process(data: any) { }

// ALWAYS
function process(data: unknown): void {
  if (isValidType(data)) {
    // data is now typed
  }
}

// Or with generics
function process<T extends Record<string, unknown>>(data: T): T {
  return data;
}
```

### Explicit Return Types

```typescript
// ALWAYS explicit for exports
export function getUser(id: string): Promise<User | null> {
  return db.user.findUnique({ where: { id } });
}

// Arrow functions too
export const formatDate = (date: Date): string => {
  return date.toISOString();
};
```

### Type vs Interface

```typescript
// Interface for object shapes (extendable)
interface User {
  id: string;
  name: string;
}

interface AdminUser extends User {
  permissions: string[];
}

// Type for unions, intersections, utilities
type Status = 'active' | 'inactive' | 'pending';
type UserWithPosts = User & { posts: Post[] };
type PartialUser = Partial<User>;
```

### Discriminated Unions

```typescript
type Result<T> =
  | { success: true; data: T }
  | { success: false; error: Error };

function handleResult<T>(result: Result<T>): void {
  if (result.success) {
    console.log(result.data); // T
  } else {
    console.error(result.error); // Error
  }
}
```

### Type Guards

```typescript
// Custom type guard
function isUser(value: unknown): value is User {
  return (
    typeof value === 'object' &&
    value !== null &&
    'id' in value &&
    'name' in value
  );
}

// Usage
function process(data: unknown): User | null {
  if (isUser(data)) {
    return data; // typed as User
  }
  return null;
}
```

### Generic Constraints

```typescript
// With constraints
function merge<T extends object, U extends object>(a: T, b: U): T & U {
  return { ...a, ...b };
}

// With default
function createStore<T extends object = Record<string, unknown>>(
  initial: T
): Store<T> {
  // ...
}
```

### Const Assertions

```typescript
// Literal types preserved
const config = {
  endpoint: '/api',
  timeout: 5000,
} as const;
// type: { readonly endpoint: "/api"; readonly timeout: 5000; }

// Satisfies for validation + literal preservation
const routes = {
  home: '/',
  about: '/about',
} satisfies Record<string, string>;
```

### Utility Types

```typescript
// Pick specific properties
type UserPreview = Pick<User, 'id' | 'name'>;

// Omit properties
type CreateUserInput = Omit<User, 'id' | 'createdAt'>;

// Make all optional
type PartialUser = Partial<User>;

// Make all required
type RequiredUser = Required<User>;

// Extract from union
type ActiveStatus = Extract<Status, 'active' | 'pending'>;

// Record for objects
type UserMap = Record<string, User>;
```

## Zod Integration

```typescript
// Define schema, infer type
const userSchema = z.object({
  id: z.string().uuid(),
  email: z.string().email(),
  name: z.string().min(1),
});

type User = z.infer<typeof userSchema>;

// Validate at runtime
function processUser(data: unknown): User {
  return userSchema.parse(data);
}
```

## Error Patterns

```typescript
// Custom error types
class ValidationError extends Error {
  constructor(
    message: string,
    public readonly field: string
  ) {
    super(message);
    this.name = 'ValidationError';
  }
}

// Result type for operations
type Result<T, E = Error> =
  | { ok: true; value: T }
  | { ok: false; error: E };

function divide(a: number, b: number): Result<number, string> {
  if (b === 0) {
    return { ok: false, error: 'Division by zero' };
  }
  return { ok: true, value: a / b };
}
```

## Type Debugging

```typescript
// Reveal type in editor
type Debug<T> = { [K in keyof T]: T[K] };

// Force type error with description
type Assert<T, Expected> = T extends Expected ? T : never;

// Check type equality
type Equals<X, Y> =
  (<T>() => T extends X ? 1 : 2) extends
  (<T>() => T extends Y ? 1 : 2) ? true : false;
```

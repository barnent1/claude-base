# TypeScript Strict Rules

## Type Safety

- ALWAYS use strict TypeScript - never disable strict mode
- NEVER use `any` type - use `unknown` for truly unknown types, then narrow
- ALWAYS provide explicit return types for functions
- Use `as const` for literal types and readonly arrays
- Prefer `interface` for object shapes, `type` for unions/intersections

## Type Patterns

```typescript
// DO: Explicit return types
function getUser(id: string): Promise<User | null> {
  return db.user.findUnique({ where: { id } });
}

// DO: Use satisfies for type checking while preserving literal types
const config = {
  theme: 'dark',
  version: 1,
} satisfies Config;

// DO: Use Zod for runtime validation with inferred types
const schema = z.object({ name: z.string() });
type Schema = z.infer<typeof schema>;

// DON'T: Use any
function process(data: any) { } // BAD

// DO: Use unknown and narrow
function process(data: unknown): void {
  if (isValidData(data)) {
    // data is now typed
  }
}
```

## Generics

- Use descriptive generic names (`TUser`, `TResponse`, not just `T`)
- Provide constraints when possible
- Document complex generic patterns

```typescript
// Good generic pattern
async function fetchData<TData extends Record<string, unknown>>(
  url: string,
  schema: z.ZodSchema<TData>
): Promise<TData> {
  const response = await fetch(url);
  const json = await response.json();
  return schema.parse(json);
}
```

## Null Safety

- Use optional chaining (`?.`) appropriately
- Use nullish coalescing (`??`) instead of `||` for defaults
- Handle null/undefined explicitly in function signatures

## Imports

- Use path aliases (`@/components`, `@/lib`)
- Group imports: external, internal, relative, types
- Use type-only imports when importing only types

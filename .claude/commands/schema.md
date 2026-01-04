# Create Zod Schema

Create a new Zod validation schema with TypeScript types.

## Instructions

When creating a schema, follow these steps:

1. **Create the schema file** in `src/lib/validations/${resource}.ts`:

```typescript
// src/lib/validations/${resource}.ts
import { z } from 'zod';

// =============================================================================
// Base Schemas (reusable building blocks)
// =============================================================================

/** Email validation with trimming and lowercase */
export const emailSchema = z
  .string()
  .email('Please enter a valid email address')
  .toLowerCase()
  .trim();

/** Password with strength requirements */
export const passwordSchema = z
  .string()
  .min(8, 'Password must be at least 8 characters')
  .regex(/[A-Z]/, 'Password must contain at least one uppercase letter')
  .regex(/[a-z]/, 'Password must contain at least one lowercase letter')
  .regex(/[0-9]/, 'Password must contain at least one number')
  .regex(/[^A-Za-z0-9]/, 'Password must contain at least one special character');

/** Non-empty string with trimming */
export const requiredString = z.string().min(1, 'This field is required').trim();

/** Optional string that converts empty to undefined */
export const optionalString = z
  .string()
  .trim()
  .transform((val) => (val === '' ? undefined : val))
  .optional();

// =============================================================================
// Entity Schemas
// =============================================================================

/** Full ${Resource} entity as stored in database */
export const ${resource}Schema = z.object({
  id: z.string().uuid(),
  // Add entity fields
  name: requiredString.max(100, 'Name must be less than 100 characters'),
  email: emailSchema,
  status: z.enum(['active', 'inactive', 'pending']),
  metadata: z.record(z.unknown()).optional(),
  createdAt: z.coerce.date(),
  updatedAt: z.coerce.date(),
});

/** ${Resource} for API responses (may exclude sensitive fields) */
export const ${resource}ResponseSchema = ${resource}Schema.omit({
  // Omit sensitive fields if any
});

// =============================================================================
// Form Schemas
// =============================================================================

/** Schema for creating a new ${Resource} */
export const create${Resource}Schema = ${resource}Schema.omit({
  id: true,
  createdAt: true,
  updatedAt: true,
});

/** Schema for updating an existing ${Resource} */
export const update${Resource}Schema = create${Resource}Schema.partial();

/** Schema for ${Resource} filters/search */
export const ${resource}FiltersSchema = z.object({
  search: optionalString,
  status: z.enum(['active', 'inactive', 'pending']).optional(),
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().positive().max(100).default(10),
  sortBy: z.enum(['name', 'createdAt', 'updatedAt']).default('createdAt'),
  sortOrder: z.enum(['asc', 'desc']).default('desc'),
});

// =============================================================================
// Inferred Types
// =============================================================================

export type ${Resource} = z.infer<typeof ${resource}Schema>;
export type ${Resource}Response = z.infer<typeof ${resource}ResponseSchema>;
export type Create${Resource}Input = z.infer<typeof create${Resource}Schema>;
export type Update${Resource}Input = z.infer<typeof update${Resource}Schema>;
export type ${Resource}Filters = z.infer<typeof ${resource}FiltersSchema>;
```

2. **Add to barrel export**:

```typescript
// src/lib/validations/index.ts
export * from './${resource}';
```

3. **Usage examples**:

### In API Routes

```typescript
// app/api/${resource}/route.ts
import { create${Resource}Schema } from '@/lib/validations/${resource}';

export async function POST(request: Request) {
  const body = await request.json();
  const validatedData = create${Resource}Schema.parse(body);
  // validatedData is typed as Create${Resource}Input
}
```

### In Forms with React Hook Form

```typescript
// components/forms/${resource}-form.tsx
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { create${Resource}Schema, type Create${Resource}Input } from '@/lib/validations/${resource}';

export function ${Resource}Form() {
  const form = useForm<Create${Resource}Input>({
    resolver: zodResolver(create${Resource}Schema),
    defaultValues: {
      name: '',
      email: '',
      status: 'pending',
    },
  });

  // form.handleSubmit provides typed, validated data
}
```

### Safe Parsing

```typescript
// When you want to handle errors without throwing
const result = create${Resource}Schema.safeParse(data);

if (result.success) {
  // result.data is typed
  console.log(result.data);
} else {
  // result.error contains ZodError
  console.error(result.error.flatten());
}
```

## Advanced Patterns

### Discriminated Unions

```typescript
const paymentMethodSchema = z.discriminatedUnion('type', [
  z.object({
    type: z.literal('card'),
    cardNumber: z.string().regex(/^\d{16}$/),
    expiryDate: z.string().regex(/^\d{2}\/\d{2}$/),
    cvv: z.string().regex(/^\d{3,4}$/),
  }),
  z.object({
    type: z.literal('bank'),
    accountNumber: z.string(),
    routingNumber: z.string(),
  }),
  z.object({
    type: z.literal('paypal'),
    email: emailSchema,
  }),
]);
```

### Refinements

```typescript
const dateRangeSchema = z
  .object({
    startDate: z.coerce.date(),
    endDate: z.coerce.date(),
  })
  .refine((data) => data.endDate > data.startDate, {
    message: 'End date must be after start date',
    path: ['endDate'],
  });
```

### Transforms

```typescript
const slugSchema = z
  .string()
  .transform((val) =>
    val
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-|-$/g, '')
  );
```

## Example Usage

User: /schema user with email, password, and profile
User: /schema product with variants and pricing
User: /schema order with items and shipping

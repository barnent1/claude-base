# Next.js Development Skill

Use this skill when working on Next.js App Router development tasks.

## Expertise Areas

- Next.js 14+ App Router architecture
- Server Components vs Client Components
- Data fetching patterns (RSC, React Query)
- API routes and middleware
- Caching and revalidation strategies
- Performance optimization
- SEO and metadata

## Development Patterns

### New Page Checklist

1. Determine if Server or Client Component
2. Create page.tsx with proper typing
3. Add loading.tsx for Suspense fallback
4. Add error.tsx for error boundary
5. Add not-found.tsx for 404 handling (dynamic routes)
6. Implement generateMetadata for SEO
7. Add proper Suspense boundaries

### Component Decision Tree

```
Need hooks, state, or event handlers?
├── Yes → 'use client' component
│   └── Keep as small and leaf-level as possible
└── No → Server Component (default)
    └── Can fetch data directly
```

### Data Fetching Hierarchy

1. **Server Components**: Direct database/API access
2. **React Query**: Client-side with caching
3. **Server Actions**: Mutations and forms
4. **API Routes**: External API endpoints

## Code Generation Templates

When generating Next.js code, follow these patterns:

### Route Handler
```typescript
import { NextResponse } from 'next/server';
import { z } from 'zod';

const schema = z.object({/* ... */});

export async function POST(request: Request): Promise<NextResponse> {
  try {
    const body = await request.json();
    const data = schema.parse(body);
    // Handle request
    return NextResponse.json({ success: true }, { status: 201 });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json({ error: error.errors }, { status: 400 });
    }
    return NextResponse.json({ error: 'Server error' }, { status: 500 });
  }
}
```

### Server Action
```typescript
'use server';

import { revalidatePath } from 'next/cache';
import { z } from 'zod';

const schema = z.object({/* ... */});

export async function createItem(formData: FormData): Promise<{ success: boolean; error?: string }> {
  const rawData = Object.fromEntries(formData);
  const result = schema.safeParse(rawData);

  if (!result.success) {
    return { success: false, error: 'Validation failed' };
  }

  await db.item.create({ data: result.data });
  revalidatePath('/items');
  return { success: true };
}
```

## Debugging Approach

1. Check if component should be Server or Client
2. Verify data fetching is in correct context
3. Check cache invalidation patterns
4. Verify environment variables
5. Check middleware execution
6. Review build output for issues

## Performance Checklist

- [ ] Using Server Components where possible
- [ ] Proper Suspense boundaries
- [ ] Optimized images with next/image
- [ ] Fonts loaded with next/font
- [ ] Dynamic imports for heavy components
- [ ] Proper caching headers
- [ ] Static generation where applicable

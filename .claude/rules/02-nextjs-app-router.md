# Next.js App Router Rules

## Server vs Client Components

- **Default to Server Components** - only add `'use client'` when necessary
- Client components needed for: hooks, event handlers, browser APIs, state
- Keep client components small and leaf-level

```typescript
// Server Component (default) - no directive needed
export default async function UsersPage(): Promise<JSX.Element> {
  const users = await db.user.findMany();
  return <UserList users={users} />;
}

// Client Component - explicit directive
'use client';

import { useState } from 'react';

export function Counter(): JSX.Element {
  const [count, setCount] = useState(0);
  return <button onClick={() => setCount(c => c + 1)}>{count}</button>;
}
```

## Data Fetching

- Fetch data in Server Components directly
- Use React Query for client-side data fetching
- Implement proper loading states with `loading.tsx`
- Handle errors with `error.tsx`

```typescript
// app/users/page.tsx
import { Suspense } from 'react';
import { UserList } from '@/components/users/user-list';
import { UserListSkeleton } from '@/components/users/user-list-skeleton';

export default function UsersPage(): JSX.Element {
  return (
    <Suspense fallback={<UserListSkeleton />}>
      <UserList />
    </Suspense>
  );
}
```

## Route Organization

- Use route groups `(groupName)` for organization without URL impact
- Use parallel routes `@slot` for complex layouts
- Use intercepting routes `(.)` for modals

```
app/
├── (marketing)/          # Marketing pages group
│   ├── page.tsx         # /
│   └── about/page.tsx   # /about
├── (dashboard)/         # Dashboard group
│   ├── layout.tsx       # Shared dashboard layout
│   └── settings/        # /settings
├── @modal/              # Parallel route for modals
└── api/                 # API routes
```

## API Routes

- Use route handlers (`route.ts`) for API endpoints
- Validate request bodies with Zod
- Return proper HTTP status codes
- Use `NextResponse` for responses

```typescript
// app/api/users/route.ts
import { NextResponse } from 'next/server';
import { createUserSchema } from '@/lib/validations/user';

export async function POST(request: Request): Promise<NextResponse> {
  try {
    const body = await request.json();
    const validatedData = createUserSchema.parse(body);

    const user = await db.user.create({ data: validatedData });

    return NextResponse.json(user, { status: 201 });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json(
        { error: 'Validation failed', details: error.errors },
        { status: 400 }
      );
    }
    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    );
  }
}
```

## Metadata

- Use `generateMetadata` for dynamic metadata
- Include proper OpenGraph and Twitter cards
- Set up proper canonical URLs

```typescript
export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const user = await getUser(params.id);

  return {
    title: user.name,
    description: `Profile of ${user.name}`,
    openGraph: {
      title: user.name,
      images: [user.avatar],
    },
  };
}
```

## Performance

- Use `next/image` for all images
- Implement proper caching with `revalidate`
- Use `next/font` for fonts
- Lazy load heavy components with `dynamic()`

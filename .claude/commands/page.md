# Create Next.js Page

Create a new Next.js App Router page with proper structure.

## Instructions

When creating a page, follow these steps:

1. **Determine the route structure**:
   - Static route: `src/app/${path}/page.tsx`
   - Dynamic route: `src/app/${path}/[id]/page.tsx`
   - Route group: `src/app/(${group})/${path}/page.tsx`
   - Parallel route: `src/app/@${slot}/page.tsx`

2. **Create the page with associated files**:

### Basic Page Structure

```
src/app/${path}/
├── page.tsx          # Main page component
├── loading.tsx       # Loading state
├── error.tsx         # Error boundary
├── layout.tsx        # Optional layout
└── not-found.tsx     # 404 handler (for dynamic routes)
```

### Server Component Page (Default)

```typescript
// src/app/${path}/page.tsx
import { Suspense } from 'react';
import type { Metadata } from 'next';
import { ${PageName}Content } from './_components/${page-name}-content';
import { ${PageName}Skeleton } from './_components/${page-name}-skeleton';

export const metadata: Metadata = {
  title: '${Page Title}',
  description: '${Page description for SEO}',
};

export default function ${PageName}Page(): JSX.Element {
  return (
    <main className="container mx-auto py-8">
      <h1 className="text-3xl font-bold mb-8">${Page Title}</h1>
      <Suspense fallback={<${PageName}Skeleton />}>
        <${PageName}Content />
      </Suspense>
    </main>
  );
}
```

### Dynamic Page with Params

```typescript
// src/app/${path}/[id]/page.tsx
import { notFound } from 'next/navigation';
import type { Metadata } from 'next';
import { get${Resource} } from '@/lib/api/${resource}';
import { ${PageName}Detail } from './_components/${page-name}-detail';

interface ${PageName}PageProps {
  params: { id: string };
}

export async function generateMetadata({ params }: ${PageName}PageProps): Promise<Metadata> {
  const item = await get${Resource}(params.id);

  if (!item) {
    return { title: 'Not Found' };
  }

  return {
    title: item.title,
    description: item.description,
    openGraph: {
      title: item.title,
      description: item.description,
      images: item.image ? [item.image] : [],
    },
  };
}

export default async function ${PageName}Page({ params }: ${PageName}PageProps): Promise<JSX.Element> {
  const item = await get${Resource}(params.id);

  if (!item) {
    notFound();
  }

  return (
    <main className="container mx-auto py-8">
      <${PageName}Detail item={item} />
    </main>
  );
}
```

### Client Page (when interactivity is primary)

```typescript
// src/app/${path}/page.tsx
'use client';

import { useState } from 'react';
import { use${Resource}s } from '@/hooks/queries/use-${resource}';
import { ${PageName}List } from './_components/${page-name}-list';
import { ${PageName}Filters } from './_components/${page-name}-filters';

export default function ${PageName}Page(): JSX.Element {
  const [filters, setFilters] = useState<Filters>({});
  const { data, isLoading, error } = use${Resource}s(filters);

  if (error) {
    return <div>Error loading data</div>;
  }

  return (
    <main className="container mx-auto py-8">
      <h1 className="text-3xl font-bold mb-8">${Page Title}</h1>
      <${PageName}Filters filters={filters} onChange={setFilters} />
      <${PageName}List items={data?.items ?? []} isLoading={isLoading} />
    </main>
  );
}
```

3. **Create loading state**:

```typescript
// src/app/${path}/loading.tsx
import { ${PageName}Skeleton } from './_components/${page-name}-skeleton';

export default function Loading(): JSX.Element {
  return <${PageName}Skeleton />;
}
```

4. **Create error boundary**:

```typescript
// src/app/${path}/error.tsx
'use client';

import { useEffect } from 'react';
import { Button } from '@/components/ui/button';

interface ErrorProps {
  error: Error & { digest?: string };
  reset: () => void;
}

export default function Error({ error, reset }: ErrorProps): JSX.Element {
  useEffect(() => {
    console.error(error);
  }, [error]);

  return (
    <div className="flex flex-col items-center justify-center min-h-[400px] gap-4">
      <h2 className="text-xl font-semibold">Something went wrong!</h2>
      <p className="text-muted-foreground">{error.message}</p>
      <Button onClick={reset}>Try again</Button>
    </div>
  );
}
```

5. **Create not-found handler** (for dynamic routes):

```typescript
// src/app/${path}/[id]/not-found.tsx
import Link from 'next/link';
import { Button } from '@/components/ui/button';

export default function NotFound(): JSX.Element {
  return (
    <div className="flex flex-col items-center justify-center min-h-[400px] gap-4">
      <h2 className="text-xl font-semibold">${Resource} Not Found</h2>
      <p className="text-muted-foreground">Could not find the requested ${resource}.</p>
      <Button asChild>
        <Link href="/${path}">Go back</Link>
      </Button>
    </div>
  );
}
```

## Page Components

Store page-specific components in `_components/` folder:

```
src/app/${path}/
├── page.tsx
├── _components/
│   ├── ${page-name}-content.tsx
│   ├── ${page-name}-skeleton.tsx
│   └── ${page-name}-filters.tsx
```

## Example Usage

User: /page dashboard with stats and activity feed
User: /page users/[id] profile page
User: /page (auth)/login with form

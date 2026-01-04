# Create API Route

Create a new Next.js API route with proper validation and error handling.

## Instructions

When creating an API route, follow these steps:

1. **Determine route location**:
   - Place in `src/app/api/[resource]/route.ts`
   - Use dynamic segments for IDs: `src/app/api/[resource]/[id]/route.ts`

2. **Create the route file** with this template:

```typescript
// src/app/api/${resource}/route.ts
import { NextResponse } from 'next/server';
import { z } from 'zod';
import { db } from '@/lib/db';

// Define request schemas
const create${Resource}Schema = z.object({
  // Define fields
});

const query${Resource}Schema = z.object({
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().positive().max(100).default(10),
});

// GET - List resources
export async function GET(request: Request): Promise<NextResponse> {
  try {
    const { searchParams } = new URL(request.url);
    const query = query${Resource}Schema.parse(Object.fromEntries(searchParams));

    const { page, limit } = query;
    const skip = (page - 1) * limit;

    const [items, total] = await Promise.all([
      db.${resource}.findMany({ skip, take: limit, orderBy: { createdAt: 'desc' } }),
      db.${resource}.count(),
    ]);

    return NextResponse.json({
      items,
      total,
      page,
      pageSize: limit,
      totalPages: Math.ceil(total / limit),
    });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json({ error: 'Invalid query parameters', details: error.errors }, { status: 400 });
    }
    console.error('GET /${resource} error:', error);
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 });
  }
}

// POST - Create resource
export async function POST(request: Request): Promise<NextResponse> {
  try {
    const body = await request.json();
    const data = create${Resource}Schema.parse(body);

    const item = await db.${resource}.create({ data });

    return NextResponse.json(item, { status: 201 });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json({ error: 'Validation failed', details: error.errors }, { status: 400 });
    }
    console.error('POST /${resource} error:', error);
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 });
  }
}
```

3. **For routes with dynamic segments** (e.g., `/api/users/[id]`):

```typescript
// src/app/api/${resource}/[id]/route.ts
import { NextResponse } from 'next/server';
import { z } from 'zod';
import { db } from '@/lib/db';

interface RouteParams {
  params: { id: string };
}

const update${Resource}Schema = z.object({
  // Define updateable fields
}).partial();

// GET - Get single resource
export async function GET(request: Request, { params }: RouteParams): Promise<NextResponse> {
  try {
    const item = await db.${resource}.findUnique({ where: { id: params.id } });

    if (!item) {
      return NextResponse.json({ error: '${Resource} not found' }, { status: 404 });
    }

    return NextResponse.json(item);
  } catch (error) {
    console.error('GET /${resource}/[id] error:', error);
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 });
  }
}

// PATCH - Update resource
export async function PATCH(request: Request, { params }: RouteParams): Promise<NextResponse> {
  try {
    const body = await request.json();
    const data = update${Resource}Schema.parse(body);

    const item = await db.${resource}.update({
      where: { id: params.id },
      data,
    });

    return NextResponse.json(item);
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json({ error: 'Validation failed', details: error.errors }, { status: 400 });
    }
    console.error('PATCH /${resource}/[id] error:', error);
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 });
  }
}

// DELETE - Delete resource
export async function DELETE(request: Request, { params }: RouteParams): Promise<NextResponse> {
  try {
    await db.${resource}.delete({ where: { id: params.id } });
    return new NextResponse(null, { status: 204 });
  } catch (error) {
    console.error('DELETE /${resource}/[id] error:', error);
    return NextResponse.json({ error: 'Internal server error' }, { status: 500 });
  }
}
```

4. **Add corresponding Zod schemas** in `src/lib/validations/${resource}.ts`

5. **Add React Query hooks** in `src/hooks/queries/use-${resource}.ts`

## Example Usage

User: /api-route users with name and email fields

This creates the full CRUD API for users with proper validation.

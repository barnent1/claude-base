# PostgreSQL & Database Rules

## Prisma Setup

### Schema Organization

```prisma
// prisma/schema.prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

// Use enums for fixed values
enum Role {
  USER
  ADMIN
  MODERATOR
}

enum Status {
  DRAFT
  PUBLISHED
  ARCHIVED
}

// User model with relations
model User {
  id        String   @id @default(cuid())
  email     String   @unique
  name      String?
  password  String
  role      Role     @default(USER)
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  posts    Post[]
  comments Comment[]
  profile  Profile?

  @@index([email])
  @@map("users")
}

model Profile {
  id     String  @id @default(cuid())
  bio    String?
  avatar String?
  userId String  @unique
  user   User    @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@map("profiles")
}

model Post {
  id          String   @id @default(cuid())
  title       String
  content     String?
  slug        String   @unique
  status      Status   @default(DRAFT)
  publishedAt DateTime?
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt

  authorId String
  author   User   @relation(fields: [authorId], references: [id], onDelete: Cascade)

  comments Comment[]
  tags     Tag[]

  @@index([authorId])
  @@index([status])
  @@index([slug])
  @@map("posts")
}

model Comment {
  id        String   @id @default(cuid())
  content   String
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  postId String
  post   Post   @relation(fields: [postId], references: [id], onDelete: Cascade)

  authorId String
  author   User   @relation(fields: [authorId], references: [id], onDelete: Cascade)

  @@index([postId])
  @@index([authorId])
  @@map("comments")
}

model Tag {
  id    String @id @default(cuid())
  name  String @unique
  posts Post[]

  @@map("tags")
}
```

## Database Client

```typescript
// lib/db/index.ts
import { PrismaClient } from '@prisma/client';

const globalForPrisma = globalThis as unknown as {
  prisma: PrismaClient | undefined;
};

export const db =
  globalForPrisma.prisma ??
  new PrismaClient({
    log: process.env.NODE_ENV === 'development' ? ['query', 'error', 'warn'] : ['error'],
  });

if (process.env.NODE_ENV !== 'production') {
  globalForPrisma.prisma = db;
}
```

## Query Patterns

### Basic CRUD

```typescript
// lib/db/users.ts
import { db } from '@/lib/db';
import type { User, Prisma } from '@prisma/client';

export async function getUsers(
  options: {
    skip?: number;
    take?: number;
    where?: Prisma.UserWhereInput;
    orderBy?: Prisma.UserOrderByWithRelationInput;
  } = {}
): Promise<User[]> {
  return db.user.findMany({
    skip: options.skip,
    take: options.take ?? 10,
    where: options.where,
    orderBy: options.orderBy ?? { createdAt: 'desc' },
  });
}

export async function getUserById(id: string): Promise<User | null> {
  return db.user.findUnique({
    where: { id },
  });
}

export async function getUserByEmail(email: string): Promise<User | null> {
  return db.user.findUnique({
    where: { email },
  });
}

export async function createUser(data: Prisma.UserCreateInput): Promise<User> {
  return db.user.create({ data });
}

export async function updateUser(
  id: string,
  data: Prisma.UserUpdateInput
): Promise<User> {
  return db.user.update({
    where: { id },
    data,
  });
}

export async function deleteUser(id: string): Promise<User> {
  return db.user.delete({
    where: { id },
  });
}
```

### With Relations

```typescript
// Get user with profile and posts
export async function getUserWithDetails(id: string) {
  return db.user.findUnique({
    where: { id },
    include: {
      profile: true,
      posts: {
        where: { status: 'PUBLISHED' },
        orderBy: { createdAt: 'desc' },
        take: 10,
      },
      _count: {
        select: { posts: true, comments: true },
      },
    },
  });
}

// Selective fields
export async function getUserSummary(id: string) {
  return db.user.findUnique({
    where: { id },
    select: {
      id: true,
      name: true,
      email: true,
      role: true,
    },
  });
}
```

### Transactions

```typescript
// Create post with tags in transaction
export async function createPostWithTags(
  data: Prisma.PostCreateInput,
  tagNames: string[]
): Promise<Post> {
  return db.$transaction(async (tx) => {
    // Create or connect tags
    const tags = await Promise.all(
      tagNames.map((name) =>
        tx.tag.upsert({
          where: { name },
          create: { name },
          update: {},
        })
      )
    );

    // Create post with tags
    return tx.post.create({
      data: {
        ...data,
        tags: {
          connect: tags.map((tag) => ({ id: tag.id })),
        },
      },
      include: { tags: true },
    });
  });
}
```

### Pagination

```typescript
interface PaginatedResult<T> {
  items: T[];
  total: number;
  page: number;
  pageSize: number;
  totalPages: number;
}

export async function getPaginatedPosts(
  page: number = 1,
  pageSize: number = 10,
  where: Prisma.PostWhereInput = {}
): Promise<PaginatedResult<Post>> {
  const skip = (page - 1) * pageSize;

  const [items, total] = await Promise.all([
    db.post.findMany({
      where,
      skip,
      take: pageSize,
      orderBy: { createdAt: 'desc' },
    }),
    db.post.count({ where }),
  ]);

  return {
    items,
    total,
    page,
    pageSize,
    totalPages: Math.ceil(total / pageSize),
  };
}
```

## Migrations

```bash
# Create migration
npx prisma migrate dev --name add_user_role

# Apply migrations in production
npx prisma migrate deploy

# Reset database (development only)
npx prisma migrate reset

# Generate client after schema changes
npx prisma generate

# Open Prisma Studio
npx prisma studio
```

## Security Best Practices

1. **Use parameterized queries** (Prisma handles this automatically)
2. **Validate inputs** with Zod before database operations
3. **Use transactions** for multi-step operations
4. **Implement soft deletes** for important data
5. **Add proper indexes** for query performance
6. **Use connection pooling** in production
7. **Never expose database errors** to clients

```typescript
// Connection pooling with PgBouncer
// DATABASE_URL="postgresql://user:pass@pgbouncer:6432/mydb?pgbouncer=true"
```

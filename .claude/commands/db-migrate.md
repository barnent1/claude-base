# Database Migration

Create and manage Prisma database migrations.

## Instructions

### Creating a New Migration

1. **Update schema** in `prisma/schema.prisma`:

```prisma
model User {
  id        String   @id @default(cuid())
  email     String   @unique
  name      String?
  // Add new fields here
  role      Role     @default(USER)
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  @@map("users")
}

enum Role {
  USER
  ADMIN
}
```

2. **Create migration**:
```bash
npx prisma migrate dev --name descriptive_migration_name
```

3. **Migration naming conventions**:
   - `add_user_role` - Adding a new field
   - `create_posts_table` - New table
   - `add_index_to_email` - Adding index
   - `rename_username_to_name` - Renaming field
   - `remove_deprecated_field` - Removing field

### Common Migration Operations

#### Adding a Field

```prisma
// schema.prisma
model User {
  // existing fields...
  bio String? // New optional field
}
```

```bash
npx prisma migrate dev --name add_user_bio
```

#### Adding Required Field with Default

```prisma
model User {
  // existing fields...
  status Status @default(ACTIVE) // Required with default
}

enum Status {
  ACTIVE
  INACTIVE
}
```

#### Creating Relations

```prisma
model User {
  id    String @id @default(cuid())
  posts Post[]
}

model Post {
  id       String @id @default(cuid())
  authorId String
  author   User   @relation(fields: [authorId], references: [id], onDelete: Cascade)

  @@index([authorId])
}
```

#### Adding Indexes

```prisma
model User {
  email String @unique
  name  String

  @@index([name]) // Single field index
  @@index([email, name]) // Composite index
}
```

### Migration Workflow

1. **Development**:
```bash
# Create and apply migration
npx prisma migrate dev --name migration_name

# Reset database (development only!)
npx prisma migrate reset

# Generate client after schema changes
npx prisma generate
```

2. **Production**:
```bash
# Apply pending migrations
npx prisma migrate deploy

# Check migration status
npx prisma migrate status
```

### Data Migrations

For data transformations, create a migration script:

```typescript
// scripts/migrate-data.ts
import { db } from '@/lib/db';

async function migrateData(): Promise<void> {
  const users = await db.user.findMany({
    where: { role: null },
  });

  for (const user of users) {
    await db.user.update({
      where: { id: user.id },
      data: { role: 'USER' },
    });
  }

  console.log(`Migrated ${users.length} users`);
}

migrateData()
  .catch(console.error)
  .finally(() => db.$disconnect());
```

```bash
npx tsx scripts/migrate-data.ts
```

### Troubleshooting

#### Migration Conflicts
```bash
# If migrations are out of sync
npx prisma migrate resolve --applied "migration_name"
```

#### Shadow Database Issues
```bash
# Use a different shadow database
DATABASE_URL="..." SHADOW_DATABASE_URL="..." npx prisma migrate dev
```

#### Reset in Development
```bash
# Full reset (drops all data!)
npx prisma migrate reset --force
```

### Best Practices

1. **Never edit existing migrations** - Create new ones
2. **Test migrations** on development first
3. **Backup production database** before deploying
4. **Keep migrations small** and focused
5. **Document breaking changes** in migration files
6. **Use transactions** for complex migrations

### Opening Prisma Studio

```bash
npx prisma studio
```

This opens a GUI to browse and edit your database.

## Example Usage

User: /db-migrate add role field to users
User: /db-migrate create posts table with user relation
User: /db-migrate add index to email field

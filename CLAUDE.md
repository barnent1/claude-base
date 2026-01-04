# Claude Code Project Configuration

This is a Next.js 14+ project using the App Router with strict TypeScript, modern tooling, and best practices.

## Tech Stack

- **Framework**: Next.js 14+ (App Router)
- **Language**: TypeScript (strict mode)
- **Styling**: Tailwind CSS + shadcn/ui
- **State Management**: Zustand
- **Data Fetching**: TanStack Query (React Query)
- **Validation**: Zod
- **Database**: PostgreSQL with Prisma/Drizzle
- **Linting**: ESLint + Prettier
- **Testing**: Vitest + React Testing Library

## Project Structure

```
src/
├── app/                    # Next.js App Router pages
│   ├── (auth)/            # Auth route group
│   ├── (dashboard)/       # Dashboard route group
│   ├── api/               # API routes
│   ├── layout.tsx         # Root layout
│   └── page.tsx           # Home page
├── components/
│   ├── ui/                # shadcn/ui components
│   ├── forms/             # Form components
│   ├── layouts/           # Layout components
│   └── [feature]/         # Feature-specific components
├── lib/
│   ├── api/               # API client utilities
│   ├── db/                # Database utilities
│   ├── utils/             # General utilities
│   └── validations/       # Zod schemas
├── hooks/                 # Custom React hooks
├── stores/                # Zustand stores
├── types/                 # TypeScript types
└── styles/                # Global styles
```

## Coding Standards

### TypeScript

- Use strict mode (`"strict": true`)
- Prefer `interface` over `type` for object shapes
- Use explicit return types on functions
- Avoid `any` - use `unknown` when type is truly unknown
- Use Zod for runtime validation, infer types from schemas

```typescript
// Zod schema with inferred type
const userSchema = z.object({
  id: z.string().uuid(),
  email: z.string().email(),
  name: z.string().min(1),
});
type User = z.infer<typeof userSchema>;
```

### React Components

- Use functional components with TypeScript
- Prefer named exports for components
- Use `'use client'` directive only when necessary
- Keep Server Components as the default

```typescript
// Component pattern
interface ButtonProps {
  variant?: 'primary' | 'secondary';
  children: React.ReactNode;
  onClick?: () => void;
}

export function Button({ variant = 'primary', children, onClick }: ButtonProps): JSX.Element {
  return (
    <button className={cn(buttonVariants({ variant }))} onClick={onClick}>
      {children}
    </button>
  );
}
```

### State Management (Zustand)

```typescript
// Store pattern
interface AuthStore {
  user: User | null;
  isLoading: boolean;
  login: (credentials: Credentials) => Promise<void>;
  logout: () => void;
}

export const useAuthStore = create<AuthStore>((set) => ({
  user: null,
  isLoading: false,
  login: async (credentials) => {
    set({ isLoading: true });
    // Implementation
  },
  logout: () => set({ user: null }),
}));
```

### Data Fetching (React Query)

```typescript
// Query pattern
export function useUser(userId: string) {
  return useQuery({
    queryKey: ['user', userId],
    queryFn: () => fetchUser(userId),
    staleTime: 5 * 60 * 1000,
  });
}

// Mutation pattern
export function useUpdateUser() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: updateUser,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['user'] });
    },
  });
}
```

### API Routes

```typescript
// app/api/users/route.ts
import { NextResponse } from 'next/server';
import { z } from 'zod';

const createUserSchema = z.object({
  email: z.string().email(),
  name: z.string().min(1),
});

export async function POST(request: Request): Promise<NextResponse> {
  try {
    const body = await request.json();
    const data = createUserSchema.parse(body);
    // Handle creation
    return NextResponse.json({ success: true }, { status: 201 });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json({ errors: error.errors }, { status: 400 });
    }
    return NextResponse.json({ error: 'Internal Server Error' }, { status: 500 });
  }
}
```

## Git Conventions

### Branch Naming

- `feature/` - New features
- `fix/` - Bug fixes
- `refactor/` - Code refactoring
- `docs/` - Documentation updates
- `test/` - Test additions/updates

### Commit Messages

Use conventional commits:

```
type(scope): description

[optional body]

[optional footer]
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`

Examples:
- `feat(auth): add OAuth2 login flow`
- `fix(api): handle null response in user endpoint`
- `refactor(hooks): extract common fetch logic`

## Commands

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm run lint` - Run ESLint
- `npm run lint:fix` - Fix ESLint issues
- `npm run type-check` - Run TypeScript checks
- `npm run test` - Run tests
- `npm run test:watch` - Run tests in watch mode
- `npm run db:push` - Push schema to database
- `npm run db:studio` - Open database studio

## Environment Variables

Required environment variables:
- `DATABASE_URL` - PostgreSQL connection string
- `NEXTAUTH_SECRET` - NextAuth.js secret
- `NEXTAUTH_URL` - Application URL

## Performance Guidelines

1. Use React Server Components by default
2. Implement proper loading states with Suspense
3. Use `next/image` for optimized images
4. Implement proper caching strategies
5. Use dynamic imports for code splitting

## Security Guidelines

1. Validate all inputs with Zod
2. Use parameterized queries (Prisma/Drizzle handle this)
3. Implement proper CSRF protection
4. Use HTTP-only cookies for auth tokens
5. Sanitize user-generated content
6. Follow OWASP guidelines

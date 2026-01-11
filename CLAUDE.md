# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

**Developer**: Glen Barnhardt (refer to as "Glen" in conversation)

This is Glen's base plugin that defines standards for all projects.

## Working with Glen

- Address Glen by his first name in conversation
- Glen is a solo developer building and maintaining multiple fullstack applications
- Glen values high-quality code that's easy for AI to maintain
- Budget-conscious: prefer free/low-cost solutions when possible
- Plan Mode First: Always use plan mode (Shift+Tab ×2) for non-trivial tasks
- Verification is key: Give Claude ways to verify work (2-3x quality improvement)
- Use thinking mode ("think harder" or "ultrathink") for complex problems

## Tech Stack

### Frontend
- **Framework**: Next.js 15 with App Router
- **Language**: TypeScript (strict mode - no `any` types)
- **Styling**: Tailwind CSS
- **Components**: ShadCN UI
- **Animations**: Framer Motion
- **State Management**:
  - TanStack Query for server state (data fetching, caching)
  - Zustand for client state (UI state, global app state)

### Backend
- **Runtime**: Next.js Server Actions (primary)
- **API Routes**: Only for webhooks and external integrations
- **Database**: PostgreSQL
- **ORM**: Drizzle ORM (NOT Prisma)
- **Caching**: Upstash Redis
- **Validation**: Zod schemas

### Testing
- **Unit/Integration**: Vitest
- **E2E Testing**: Playwright
- **Visual Regression**: Playwright screenshots (built-in)

### Authentication
- **Primary**: Clerk (free tier: 10k MAUs, best DX for solo dev)
- **Alternative**: NextAuth.js (if self-hosted/unlimited users needed)

## Code Quality Standards

### TypeScript
- **STRICT mode always** - no `any` types, proper typing throughout
- Prefer type inference where clear
- Use branded types for domain primitives (e.g., `UserId`, `Email`)
- Define interfaces for all external data (API responses, DB results)

### Code Patterns
- **Functional over imperative**: Pure functions, immutability, composition
- **Component composition over complexity**: Break complex components into smaller, reusable pieces
- **Error handling**: Comprehensive try-catch with typed errors, proper error boundaries
- **No over-engineering**: Solve the current problem, not hypothetical future ones

### AI Maintainability Rules
**Critical for preventing convoluted code:**

1. **Clear file organization** - Follow the structure below strictly
2. **Single responsibility** - Each function/component does one thing
3. **Explicit over clever** - Readable code beats clever code
4. **Zod schemas as contracts** - All data boundaries validated
5. **No premature abstraction** - Three uses before creating a helper

## Project Structure

```
/app                        # Next.js App Router pages
  /[feature]
    - page.tsx              # Page component
    - actions.ts            # Server Actions for this feature
    - layout.tsx            # Layout (if needed)
  /api                      # API routes (webhooks only)
    /webhooks
      /stripe

/components
  /ui                       # ShadCN components (shadcn-ui)
  /[feature]                # Feature-specific components
  - component-name.tsx

/lib
  /db
    /queries
      - [feature].ts        # Database queries grouped by feature
    - schema.ts             # Drizzle schema definitions
    - index.ts              # Database client configuration
  /schemas
    - [feature].ts          # Zod schemas by feature
  /utils
    - helpers.ts            # Pure utility functions
  /hooks
    - use-[name].ts         # Custom React hooks
  /stores
    - [feature]-store.ts    # Zustand stores

/tests
  /unit                     # Vitest unit tests
  /integration              # Vitest integration tests
  /e2e                      # Playwright E2E tests
    /[feature]
      - [flow].spec.ts

/public                     # Static assets
```

## API & Backend Patterns

### Pattern Hierarchy
1. **Server Actions** for ALL mutations (forms, CRUD operations)
   - Location: `/app/[feature]/actions.ts`
   - Always use `"use server"` directive
   - Return type: `{ success: boolean; data?: T; error?: string }`

2. **TanStack Query** for ALL data fetching
   - Query keys: `[feature, action, ...params]`
   - Mutation patterns with optimistic updates
   - Automatic caching and revalidation

3. **API Routes** ONLY for:
   - Webhooks (Stripe, external services)
   - Third-party integrations requiring public endpoints
   - Location: `/app/api/[route]/route.ts`

### Data Flow Pattern
```
Component → Server Action → Query Function → Database
    ↓
Zod validation at each boundary
```

### Server Action Template
```typescript
"use server"

import { z } from "zod"
import { revalidatePath } from "next/cache"
import { createUser } from "@/lib/db/queries/users"
import { userSchema } from "@/lib/schemas/user"

export async function createUserAction(formData: FormData) {
  const parsed = userSchema.safeParse({
    email: formData.get("email"),
    name: formData.get("name"),
  })

  if (!parsed.success) {
    return { success: false, error: parsed.error.message }
  }

  try {
    const user = await createUser(parsed.data)
    revalidatePath("/users")
    return { success: true, data: user }
  } catch (error) {
    return { success: false, error: "Failed to create user" }
  }
}
```

### Query Function Pattern
```typescript
// /lib/db/queries/users.ts
import { db } from "@/lib/db"
import { users } from "@/lib/db/schema"
import { eq } from "drizzle-orm"

export async function createUser(data: NewUser) {
  const [user] = await db.insert(users).values(data).returning()
  return user
}

export async function getUserById(id: string) {
  return await db.query.users.findFirst({
    where: eq(users.id, id),
  })
}
```

## Testing Strategy

### Test Levels
1. **Unit Tests** (Vitest): Pure functions, utilities, hooks
2. **Integration Tests** (Vitest): Server Actions, database queries
3. **E2E Tests** (Playwright): Critical user flows
4. **Visual Regression** (Playwright): UI components, pages

### Playwright Test Organization

**Tags for Selective Running:**
- `@critical` - Critical user paths (auth, checkout, core features)
- `@auth` - Authentication and authorization flows
- `@checkout` - Payment and checkout flows
- `@admin` - Admin panel features
- `@visual` - Visual regression tests
- `@[feature]` - Feature-specific tags (e.g., `@dashboard`, `@settings`)

**Test Template:**
```typescript
import { test, expect } from '@playwright/test'

test.describe('Login Flow', { tag: '@auth' }, () => {
  test('successful login', { tag: '@critical' }, async ({ page }) => {
    await page.goto('/')
    await page.getByTestId('auth-login-button').click()
    await page.getByTestId('auth-email-input').fill('user@example.com')
    await page.getByTestId('auth-password-input').fill('password123')
    await page.getByTestId('auth-submit-button').click()

    await expect(page.getByTestId('dashboard-header')).toBeVisible()
  })
})
```

**Data-TestId Convention:**
```
data-testid="[feature]-[action]-[element]"

Examples:
- auth-login-button
- checkout-submit-button
- dashboard-user-menu
- settings-theme-toggle
```

### Test Development Workflow

**For New Apps (Building Features):**
1. Start dev server: `npm run dev`
2. Build the feature in browser
3. Record test: `npx playwright codegen http://localhost:3000`
4. Refine generated test with proper assertions
5. Add appropriate tags (`@critical`, `@feature`)
6. Add visual regression if UI-heavy: `await expect(page).toHaveScreenshot()`

**For Maintenance (Fixing Bugs):**
1. Identify affected areas
2. Run relevant tests: `npx playwright test --grep "@feature|@related"`
3. Fix the bug
4. Verify tests still pass
5. Add regression test if bug wasn't caught

### Running Tests Selectively
```bash
# Run critical path only
npx playwright test --grep @critical

# Run feature-specific tests
npx playwright test --grep @auth
npx playwright test --grep @checkout

# Run multiple related areas
npx playwright test --grep "@checkout|@payment|@cart"

# Interactive mode for debugging
npx playwright test --ui

# Visual regression only
npx playwright test --grep @visual
```

## Quality Control (Ralph Wiggum-Inspired)

### Pre-Completion Checklist
Before claiming any task as "complete", ALL of the following must be satisfied:

- [ ] **Tests Pass**: All unit, integration, and E2E tests pass
- [ ] **Visual Regression**: UI changes have passing screenshot tests
- [ ] **TypeScript**: Builds without errors or warnings (`npm run build`)
- [ ] **Linting**: No ESLint errors (`npm run lint`)
- [ ] **Code Review**: Review against original prompt - does it fully satisfy requirements?
- [ ] **No Console Errors**: No runtime errors or warnings in browser console
- [ ] **Accessibility**: Meets WCAG AA standards (keyboard nav, ARIA labels, contrast)
- [ ] **Performance**: No obvious performance issues (large bundle, memory leaks)

### Implementation Approach
1. **After completing work**, run the full checklist
2. **If ANY item fails**, fix it before claiming completion
3. **Document blockers** if stuck - don't claim completion prematurely
4. **Self-review** code against original prompt to ensure alignment

### Testing-First Development
- Write failing test first (TDD when appropriate)
- Implement feature
- Run tests
- If tests fail, debug and fix
- Refactor if needed
- Run full test suite before claiming done

## Design Standards (Frontend-Design Plugin-Inspired)

### Core Principles
**AVOID GENERIC AI AESTHETICS** - Every project should have a distinctive, polished look.

1. **Bold, Deliberate Choices**: Don't default to generic blue/gray. Choose a design direction.
2. **Context-Aware Design**: Match aesthetics to domain (fintech vs. creative agency vs. SaaS)
3. **Production Polish**: Ship production-grade UI from the start, not placeholder designs
4. **Meaningful Animation**: Use Framer Motion for purposeful transitions, not gratuitous effects

### ShadCN Customization
**ALWAYS customize the default theme:**

```typescript
// tailwind.config.ts
export default {
  theme: {
    extend: {
      colors: {
        // DON'T use stock ShadCN colors - customize for project
        primary: {
          // Define project-specific palette
        },
      },
      fontFamily: {
        // Choose distinctive typography
        sans: ['Inter', 'system-ui', 'sans-serif'],
        display: ['Clash Display', 'Inter', 'sans-serif'],
      },
    },
  },
}
```

### Typography Guidelines
- **Hierarchy matters**: Use clear size/weight differences (not just 14px vs 16px)
- **Choose a type system**:
  - Geometric sans (modern SaaS): Inter, DM Sans, Satoshi
  - Humanist sans (friendly): Nunito, Source Sans, Open Sans
  - Display fonts (headlines): Clash Display, Cal Sans, General Sans
- **Limit font families**: 2 maximum (body + display)

### Color System
- **Define a cohesive palette**: Primary, accent, neutral, semantic (success, error, warning)
- **Consider brand personality**:
  - Bold/energetic: Vibrant primaries, high contrast
  - Professional/trustworthy: Blues, structured grays
  - Creative/artistic: Unexpected colors, gradients
- **Dark mode**: Design dark mode intentionally, not just inverted colors

### Animation Guidelines (Framer Motion)
```typescript
// Use spring physics for natural feel
<motion.div
  initial={{ opacity: 0, y: 20 }}
  animate={{ opacity: 1, y: 0 }}
  transition={{ type: "spring", stiffness: 300, damping: 30 }}
>
  {content}
</motion.div>

// Respect user preferences
const shouldReduceMotion = useReducedMotion()
const transition = shouldReduceMotion ? { duration: 0 } : springTransition
```

**Animation Principles:**
- Use for **meaningful transitions** (page changes, state updates)
- Avoid **gratuitous effects** (random floating elements)
- **Performance first**: Use GPU-accelerated properties (transform, opacity)
- **Accessibility**: Respect `prefers-reduced-motion`

### Component Design Patterns
```typescript
// ✅ Good: Distinctive, thoughtful design
<Card className="bg-gradient-to-br from-primary-500 to-primary-700 text-white border-none shadow-2xl">
  <CardHeader className="pb-2">
    <CardTitle className="text-2xl font-display tracking-tight">
      Revenue Overview
    </CardTitle>
  </CardHeader>
  <CardContent>
    <motion.div
      initial={{ scale: 0.95 }}
      animate={{ scale: 1 }}
      transition={{ type: "spring" }}
    >
      {/* Content */}
    </motion.div>
  </CardContent>
</Card>

// ❌ Bad: Generic, stock AI aesthetic
<Card>
  <CardHeader>
    <CardTitle>Revenue Overview</CardTitle>
  </CardHeader>
  <CardContent>
    {/* Content */}
  </CardContent>
</Card>
```

## Development Commands

### Development
```bash
npm run dev              # Start dev server (http://localhost:3000)
npm run build            # Production build
npm run start            # Start production server
npm run lint             # Run ESLint
npm run type-check       # TypeScript type checking
```

### Testing
```bash
# Unit/Integration (Vitest)
npm test                 # Run all Vitest tests
npm test -- --ui         # Interactive test UI
npm test -- --coverage   # Coverage report

# E2E (Playwright)
npx playwright test                      # Run all E2E tests
npx playwright test --grep @critical     # Critical path tests
npx playwright test --grep @feature      # Feature-specific tests
npx playwright test --ui                 # Interactive mode
npx playwright test --debug              # Debug mode
npx playwright codegen http://localhost:3000  # Record new test
```

### Database (Drizzle)
```bash
npm run db:push          # Push schema changes to database
npm run db:studio        # Open Drizzle Studio (database GUI)
npm run db:generate      # Generate migrations
npm run db:migrate       # Run migrations
```

### Redis (Upstash)
- Configure via environment variables
- Use for session storage, rate limiting, caching expensive queries

## Environment Variables

Required `.env.local`:
```bash
# Database
DATABASE_URL=postgresql://...

# Redis
UPSTASH_REDIS_REST_URL=...
UPSTASH_REDIS_REST_TOKEN=...

# Auth (Clerk)
NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY=...
CLERK_SECRET_KEY=...
NEXT_PUBLIC_CLERK_SIGN_IN_URL=/sign-in
NEXT_PUBLIC_CLERK_SIGN_UP_URL=/sign-up

# App
NEXT_PUBLIC_APP_URL=http://localhost:3000
```

## Common Patterns

### Form Handling with Server Actions
```typescript
// Component
"use client"

export function CreateUserForm() {
  const [pending, startTransition] = useTransition()

  async function handleSubmit(formData: FormData) {
    startTransition(async () => {
      const result = await createUserAction(formData)
      if (result.success) {
        toast.success("User created!")
      } else {
        toast.error(result.error)
      }
    })
  }

  return (
    <form action={handleSubmit}>
      <Input name="email" type="email" required />
      <Button type="submit" disabled={pending}>
        {pending ? "Creating..." : "Create User"}
      </Button>
    </form>
  )
}
```

### TanStack Query with Server Actions
```typescript
// Hook
export function useCreateUser() {
  const queryClient = useQueryClient()

  return useMutation({
    mutationFn: async (data: FormData) => {
      const result = await createUserAction(data)
      if (!result.success) throw new Error(result.error)
      return result.data
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['users'] })
    },
  })
}

// Component
const createUser = useCreateUser()
createUser.mutate(formData)
```

### Zustand Store Pattern
```typescript
// /lib/stores/ui-store.ts
import { create } from 'zustand'

interface UIStore {
  theme: 'light' | 'dark'
  sidebarOpen: boolean
  setTheme: (theme: 'light' | 'dark') => void
  toggleSidebar: () => void
}

export const useUIStore = create<UIStore>((set) => ({
  theme: 'light',
  sidebarOpen: true,
  setTheme: (theme) => set({ theme }),
  toggleSidebar: () => set((state) => ({ sidebarOpen: !state.sidebarOpen })),
}))
```

## Workflow Principles (Boris Cherny's Best Practices)

### Plan Mode First
- **Always** start non-trivial tasks in Plan Mode (Shift+Tab ×2)
- Review and iterate on the plan with Glen before implementation
- Once plan is approved, switch to auto-accept mode for execution
- Claude typically one-shots execution with a good plan

### Thinking Mode
- Use Opus 4.5 with thinking mode enabled (already configured in settings.json)
- Say "think harder" or "ultrathink" for complex problems
- Thinking mode improves first-pass quality and reduces iteration cycles

### Verification Loops (2-3x Quality Improvement)
- **Always give Claude ways to verify its work**
- Run tests automatically after changes
- Use browser testing for UI changes
- Self-review against original prompt before completion
- Quality hooks (stop-hook.sh) enforce verification before claiming done

### Shared Knowledge Base
- This CLAUDE.md captures team learnings and standards
- Update this file during code review when patterns emerge
- Use @.claude tags in PRs to capture insights
- Prevents recurring mistakes across projects

### Latest Claude Code Features
- **LSP Tool**: Use for go-to-definition, find references, hover docs
- **Hot Reload**: Skills and commands load immediately without restart
- **Custom Commands**: Use `/verify`, `/review`, `/test-affected`
- **Hooks**: Pre-tool-use, post-tool-use, and stop hooks enforce quality

## Key Reminders

1. **No `any` types** - TypeScript strict mode is non-negotiable
2. **Drizzle, not Prisma** - Use Drizzle ORM for all database operations
3. **Server Actions first** - API routes only for webhooks
4. **Test as you build** - Don't defer testing until the end
5. **Customize ShadCN** - Never ship stock component designs
6. **Tag your tests** - Enable selective test running
7. **Validate everything** - Zod schemas at all data boundaries
8. **AI maintainability** - Clear patterns over clever abstractions
9. **Quality checklist** - Complete the checklist before claiming done
10. **Bold design choices** - Avoid generic AI aesthetics
11. **Address Glen by first name** - Personalize the conversation
12. **Plan before coding** - Use plan mode for all non-trivial tasks
13. **Verify your work** - Use test runs and self-review before completion

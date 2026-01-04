# Claude Code Configuration

This directory contains configurations for Claude Code to assist with Next.js development.

## Structure

```
.claude/
├── README.md              # This file
├── settings.json          # Hooks, permissions, and context info
├── settings.local.json.example  # Template for local customizations
├── rules/                 # Coding standards and guidelines
│   ├── 01-typescript.md
│   ├── 02-nextjs-app-router.md
│   ├── 03-react-patterns.md
│   ├── 04-zustand-state.md
│   ├── 05-react-query.md
│   ├── 06-zod-validation.md
│   ├── 07-tailwind-shadcn.md
│   ├── 08-database.md
│   ├── 09-git-practices.md
│   ├── 10-testing.md
│   └── 11-eslint-config.md
├── commands/              # Slash commands for common tasks
│   ├── component.md       # /component - Create React component
│   ├── api-route.md       # /api-route - Create API route
│   ├── hook.md            # /hook - Create custom hook
│   ├── store.md           # /store - Create Zustand store
│   ├── page.md            # /page - Create Next.js page
│   ├── schema.md          # /schema - Create Zod schema
│   ├── test.md            # /test - Create test file
│   ├── pr.md              # /pr - Create pull request
│   ├── fix-lint.md        # /fix-lint - Fix linting issues
│   └── db-migrate.md      # /db-migrate - Database migration
└── skills/                # Specialized knowledge areas
    ├── nextjs-dev.md      # Next.js development patterns
    ├── typescript-strict.md  # Strict TypeScript usage
    ├── code-review.md     # Code review guidelines
    ├── debugging.md       # Debugging techniques
    └── performance.md     # Performance optimization
```

## Usage

### Rules

Rules are automatically loaded and provide context for coding standards. They guide Claude on:

- TypeScript strict mode practices
- Next.js App Router patterns
- React component patterns
- State management with Zustand
- Data fetching with React Query
- Validation with Zod
- Styling with Tailwind CSS and shadcn/ui
- Database operations with Prisma
- Git workflows
- Testing practices
- ESLint configuration

### Commands

Use slash commands to quickly generate boilerplate:

```
/component Button with variants
/api-route users with CRUD operations
/hook useDebounce for input values
/store auth with login/logout
/page dashboard with stats
/schema user with validation
/test UserList component
/pr for current changes
/fix-lint in src folder
/db-migrate add user role
```

### Skills

Skills provide specialized knowledge that Claude applies when relevant:

- **nextjs-dev**: Next.js specific patterns and best practices
- **typescript-strict**: Strict TypeScript type safety
- **code-review**: Code review checklists and templates
- **debugging**: Debugging techniques and common issues
- **performance**: Performance optimization strategies

### Hooks

Hooks in `settings.json` run automatically:

- **PreToolUse**: Before tool execution
- **PostToolUse**: After tool execution
- **Notification**: When Claude has messages
- **SessionStart**: At session beginning (local only)

### Local Customization

Copy `settings.local.json.example` to `settings.local.json` for local overrides:

```bash
cp .claude/settings.local.json.example .claude/settings.local.json
```

The local file is gitignored and won't be committed.

## Tech Stack Reference

| Technology | Purpose |
|------------|---------|
| Next.js 14+ | Framework (App Router) |
| TypeScript | Language (Strict Mode) |
| Tailwind CSS | Styling |
| shadcn/ui | UI Components |
| Zustand | Client State |
| React Query | Server State |
| Zod | Validation |
| Prisma | Database ORM |
| PostgreSQL | Database |
| Vitest | Testing |
| ESLint | Linting |
| Prettier | Formatting |

## Best Practices Enforced

1. **Server Components First** - Use 'use client' only when needed
2. **Type Safety** - No `any`, explicit return types
3. **Validation** - Zod for runtime validation
4. **Error Handling** - Proper error boundaries and try/catch
5. **Performance** - Proper caching, code splitting
6. **Testing** - Unit tests for logic, integration for flows
7. **Git** - Conventional commits, descriptive PRs

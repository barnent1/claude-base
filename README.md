# claude-base Plugin

Glen Barnhardt's base Claude Code plugin that defines tech stack standards, quality controls, and testing strategy for all fullstack projects.

## Overview

This plugin provides:
- **Tech Stack Standards**: Next.js 15, TypeScript, Drizzle ORM, TanStack Query, Zustand, Vitest, Playwright
- **Quality Control Hooks**: Stop hook blocks completion until all tests pass
- **Custom Commands**: `/verify`, `/review`, `/test-affected` for systematic quality checks
- **Frontend Design Guidance**: Avoid generic AI aesthetics with distinctive, production-grade UI
- **Boris Cherny's Workflow**: Plan mode first, verification loops, thinking mode
- **Latest Claude Code Features**: Hooks, LSP, hot reload, MCP integration

## Installation

### Option 1: Clone to Plugins Directory

```bash
git clone <repo-url> ~/.claude/plugins/claude-base
```

### Option 2: Symlink for Development

```bash
ln -s /path/to/claude-base ~/.claude/plugins/claude-base
```

### Enable the Plugin

Add to your project's `.claude/settings.json`:

```json
{
  "plugins": ["claude-base"]
}
```

Or reload Claude Code: `/config reload`

## Features

### 1. Comprehensive CLAUDE.md

Defines Glen's complete tech stack and coding standards:
- Next.js 15 (App Router), TypeScript strict mode
- PostgreSQL with Drizzle ORM (NOT Prisma)
- TanStack Query for server state, Zustand for client state
- Vitest for unit/integration, Playwright for E2E
- Clerk for authentication (budget-friendly)
- Functional programming patterns
- AI maintainability through clear patterns

### 2. Quality Control Hooks

**Stop Hook** (`hooks/stop-hook.sh`):
- Runs before Claude claims completion
- Checks: TypeScript build, linting, tests, E2E critical path
- Blocks completion if any check fails
- Inspired by Ralph Wiggum plugin

**Pre-Tool-Use Hook** (`hooks/pre-tool-use-hook.sh`):
- Security checks before tool execution
- Prevents API keys/secrets in code
- Warns about dangerous commands (`rm -rf`, `DROP TABLE`)

**Post-Tool-Use Hook** (`hooks/post-tool-use-hook.sh`):
- Auto-formats code with Prettier
- Auto-fixes ESLint issues
- Maintains code quality automatically

### 3. Custom Slash Commands

**`/verify`** - Complete Quality Checklist
```
Runs all verification steps:
- Unit & integration tests
- E2E critical path tests
- TypeScript build
- Linting
- Visual regression (if UI changes)
- Self-review against original prompt
- Browser console check
```

**`/review`** - Self-Review Code
```
Reviews implementation against Glen's requirements:
- Re-reads original prompt
- Checks all files modified
- Identifies missing features
- Validates edge cases, accessibility, performance
- Reports findings and action items
```

**`/test-affected`** - Smart Test Runner
```
Runs tests for affected areas based on changes:
- Analyzes git diff
- Identifies affected features
- Runs relevant test suites (@auth, @checkout, @visual, etc.)
- Always runs @critical tests
```

### 4. Frontend Design Skill

**Automatically triggers** when working on UI/frontend components.

Ensures distinctive, production-grade design:
- Custom color palettes (never stock ShadCN)
- Distinctive typography systems
- Meaningful Framer Motion animations
- Intentional dark mode design
- WCAG AA accessibility minimum
- Domain-specific design guidance

### 5. Testing Strategy

**Tag-Based Organization:**
- `@critical` - Critical user paths (auth, checkout, core features)
- `@auth` - Authentication and authorization flows
- `@checkout` - Payment and checkout flows
- `@admin` - Admin panel features
- `@visual` - Visual regression tests
- `@[feature]` - Feature-specific tags

**Selective Test Running:**
```bash
# Critical path only
npx playwright test --grep @critical

# Feature-specific
npx playwright test --grep @auth

# Multiple related areas
npx playwright test --grep "@checkout|@payment|@cart"

# Visual regression
npx playwright test --grep @visual
```

**Test Development Workflow:**
1. Build feature with dev server: `npm run dev`
2. Record test: `npx playwright codegen http://localhost:3000`
3. Refine test with assertions and tags
4. Run selective tests during development
5. Full suite in CI/CD

### 6. Boris Cherny's Workflow Best Practices

**Plan Mode First:**
- Use Shift+Tab ×2 to enter plan mode for non-trivial tasks
- Review and iterate on plan with Glen before implementation
- Switch to auto-accept mode once plan is approved
- Claude one-shots execution with a good plan

**Thinking Mode:**
- Opus 4.5 with thinking enabled (configured in settings.json)
- Say "think harder" or "ultrathink" for complex problems
- Improves first-pass quality and reduces iteration cycles

**Verification Loops (2-3x Quality Improvement):**
- Always give Claude ways to verify work
- Run tests automatically after changes
- Browser testing for UI
- Self-review against original prompt

**Shared Knowledge Base:**
- CLAUDE.md captures team learnings
- Update during code review
- Use @.claude tags in PRs
- Prevents recurring mistakes

## File Structure

```
claude-base/
├── .claude-plugin/
│   └── plugin.json              # Plugin manifest
├── CLAUDE.md                    # Primary instructions
├── commands/                    # Custom slash commands
│   ├── verify.md                # /verify
│   ├── review.md                # /review
│   └── test-affected.md         # /test-affected
├── hooks/                       # Event handlers
│   ├── stop-hook.sh             # Quality gate
│   ├── pre-tool-use-hook.sh     # Security checks
│   └── post-tool-use-hook.sh    # Auto-formatting
├── skills/                      # Reusable capabilities
│   └── frontend-design/         # Design guidance
│       └── SKILL.md
├── settings.json                # Shared team settings
└── README.md                    # This file
```

## Usage

### Basic Workflow

1. **Start with Plan Mode** (Shift+Tab ×2) for any non-trivial task
2. **Build and test** as you go (test-driven development)
3. **Run `/test-affected`** after making changes
4. **Use `/review`** to self-review against requirements
5. **Run `/verify`** before claiming completion
6. **Stop hook automatically enforces** quality checks

### Making Hooks Executable

After cloning, make hooks executable:

```bash
chmod +x hooks/*.sh
```

### Customization

Glen can customize for specific projects by:
- Adding project-specific commands in `.claude/commands/`
- Creating project-specific skills in `.claude/skills/`
- Overriding settings in project's `.claude/settings.json`
- Adding project-specific hooks in `.claude/hooks/`

## Latest Claude Code Features (2.1.x)

This plugin leverages:
- **Hot Reload**: Skills/commands load immediately without restart
- **Lifecycle Hooks**: Pre-tool-use, post-tool-use, stop hooks
- **LSP Tool**: Code intelligence (go-to-definition, find references)
- **Thinking Mode**: Opus 4.5 with thinking enabled
- **Custom Commands**: Markdown files become slash commands
- **MCP Integration**: Model Context Protocol support

## Tech Stack Reference

### Frontend
- Next.js 15 (App Router)
- TypeScript (strict mode - no `any` types)
- Tailwind CSS
- ShadCN UI (always customized, never stock)
- Framer Motion

### Backend
- Next.js Server Actions (primary)
- API Routes (webhooks only)
- PostgreSQL with Drizzle ORM
- Zod validation at all boundaries

### State Management
- TanStack Query (server state)
- Zustand (client state)
- Upstash Redis (caching)

### Testing
- Vitest (unit/integration)
- Playwright (E2E + visual regression)
- Tag-based test organization

### Authentication
- Clerk (recommended - free tier: 10k MAUs)
- NextAuth.js (alternative - self-hosted)

## Quality Standards

- **TypeScript**: Strict mode, no `any` types
- **Patterns**: Functional programming, component composition
- **Testing**: Unit, integration, E2E, visual regression
- **Accessibility**: WCAG AA minimum
- **Design**: Distinctive, production-grade (no generic AI aesthetics)
- **AI Maintainability**: Clear patterns over clever abstractions

## Contributing

This is Glen's personal plugin. Updates should reflect:
- Learnings from projects
- New best practices discovered
- Tech stack changes
- Quality improvements

Update CLAUDE.md during code reviews with @.claude tags.

## Sources & References

**Boris Cherny's Workflow:**
- [Inside Claude Code: 13 Expert Techniques](https://medium.com/@tentenco/inside-claude-code-13-expert-techniques-from-its-creator-boris-cherny-d03695fa85b1)
- [How Boris Uses Claude Code](https://paddo.dev/blog/how-boris-uses-claude-code/)
- [Boris's Workflow Revealed](https://www.vibesparking.com/en/blog/ai/claude-code/2026-01-04-boris-cheny-claude-code-workflow-revealed/)

**Claude Code Documentation:**
- [Official Changelog](https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md)
- [Skills Documentation](https://code.claude.com/docs/en/skills)
- [Plugins Reference](https://code.claude.com/docs/en/plugins-reference)

**Official Plugins:**
- [Ralph Wiggum Plugin](https://github.com/anthropics/claude-code/tree/main/plugins/ralph-wiggum)
- [Frontend Design Plugin](https://github.com/anthropics/claude-code/tree/main/plugins/frontend-design)
- [All Anthropic Plugins](https://github.com/anthropics/claude-code/tree/main/plugins)

## License

MIT © Glen Barnhardt

---

**Built with ❤️ by Glen Barnhardt**

Incorporating the latest Claude Code features, Boris Cherny's best practices, and quality control inspired by Ralph Wiggum.

# Git Best Practices

## Branch Naming

```
feature/user-authentication
feature/add-payment-flow
fix/login-redirect-loop
fix/cart-total-calculation
refactor/api-error-handling
docs/api-documentation
test/user-service-tests
chore/update-dependencies
```

## Commit Messages

Use Conventional Commits format:

```
<type>(<scope>): <description>

[optional body]

[optional footer(s)]
```

### Types

- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style (formatting, semicolons)
- `refactor`: Code refactoring
- `perf`: Performance improvements
- `test`: Adding/updating tests
- `chore`: Maintenance tasks
- `build`: Build system changes
- `ci`: CI configuration changes

### Examples

```bash
# Feature
feat(auth): add OAuth2 Google login

Implement Google OAuth2 authentication flow using NextAuth.js.
Add callback handling and session management.

Closes #123

# Bug fix
fix(cart): correct total calculation with discounts

The cart total was not accounting for percentage discounts
when multiple items were present.

Fixes #456

# Refactoring
refactor(api): extract common error handling to middleware

Move duplicate try-catch blocks to centralized error handler.
Improves consistency and reduces code duplication.

# Breaking change
feat(api)!: change user endpoint response format

BREAKING CHANGE: User endpoint now returns nested profile object
instead of flat structure. Update client code accordingly.
```

## Git Workflow

### Starting New Work

```bash
# Always start from updated main
git checkout main
git pull origin main

# Create feature branch
git checkout -b feature/my-feature

# Make changes and commit frequently
git add .
git commit -m "feat(scope): description"
```

### Keeping Branch Updated

```bash
# Option 1: Rebase (preferred for cleaner history)
git fetch origin
git rebase origin/main

# Option 2: Merge (when rebase is complex)
git fetch origin
git merge origin/main
```

### Before Pull Request

```bash
# Ensure tests pass
npm run test
npm run lint
npm run type-check

# Squash if many small commits (optional)
git rebase -i HEAD~n

# Push to remote
git push -u origin feature/my-feature
```

## Pull Request Guidelines

### PR Title

Follow conventional commits:
```
feat(auth): implement password reset flow
fix(api): handle null response in user endpoint
```

### PR Description Template

```markdown
## Summary
Brief description of changes and why they were made.

## Changes
- Added password reset endpoint
- Created email template for reset link
- Added rate limiting to prevent abuse

## Testing
- [ ] Unit tests added/updated
- [ ] Integration tests pass
- [ ] Manual testing completed

## Screenshots (if UI changes)
[Add screenshots here]

## Related Issues
Closes #123
```

### PR Best Practices

1. Keep PRs focused and small (< 400 lines ideally)
2. Self-review before requesting review
3. Respond to feedback promptly
4. Don't force push after review starts
5. Squash merge for clean history

## Code Review Guidelines

### As a Reviewer

1. Focus on logic, not style (let linters handle style)
2. Ask questions instead of making demands
3. Provide context for suggestions
4. Approve when ready, don't block on nitpicks
5. Use "nit:" prefix for non-blocking suggestions

### As an Author

1. Explain complex changes in PR description
2. Respond to all comments
3. Mark resolved conversations
4. Don't take feedback personally

## Git Hooks

```json
// package.json with husky + lint-staged
{
  "scripts": {
    "prepare": "husky"
  },
  "lint-staged": {
    "*.{ts,tsx}": [
      "eslint --fix",
      "prettier --write"
    ],
    "*.{json,md}": [
      "prettier --write"
    ]
  }
}
```

```bash
# .husky/pre-commit
npm run lint-staged

# .husky/commit-msg
npx --no -- commitlint --edit $1
```

## Dangerous Commands (Avoid)

```bash
# NEVER do these without explicit permission:
git push --force origin main
git reset --hard origin/main  # on shared branches
git rebase main              # on pushed branches with collaborators

# Instead, use:
git push --force-with-lease  # safer force push
git revert <commit>          # undo commits safely
```

## .gitignore Essentials

```gitignore
# Dependencies
node_modules/
.pnpm-store/

# Build
.next/
out/
dist/
build/

# Environment
.env
.env.local
.env.*.local

# IDE
.idea/
.vscode/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Testing
coverage/
.nyc_output/

# Prisma
prisma/*.db
prisma/*.db-journal

# Logs
*.log
npm-debug.log*
```

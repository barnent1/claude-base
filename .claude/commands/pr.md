# Create Pull Request

Create a well-structured pull request with proper description.

## Instructions

When creating a PR, follow these steps:

1. **Ensure code quality**:
   ```bash
   npm run lint
   npm run type-check
   npm run test
   npm run build
   ```

2. **Review your changes**:
   ```bash
   git status
   git diff main...HEAD
   git log main..HEAD --oneline
   ```

3. **Create PR with structured description**:

```bash
gh pr create --title "type(scope): description" --body "$(cat <<'EOF'
## Summary

Brief description of what this PR does and why.

## Changes

- [ ] Change 1: Description
- [ ] Change 2: Description
- [ ] Change 3: Description

## Type of Change

- [ ] Bug fix (non-breaking change fixing an issue)
- [ ] New feature (non-breaking change adding functionality)
- [ ] Breaking change (fix or feature causing existing functionality to change)
- [ ] Documentation update
- [ ] Refactoring (no functional changes)
- [ ] Performance improvement
- [ ] Test update

## Testing

### Automated Tests
- [ ] Unit tests added/updated
- [ ] Integration tests pass
- [ ] E2E tests pass (if applicable)

### Manual Testing
- [ ] Tested locally
- [ ] Tested in staging (if applicable)
- Steps to test:
  1. Step 1
  2. Step 2

## Screenshots (if UI changes)

| Before | After |
|--------|-------|
| image  | image |

## Checklist

- [ ] My code follows the project style guidelines
- [ ] I have performed a self-review of my code
- [ ] I have commented my code where necessary
- [ ] I have updated the documentation
- [ ] My changes generate no new warnings
- [ ] I have added tests that prove my fix/feature works
- [ ] New and existing unit tests pass locally
- [ ] Any dependent changes have been merged

## Related Issues

Closes #ISSUE_NUMBER

## Additional Notes

Any additional context or notes for reviewers.
EOF
)"
```

## PR Title Conventions

Follow Conventional Commits format:

```
feat(auth): add OAuth2 Google login
fix(cart): correct total calculation
docs(api): update endpoint documentation
refactor(hooks): extract shared logic
test(user): add unit tests for user service
chore(deps): update dependencies
perf(queries): optimize database queries
```

## PR Size Guidelines

- **Small** (< 100 lines): Simple fixes, documentation
- **Medium** (100-400 lines): Feature additions, refactoring
- **Large** (400+ lines): Consider breaking into smaller PRs

## Branch Naming

```
feature/user-authentication
fix/cart-total-bug
refactor/api-handlers
docs/readme-update
test/add-user-tests
```

## Reviewer Assignment

```bash
# Request specific reviewers
gh pr create --reviewer @username1,@username2

# Add labels
gh pr create --label "enhancement" --label "needs-review"

# Assign to yourself
gh pr create --assignee @me
```

## Draft PRs

For work in progress:

```bash
gh pr create --draft --title "WIP: feature description"
```

## After Creating PR

1. **Link to issue** if not done in description
2. **Add appropriate labels**
3. **Request reviews** from relevant team members
4. **Monitor CI checks** and fix any failures
5. **Respond to feedback** promptly

## Example Usage

User: /pr for the authentication feature
User: /pr with screenshots for UI changes
User: /pr as draft for work in progress

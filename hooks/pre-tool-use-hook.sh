#!/bin/bash

# Pre-Tool-Use Hook - Security & Safety Checks
# Runs before any tool execution to prevent security issues and dangerous operations
# Inspired by the security-guidance plugin

# Get tool name and arguments from environment
TOOL_NAME="${CLAUDE_TOOL_NAME:-}"
TOOL_ARGS="${CLAUDE_TOOL_ARGS:-}"

# Security patterns to check for
check_security() {
  # Check for API keys and tokens being added to code
  if echo "$TOOL_ARGS" | grep -iE '(api[_-]?key|secret|token|password|private[_-]?key).*=.*["\047][a-zA-Z0-9]{20,}'; then
    echo "⚠️  WARNING: Potential API key or secret detected in code"
    echo "Do not commit sensitive credentials to the repository"
    echo "Use environment variables (.env.local) instead"
    return 1
  fi

  # Check for dangerous bash commands
  if [ "$TOOL_NAME" = "Bash" ]; then
    if echo "$TOOL_ARGS" | grep -E '(rm\s+-rf\s+/|DROP\s+TABLE|DROP\s+DATABASE|TRUNCATE|DELETE\s+FROM.*WHERE\s+1\s*=\s*1)'; then
      echo "🚨 DANGER: Destructive command detected!"
      echo "Command: $TOOL_ARGS"
      echo "This operation could cause data loss. Please review carefully."
      return 1
    fi
  fi

  return 0
}

# Run security checks
if ! check_security; then
  echo ""
  echo "Security check failed. Proceed with caution."
  echo "If this is intentional, Glen can override by approving the action."
  exit 1
fi

# All checks passed
exit 0

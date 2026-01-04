# ESLint Configuration

## Recommended ESLint Setup

```javascript
// eslint.config.mjs (ESLint 9+ flat config)
import js from '@eslint/js';
import typescript from '@typescript-eslint/eslint-plugin';
import typescriptParser from '@typescript-eslint/parser';
import react from 'eslint-plugin-react';
import reactHooks from 'eslint-plugin-react-hooks';
import nextPlugin from '@next/eslint-plugin-next';
import importPlugin from 'eslint-plugin-import';

export default [
  js.configs.recommended,
  {
    files: ['**/*.{ts,tsx}'],
    languageOptions: {
      parser: typescriptParser,
      parserOptions: {
        project: './tsconfig.json',
        ecmaVersion: 'latest',
        sourceType: 'module',
        ecmaFeatures: {
          jsx: true,
        },
      },
    },
    plugins: {
      '@typescript-eslint': typescript,
      react,
      'react-hooks': reactHooks,
      '@next/next': nextPlugin,
      import: importPlugin,
    },
    rules: {
      // TypeScript
      '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_' }],
      '@typescript-eslint/no-explicit-any': 'error',
      '@typescript-eslint/explicit-function-return-type': ['warn', {
        allowExpressions: true,
        allowTypedFunctionExpressions: true,
      }],
      '@typescript-eslint/consistent-type-imports': ['error', {
        prefer: 'type-imports',
      }],
      '@typescript-eslint/no-floating-promises': 'error',
      '@typescript-eslint/await-thenable': 'error',
      '@typescript-eslint/no-misused-promises': 'error',

      // React
      'react/react-in-jsx-scope': 'off',
      'react/prop-types': 'off',
      'react/jsx-no-target-blank': 'error',
      'react/jsx-key': 'error',
      'react/no-array-index-key': 'warn',
      'react/self-closing-comp': 'error',
      'react/jsx-curly-brace-presence': ['error', { props: 'never', children: 'never' }],

      // React Hooks
      'react-hooks/rules-of-hooks': 'error',
      'react-hooks/exhaustive-deps': 'warn',

      // Next.js
      '@next/next/no-html-link-for-pages': 'error',
      '@next/next/no-img-element': 'error',

      // Imports
      'import/order': ['error', {
        groups: ['builtin', 'external', 'internal', 'parent', 'sibling', 'index', 'type'],
        'newlines-between': 'always',
        alphabetize: { order: 'asc', caseInsensitive: true },
      }],
      'import/no-duplicates': 'error',

      // General
      'no-console': ['warn', { allow: ['warn', 'error'] }],
      'prefer-const': 'error',
      'no-var': 'error',
      eqeqeq: ['error', 'always'],
    },
    settings: {
      react: {
        version: 'detect',
      },
      'import/resolver': {
        typescript: {
          alwaysTryTypes: true,
        },
      },
    },
  },
  {
    ignores: [
      'node_modules/',
      '.next/',
      'out/',
      'dist/',
      'build/',
      '*.config.js',
      '*.config.mjs',
    ],
  },
];
```

## Key Rules Explained

### TypeScript Rules

```typescript
// @typescript-eslint/no-explicit-any
// BAD
function process(data: any) { }

// GOOD
function process(data: unknown) { }
function process<T extends Record<string, unknown>>(data: T) { }

// @typescript-eslint/explicit-function-return-type
// BAD
function getUser(id: string) {
  return db.user.findUnique({ where: { id } });
}

// GOOD
function getUser(id: string): Promise<User | null> {
  return db.user.findUnique({ where: { id } });
}

// @typescript-eslint/consistent-type-imports
// BAD
import { User } from '@/types';

// GOOD
import type { User } from '@/types';
```

### React Rules

```typescript
// react/jsx-key - Always provide keys in lists
// BAD
{items.map((item) => <Item item={item} />)}

// GOOD
{items.map((item) => <Item key={item.id} item={item} />)}

// react/no-array-index-key - Avoid using index as key
// BAD
{items.map((item, index) => <Item key={index} item={item} />)}

// GOOD
{items.map((item) => <Item key={item.id} item={item} />)}

// react/self-closing-comp - Use self-closing tags
// BAD
<Component></Component>

// GOOD
<Component />
```

### Import Organization

```typescript
// Correct import order
// 1. Built-in modules
import { useState, useEffect } from 'react';

// 2. External packages
import { useQuery } from '@tanstack/react-query';
import { z } from 'zod';

// 3. Internal imports (aliases)
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';

// 4. Parent imports
import { Layout } from '../layout';

// 5. Sibling imports
import { helper } from './helper';

// 6. Type imports (separate)
import type { User } from '@/types';
```

## Prettier Configuration

```json
// .prettierrc
{
  "semi": true,
  "singleQuote": true,
  "tabWidth": 2,
  "trailingComma": "es5",
  "printWidth": 100,
  "bracketSpacing": true,
  "arrowParens": "always",
  "endOfLine": "lf",
  "plugins": ["prettier-plugin-tailwindcss"]
}
```

## Scripts

```json
// package.json
{
  "scripts": {
    "lint": "eslint . --ext .ts,.tsx",
    "lint:fix": "eslint . --ext .ts,.tsx --fix",
    "format": "prettier --write \"**/*.{ts,tsx,json,md}\"",
    "format:check": "prettier --check \"**/*.{ts,tsx,json,md}\"",
    "type-check": "tsc --noEmit"
  }
}
```

## VS Code Integration

```json
// .vscode/settings.json
{
  "editor.formatOnSave": true,
  "editor.defaultFormatter": "esbenp.prettier-vscode",
  "editor.codeActionsOnSave": {
    "source.fixAll.eslint": "explicit",
    "source.organizeImports": "never"
  },
  "typescript.preferences.importModuleSpecifier": "non-relative",
  "typescript.suggest.autoImports": true
}
```

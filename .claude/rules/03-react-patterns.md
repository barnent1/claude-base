# React Component Patterns

## Component Structure

```typescript
// Standard component structure
'use client'; // Only if needed

import { useState, useCallback } from 'react';
import { cn } from '@/lib/utils';
import type { ComponentProps } from './types';

interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'primary' | 'secondary' | 'destructive';
  size?: 'sm' | 'md' | 'lg';
  isLoading?: boolean;
  children: React.ReactNode;
}

export function Button({
  variant = 'primary',
  size = 'md',
  isLoading = false,
  children,
  className,
  disabled,
  ...props
}: ButtonProps): JSX.Element {
  return (
    <button
      className={cn(buttonVariants({ variant, size }), className)}
      disabled={disabled || isLoading}
      {...props}
    >
      {isLoading ? <Spinner /> : children}
    </button>
  );
}
```

## Naming Conventions

- Components: `PascalCase` (e.g., `UserProfile`)
- Hooks: `camelCase` with `use` prefix (e.g., `useAuth`)
- Utils: `camelCase` (e.g., `formatDate`)
- Constants: `SCREAMING_SNAKE_CASE` (e.g., `MAX_RETRIES`)
- Files: `kebab-case` (e.g., `user-profile.tsx`)

## Custom Hooks

```typescript
// Hook pattern with proper typing
interface UseAsyncOptions<T> {
  onSuccess?: (data: T) => void;
  onError?: (error: Error) => void;
}

interface UseAsyncReturn<T> {
  data: T | null;
  error: Error | null;
  isLoading: boolean;
  execute: () => Promise<void>;
}

export function useAsync<T>(
  asyncFn: () => Promise<T>,
  options: UseAsyncOptions<T> = {}
): UseAsyncReturn<T> {
  const [state, setState] = useState<{
    data: T | null;
    error: Error | null;
    isLoading: boolean;
  }>({
    data: null,
    error: null,
    isLoading: false,
  });

  const execute = useCallback(async () => {
    setState(s => ({ ...s, isLoading: true, error: null }));
    try {
      const data = await asyncFn();
      setState({ data, error: null, isLoading: false });
      options.onSuccess?.(data);
    } catch (error) {
      const err = error instanceof Error ? error : new Error('Unknown error');
      setState(s => ({ ...s, error: err, isLoading: false }));
      options.onError?.(err);
    }
  }, [asyncFn, options]);

  return { ...state, execute };
}
```

## Compound Components

```typescript
// Compound component pattern
interface CardProps {
  children: React.ReactNode;
  className?: string;
}

function Card({ children, className }: CardProps): JSX.Element {
  return <div className={cn('rounded-lg border bg-card', className)}>{children}</div>;
}

function CardHeader({ children, className }: CardProps): JSX.Element {
  return <div className={cn('p-6 pb-0', className)}>{children}</div>;
}

function CardContent({ children, className }: CardProps): JSX.Element {
  return <div className={cn('p-6', className)}>{children}</div>;
}

Card.Header = CardHeader;
Card.Content = CardContent;

export { Card };
```

## Props Patterns

```typescript
// Polymorphic component
type PolymorphicRef<C extends React.ElementType> = React.ComponentPropsWithRef<C>['ref'];

type PolymorphicComponentProps<C extends React.ElementType, Props = {}> = Props & {
  as?: C;
} & Omit<React.ComponentPropsWithoutRef<C>, keyof Props | 'as'>;

// Render props
interface RenderProps<T> {
  data: T;
  isLoading: boolean;
}

interface DataFetcherProps<T> {
  fetcher: () => Promise<T>;
  children: (props: RenderProps<T>) => React.ReactNode;
}
```

## Event Handlers

```typescript
// Properly typed event handlers
function Form(): JSX.Element {
  const handleSubmit = (e: React.FormEvent<HTMLFormElement>): void => {
    e.preventDefault();
    const formData = new FormData(e.currentTarget);
    // Process form
  };

  const handleChange = (e: React.ChangeEvent<HTMLInputElement>): void => {
    console.log(e.target.value);
  };

  return (
    <form onSubmit={handleSubmit}>
      <input type="text" onChange={handleChange} />
    </form>
  );
}
```

## Ref Forwarding

```typescript
// Properly forwarding refs
const Input = forwardRef<HTMLInputElement, InputProps>(
  function Input({ className, type, ...props }, ref): JSX.Element {
    return (
      <input
        type={type}
        className={cn('flex h-10 w-full rounded-md border', className)}
        ref={ref}
        {...props}
      />
    );
  }
);
```

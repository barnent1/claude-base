# Create Custom Hook

Create a new custom React hook following project conventions.

## Instructions

When creating a custom hook, follow these steps:

1. **Determine hook type and location**:
   - General hooks: `src/hooks/use-${hook-name}.ts`
   - Query hooks: `src/hooks/queries/use-${resource}.ts`
   - Mutation hooks: `src/hooks/mutations/use-${action}-${resource}.ts`

2. **Create the hook file** using appropriate template:

### General Hook Template

```typescript
// src/hooks/use-${hook-name}.ts
import { useState, useCallback, useEffect } from 'react';

interface Use${HookName}Options {
  /** Initial value for the hook */
  initialValue?: string;
  /** Callback when value changes */
  onChange?: (value: string) => void;
}

interface Use${HookName}Return {
  value: string;
  setValue: (value: string) => void;
  reset: () => void;
  isModified: boolean;
}

/**
 * ${Description of what the hook does}
 *
 * @example
 * ```tsx
 * const { value, setValue, reset } = use${HookName}({ initialValue: 'default' });
 * ```
 */
export function use${HookName}(options: Use${HookName}Options = {}): Use${HookName}Return {
  const { initialValue = '', onChange } = options;
  const [value, setValueState] = useState(initialValue);

  const setValue = useCallback(
    (newValue: string) => {
      setValueState(newValue);
      onChange?.(newValue);
    },
    [onChange]
  );

  const reset = useCallback(() => {
    setValueState(initialValue);
  }, [initialValue]);

  return {
    value,
    setValue,
    reset,
    isModified: value !== initialValue,
  };
}
```

### Query Hook Template

```typescript
// src/hooks/queries/use-${resource}.ts
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { ${resource}Keys } from '@/lib/query-keys';
import { fetch${Resource}, fetch${Resource}s } from '@/lib/api/${resource}';
import type { ${Resource}, ${Resource}Filters } from '@/types';

/**
 * Fetch a list of ${resource}s
 */
export function use${Resource}s(filters: ${Resource}Filters = {}) {
  return useQuery({
    queryKey: ${resource}Keys.list(filters),
    queryFn: () => fetch${Resource}s(filters),
  });
}

/**
 * Fetch a single ${resource} by ID
 */
export function use${Resource}(id: string) {
  return useQuery({
    queryKey: ${resource}Keys.detail(id),
    queryFn: () => fetch${Resource}(id),
    enabled: !!id,
  });
}

/**
 * Prefetch a ${resource} for faster navigation
 */
export function usePrefetch${Resource}() {
  const queryClient = useQueryClient();

  return (id: string) => {
    queryClient.prefetchQuery({
      queryKey: ${resource}Keys.detail(id),
      queryFn: () => fetch${Resource}(id),
      staleTime: 5 * 60 * 1000,
    });
  };
}
```

### Mutation Hook Template

```typescript
// src/hooks/mutations/use-create-${resource}.ts
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { ${resource}Keys } from '@/lib/query-keys';
import { create${Resource} } from '@/lib/api/${resource}';
import type { Create${Resource}Input } from '@/types';

interface UseCreate${Resource}Options {
  onSuccess?: () => void;
  onError?: (error: Error) => void;
}

export function useCreate${Resource}(options: UseCreate${Resource}Options = {}) {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: Create${Resource}Input) => create${Resource}(data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ${resource}Keys.lists() });
      options.onSuccess?.();
    },
    onError: (error) => {
      console.error('Failed to create ${resource}:', error);
      options.onError?.(error);
    },
  });
}
```

3. **Add tests** for complex hooks:

```typescript
// src/hooks/use-${hook-name}.test.ts
import { renderHook, act } from '@testing-library/react';
import { describe, it, expect, vi } from 'vitest';
import { use${HookName} } from './use-${hook-name}';

describe('use${HookName}', () => {
  it('initializes with default value', () => {
    const { result } = renderHook(() => use${HookName}());
    expect(result.current.value).toBe('');
  });

  it('initializes with custom value', () => {
    const { result } = renderHook(() => use${HookName}({ initialValue: 'test' }));
    expect(result.current.value).toBe('test');
  });

  it('calls onChange when value changes', () => {
    const onChange = vi.fn();
    const { result } = renderHook(() => use${HookName}({ onChange }));

    act(() => {
      result.current.setValue('new value');
    });

    expect(onChange).toHaveBeenCalledWith('new value');
  });
});
```

## Naming Conventions

- Hook files: `use-${hook-name}.ts` (kebab-case)
- Hook functions: `use${HookName}` (camelCase with 'use' prefix)
- Options interface: `Use${HookName}Options`
- Return interface: `Use${HookName}Return`

## Example Usage

User: /hook debounce for input values
User: /hook query users with filtering
User: /hook mutation create-post

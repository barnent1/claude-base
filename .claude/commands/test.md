# Create Test File

Create tests for components, hooks, or utilities following project conventions.

## Instructions

When creating tests, determine the type and follow the appropriate pattern:

### Component Test

```typescript
// src/components/${component}/${component}.test.tsx
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { ${ComponentName} } from './${component}';

// Mock dependencies if needed
vi.mock('@/hooks/use-something', () => ({
  useSomething: () => ({ data: mockData, isLoading: false }),
}));

describe('${ComponentName}', () => {
  const user = userEvent.setup();
  const defaultProps = {
    // Default props for testing
  };

  beforeEach(() => {
    vi.clearAllMocks();
  });

  describe('rendering', () => {
    it('renders correctly with default props', () => {
      render(<${ComponentName} {...defaultProps} />);

      expect(screen.getByRole('...')).toBeInTheDocument();
    });

    it('renders children correctly', () => {
      render(<${ComponentName} {...defaultProps}>Content</${ComponentName}>);

      expect(screen.getByText('Content')).toBeInTheDocument();
    });

    it('applies custom className', () => {
      render(<${ComponentName} {...defaultProps} className="custom" />);

      expect(screen.getByRole('...')).toHaveClass('custom');
    });
  });

  describe('interactions', () => {
    it('handles click events', async () => {
      const handleClick = vi.fn();
      render(<${ComponentName} {...defaultProps} onClick={handleClick} />);

      await user.click(screen.getByRole('button'));

      expect(handleClick).toHaveBeenCalledTimes(1);
    });

    it('handles form submission', async () => {
      const handleSubmit = vi.fn();
      render(<${ComponentName} {...defaultProps} onSubmit={handleSubmit} />);

      await user.type(screen.getByLabelText('Email'), 'test@example.com');
      await user.click(screen.getByRole('button', { name: /submit/i }));

      await waitFor(() => {
        expect(handleSubmit).toHaveBeenCalledWith(
          expect.objectContaining({ email: 'test@example.com' })
        );
      });
    });
  });

  describe('states', () => {
    it('shows loading state', () => {
      render(<${ComponentName} {...defaultProps} isLoading />);

      expect(screen.getByRole('progressbar')).toBeInTheDocument();
    });

    it('shows error state', () => {
      render(<${ComponentName} {...defaultProps} error="Something went wrong" />);

      expect(screen.getByText('Something went wrong')).toBeInTheDocument();
    });

    it('is disabled when disabled prop is true', () => {
      render(<${ComponentName} {...defaultProps} disabled />);

      expect(screen.getByRole('button')).toBeDisabled();
    });
  });

  describe('accessibility', () => {
    it('has correct aria labels', () => {
      render(<${ComponentName} {...defaultProps} aria-label="Action button" />);

      expect(screen.getByLabelText('Action button')).toBeInTheDocument();
    });

    it('supports keyboard navigation', async () => {
      const handleClick = vi.fn();
      render(<${ComponentName} {...defaultProps} onClick={handleClick} />);

      screen.getByRole('button').focus();
      await user.keyboard('[Enter]');

      expect(handleClick).toHaveBeenCalled();
    });
  });
});
```

### Hook Test

```typescript
// src/hooks/${hook}.test.ts
import { renderHook, act, waitFor } from '@testing-library/react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { ${hookName} } from './${hook}';

describe('${hookName}', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  describe('initialization', () => {
    it('returns initial state', () => {
      const { result } = renderHook(() => ${hookName}());

      expect(result.current.value).toBe(initialValue);
      expect(result.current.isLoading).toBe(false);
    });

    it('accepts initial value', () => {
      const { result } = renderHook(() => ${hookName}({ initialValue: 'custom' }));

      expect(result.current.value).toBe('custom');
    });
  });

  describe('actions', () => {
    it('updates value correctly', () => {
      const { result } = renderHook(() => ${hookName}());

      act(() => {
        result.current.setValue('new value');
      });

      expect(result.current.value).toBe('new value');
    });

    it('resets to initial value', () => {
      const { result } = renderHook(() => ${hookName}({ initialValue: 'initial' }));

      act(() => {
        result.current.setValue('changed');
      });

      act(() => {
        result.current.reset();
      });

      expect(result.current.value).toBe('initial');
    });
  });

  describe('async operations', () => {
    it('handles async fetch', async () => {
      const { result } = renderHook(() => ${hookName}());

      act(() => {
        result.current.fetch();
      });

      expect(result.current.isLoading).toBe(true);

      await waitFor(() => {
        expect(result.current.isLoading).toBe(false);
        expect(result.current.data).toBeDefined();
      });
    });

    it('handles errors', async () => {
      vi.mocked(api.fetch).mockRejectedValueOnce(new Error('Failed'));

      const { result } = renderHook(() => ${hookName}());

      act(() => {
        result.current.fetch();
      });

      await waitFor(() => {
        expect(result.current.error).toBeTruthy();
      });
    });
  });

  describe('callbacks', () => {
    it('calls onChange when value changes', () => {
      const onChange = vi.fn();
      const { result } = renderHook(() => ${hookName}({ onChange }));

      act(() => {
        result.current.setValue('new');
      });

      expect(onChange).toHaveBeenCalledWith('new');
    });
  });
});
```

### React Query Hook Test

```typescript
// src/hooks/queries/${hook}.test.tsx
import { renderHook, waitFor } from '@testing-library/react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { ${hookName} } from './${hook}';
import * as api from '@/lib/api/${resource}';

vi.mock('@/lib/api/${resource}');

function createWrapper() {
  const queryClient = new QueryClient({
    defaultOptions: {
      queries: { retry: false },
    },
  });

  return function Wrapper({ children }: { children: React.ReactNode }) {
    return (
      <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
    );
  };
}

describe('${hookName}', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('fetches data successfully', async () => {
    const mockData = [{ id: '1', name: 'Test' }];
    vi.mocked(api.fetch${Resource}s).mockResolvedValueOnce(mockData);

    const { result } = renderHook(() => ${hookName}(), {
      wrapper: createWrapper(),
    });

    expect(result.current.isLoading).toBe(true);

    await waitFor(() => {
      expect(result.current.isSuccess).toBe(true);
    });

    expect(result.current.data).toEqual(mockData);
  });

  it('handles errors', async () => {
    vi.mocked(api.fetch${Resource}s).mockRejectedValueOnce(new Error('Network error'));

    const { result } = renderHook(() => ${hookName}(), {
      wrapper: createWrapper(),
    });

    await waitFor(() => {
      expect(result.current.isError).toBe(true);
    });

    expect(result.current.error?.message).toBe('Network error');
  });
});
```

### Utility Function Test

```typescript
// src/lib/utils/${util}.test.ts
import { describe, it, expect } from 'vitest';
import { ${functionName} } from './${util}';

describe('${functionName}', () => {
  describe('valid inputs', () => {
    it('handles basic case', () => {
      expect(${functionName}('input')).toBe('expected');
    });

    it.each([
      ['input1', 'expected1'],
      ['input2', 'expected2'],
      ['input3', 'expected3'],
    ])('${functionName}(%s) returns %s', (input, expected) => {
      expect(${functionName}(input)).toBe(expected);
    });
  });

  describe('edge cases', () => {
    it('handles empty input', () => {
      expect(${functionName}('')).toBe('');
    });

    it('handles null/undefined', () => {
      expect(${functionName}(null)).toBeNull();
      expect(${functionName}(undefined)).toBeUndefined();
    });
  });

  describe('error cases', () => {
    it('throws on invalid input', () => {
      expect(() => ${functionName}('invalid')).toThrow('Error message');
    });
  });
});
```

## Test Utilities

Create reusable test utilities in `src/test/`:

```typescript
// src/test/utils.tsx
import { render } from '@testing-library/react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';

export function createTestQueryClient() {
  return new QueryClient({
    defaultOptions: {
      queries: { retry: false },
      mutations: { retry: false },
    },
  });
}

export function renderWithProviders(ui: React.ReactElement) {
  const queryClient = createTestQueryClient();

  return render(
    <QueryClientProvider client={queryClient}>{ui}</QueryClientProvider>
  );
}
```

## Example Usage

User: /test Button component with variants
User: /test useAuth hook
User: /test formatDate utility

# Create Zustand Store

Create a new Zustand store following project conventions.

## Instructions

When creating a Zustand store, follow these steps:

1. **Create the store file** in `src/stores/${store-name}-store.ts`:

```typescript
// src/stores/${store-name}-store.ts
import { create } from 'zustand';
import { devtools, persist } from 'zustand/middleware';
import { immer } from 'zustand/middleware/immer';

// Types
interface ${StoreName}State {
  // State properties
  items: Item[];
  selectedId: string | null;
  isLoading: boolean;
  error: Error | null;
}

interface ${StoreName}Actions {
  // Action methods
  setItems: (items: Item[]) => void;
  addItem: (item: Item) => void;
  updateItem: (id: string, updates: Partial<Item>) => void;
  removeItem: (id: string) => void;
  selectItem: (id: string | null) => void;
  fetchItems: () => Promise<void>;
  reset: () => void;
}

type ${StoreName}Store = ${StoreName}State & ${StoreName}Actions;

// Initial state
const initialState: ${StoreName}State = {
  items: [],
  selectedId: null,
  isLoading: false,
  error: null,
};

// Store
export const use${StoreName}Store = create<${StoreName}Store>()(
  devtools(
    persist(
      immer((set, get) => ({
        ...initialState,

        setItems: (items) => {
          set((state) => {
            state.items = items;
          });
        },

        addItem: (item) => {
          set((state) => {
            state.items.push(item);
          });
        },

        updateItem: (id, updates) => {
          set((state) => {
            const index = state.items.findIndex((item) => item.id === id);
            if (index !== -1) {
              state.items[index] = { ...state.items[index], ...updates };
            }
          });
        },

        removeItem: (id) => {
          set((state) => {
            state.items = state.items.filter((item) => item.id !== id);
            if (state.selectedId === id) {
              state.selectedId = null;
            }
          });
        },

        selectItem: (id) => {
          set((state) => {
            state.selectedId = id;
          });
        },

        fetchItems: async () => {
          set((state) => {
            state.isLoading = true;
            state.error = null;
          });

          try {
            const response = await fetch('/api/items');
            const items = await response.json();
            set((state) => {
              state.items = items;
              state.isLoading = false;
            });
          } catch (error) {
            set((state) => {
              state.error = error instanceof Error ? error : new Error('Unknown error');
              state.isLoading = false;
            });
          }
        },

        reset: () => {
          set(initialState);
        },
      })),
      {
        name: '${store-name}-storage',
        partialize: (state) => ({
          // Only persist specific fields
          selectedId: state.selectedId,
        }),
      }
    ),
    { name: '${StoreName}Store' }
  )
);

// Selectors (for performance optimization)
export const select${StoreName}Items = (state: ${StoreName}Store) => state.items;
export const selectSelected${StoreName} = (state: ${StoreName}Store) =>
  state.items.find((item) => item.id === state.selectedId) ?? null;
export const select${StoreName}Loading = (state: ${StoreName}Store) => state.isLoading;
```

2. **Create selector hooks** for complex derived state:

```typescript
// src/stores/${store-name}-store.ts (continued)
import { useShallow } from 'zustand/react/shallow';

// Derived selector with filtering
export const useFiltered${StoreName}s = (filter: string) => {
  return use${StoreName}Store((state) =>
    state.items.filter((item) =>
      item.name.toLowerCase().includes(filter.toLowerCase())
    )
  );
};

// Multiple values without unnecessary re-renders
export const use${StoreName}Summary = () => {
  return use${StoreName}Store(
    useShallow((state) => ({
      count: state.items.length,
      isLoading: state.isLoading,
      hasError: !!state.error,
    }))
  );
};
```

3. **Usage in components**:

```typescript
// Using the store in a component
'use client';

import { use${StoreName}Store, selectSelected${StoreName} } from '@/stores/${store-name}-store';

export function ${StoreName}List(): JSX.Element {
  // Select only what you need
  const items = use${StoreName}Store((state) => state.items);
  const selectItem = use${StoreName}Store((state) => state.selectItem);

  // Or use selectors
  const selectedItem = use${StoreName}Store(selectSelected${StoreName});

  return (
    <ul>
      {items.map((item) => (
        <li
          key={item.id}
          onClick={() => selectItem(item.id)}
          className={item.id === selectedItem?.id ? 'selected' : ''}
        >
          {item.name}
        </li>
      ))}
    </ul>
  );
}
```

## Store Types

### Auth Store (with persistence)

```typescript
// For authentication state that persists across sessions
persist(
  immer((set) => ({
    // ... store logic
  })),
  {
    name: 'auth-storage',
    partialize: (state) => ({ token: state.token }),
  }
)
```

### UI Store (no persistence)

```typescript
// For UI state like modals, sidebars
// Don't use persist middleware
create<UIStore>()(
  devtools(
    immer((set) => ({
      // ... store logic
    })),
    { name: 'UIStore' }
  )
)
```

### Cart Store (with complex persistence)

```typescript
// For e-commerce cart with expiration
persist(
  immer((set) => ({
    // ... store logic
  })),
  {
    name: 'cart-storage',
    version: 1,
    migrate: (persisted, version) => {
      // Handle migrations between versions
      return persisted;
    },
  }
)
```

## Best Practices

1. Keep stores focused on a single domain
2. Use selectors to prevent unnecessary re-renders
3. Use immer for complex state updates
4. Only persist essential data
5. Use devtools in development
6. Create selector functions for reusable queries
7. Use `useShallow` when selecting multiple values

## Example Usage

User: /store cart with items and checkout flow
User: /store auth with login/logout
User: /store ui for modal and sidebar state

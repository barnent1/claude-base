# Zustand State Management Rules

## Store Structure

```typescript
// stores/auth-store.ts
import { create } from 'zustand';
import { devtools, persist } from 'zustand/middleware';
import { immer } from 'zustand/middleware/immer';

interface User {
  id: string;
  email: string;
  name: string;
}

interface AuthState {
  user: User | null;
  isAuthenticated: boolean;
  isLoading: boolean;
}

interface AuthActions {
  login: (email: string, password: string) => Promise<void>;
  logout: () => void;
  setUser: (user: User | null) => void;
}

type AuthStore = AuthState & AuthActions;

const initialState: AuthState = {
  user: null,
  isAuthenticated: false,
  isLoading: false,
};

export const useAuthStore = create<AuthStore>()(
  devtools(
    persist(
      immer((set, get) => ({
        ...initialState,

        login: async (email, password) => {
          set((state) => {
            state.isLoading = true;
          });

          try {
            const response = await fetch('/api/auth/login', {
              method: 'POST',
              body: JSON.stringify({ email, password }),
            });
            const user = await response.json();

            set((state) => {
              state.user = user;
              state.isAuthenticated = true;
              state.isLoading = false;
            });
          } catch (error) {
            set((state) => {
              state.isLoading = false;
            });
            throw error;
          }
        },

        logout: () => {
          set((state) => {
            state.user = null;
            state.isAuthenticated = false;
          });
        },

        setUser: (user) => {
          set((state) => {
            state.user = user;
            state.isAuthenticated = !!user;
          });
        },
      })),
      { name: 'auth-storage' }
    ),
    { name: 'AuthStore' }
  )
);
```

## Best Practices

### 1. Separate State and Actions

```typescript
// Keep state shape clear
interface TodoState {
  todos: Todo[];
  filter: 'all' | 'active' | 'completed';
}

// Keep actions separate
interface TodoActions {
  addTodo: (text: string) => void;
  toggleTodo: (id: string) => void;
  removeTodo: (id: string) => void;
  setFilter: (filter: TodoState['filter']) => void;
}
```

### 2. Use Selectors for Performance

```typescript
// Create selectors outside component
const selectTodos = (state: TodoStore) => state.todos;
const selectFilter = (state: TodoStore) => state.filter;
const selectFilteredTodos = (state: TodoStore) => {
  const { todos, filter } = state;
  switch (filter) {
    case 'active':
      return todos.filter((t) => !t.completed);
    case 'completed':
      return todos.filter((t) => t.completed);
    default:
      return todos;
  }
};

// Use in component
function TodoList(): JSX.Element {
  // Only re-render when filteredTodos changes
  const filteredTodos = useTodoStore(selectFilteredTodos);
  return <ul>{filteredTodos.map((todo) => <TodoItem key={todo.id} todo={todo} />)}</ul>;
}
```

### 3. Use Shallow for Object Selection

```typescript
import { useShallow } from 'zustand/react/shallow';

// Select multiple values without unnecessary re-renders
function UserInfo(): JSX.Element {
  const { name, email } = useAuthStore(
    useShallow((state) => ({ name: state.user?.name, email: state.user?.email }))
  );

  return (
    <div>
      <p>{name}</p>
      <p>{email}</p>
    </div>
  );
}
```

### 4. Async Actions Pattern

```typescript
interface AsyncState<T> {
  data: T | null;
  isLoading: boolean;
  error: Error | null;
}

interface DataStore extends AsyncState<Data[]> {
  fetchData: () => Promise<void>;
  reset: () => void;
}

export const useDataStore = create<DataStore>((set) => ({
  data: null,
  isLoading: false,
  error: null,

  fetchData: async () => {
    set({ isLoading: true, error: null });
    try {
      const data = await api.fetchData();
      set({ data, isLoading: false });
    } catch (error) {
      set({
        error: error instanceof Error ? error : new Error('Unknown error'),
        isLoading: false,
      });
    }
  },

  reset: () => set({ data: null, isLoading: false, error: null }),
}));
```

### 5. Store Slices for Large Stores

```typescript
// Create slices
const createUserSlice = (set: SetState): UserSlice => ({
  user: null,
  setUser: (user) => set({ user }),
});

const createSettingsSlice = (set: SetState): SettingsSlice => ({
  theme: 'light',
  setTheme: (theme) => set({ theme }),
});

// Combine slices
export const useBoundStore = create<UserSlice & SettingsSlice>((...args) => ({
  ...createUserSlice(...args),
  ...createSettingsSlice(...args),
}));
```

## When to Use Zustand vs React Query

| Scenario | Use |
|----------|-----|
| Server state (API data) | React Query |
| Client-only UI state | Zustand |
| Form state | React Hook Form |
| URL state | Next.js searchParams |
| Auth tokens | Zustand + persist |
| Cart/checkout | Zustand |

# React Query (TanStack Query) Rules

## Setup

```typescript
// providers/query-provider.tsx
'use client';

import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ReactQueryDevtools } from '@tanstack/react-query-devtools';
import { useState } from 'react';

export function QueryProvider({ children }: { children: React.ReactNode }): JSX.Element {
  const [queryClient] = useState(
    () =>
      new QueryClient({
        defaultOptions: {
          queries: {
            staleTime: 60 * 1000, // 1 minute
            gcTime: 5 * 60 * 1000, // 5 minutes (formerly cacheTime)
            retry: 1,
            refetchOnWindowFocus: false,
          },
        },
      })
  );

  return (
    <QueryClientProvider client={queryClient}>
      {children}
      <ReactQueryDevtools initialIsOpen={false} />
    </QueryClientProvider>
  );
}
```

## Query Patterns

### Basic Query

```typescript
// hooks/queries/use-users.ts
import { useQuery } from '@tanstack/react-query';
import { userKeys } from '@/lib/query-keys';
import { fetchUsers, fetchUser } from '@/lib/api/users';
import type { User } from '@/types';

export function useUsers() {
  return useQuery({
    queryKey: userKeys.lists(),
    queryFn: fetchUsers,
  });
}

export function useUser(userId: string) {
  return useQuery({
    queryKey: userKeys.detail(userId),
    queryFn: () => fetchUser(userId),
    enabled: !!userId,
  });
}
```

### Query Key Factory

```typescript
// lib/query-keys.ts
export const userKeys = {
  all: ['users'] as const,
  lists: () => [...userKeys.all, 'list'] as const,
  list: (filters: UserFilters) => [...userKeys.lists(), { filters }] as const,
  details: () => [...userKeys.all, 'detail'] as const,
  detail: (id: string) => [...userKeys.details(), id] as const,
};

export const postKeys = {
  all: ['posts'] as const,
  lists: () => [...postKeys.all, 'list'] as const,
  list: (filters: PostFilters) => [...postKeys.lists(), { filters }] as const,
  details: () => [...postKeys.all, 'detail'] as const,
  detail: (id: string) => [...postKeys.details(), id] as const,
  byUser: (userId: string) => [...postKeys.all, 'user', userId] as const,
};
```

## Mutation Patterns

### Basic Mutation

```typescript
// hooks/mutations/use-create-user.ts
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { userKeys } from '@/lib/query-keys';
import { createUser } from '@/lib/api/users';
import type { CreateUserInput, User } from '@/types';

export function useCreateUser() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: CreateUserInput) => createUser(data),
    onSuccess: (newUser) => {
      // Invalidate and refetch
      queryClient.invalidateQueries({ queryKey: userKeys.lists() });
    },
    onError: (error) => {
      console.error('Failed to create user:', error);
    },
  });
}
```

### Optimistic Updates

```typescript
// hooks/mutations/use-update-todo.ts
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { todoKeys } from '@/lib/query-keys';
import { updateTodo } from '@/lib/api/todos';

export function useUpdateTodo() {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: updateTodo,
    onMutate: async (updatedTodo) => {
      // Cancel outgoing refetches
      await queryClient.cancelQueries({ queryKey: todoKeys.detail(updatedTodo.id) });

      // Snapshot previous value
      const previousTodo = queryClient.getQueryData<Todo>(
        todoKeys.detail(updatedTodo.id)
      );

      // Optimistically update
      queryClient.setQueryData(todoKeys.detail(updatedTodo.id), updatedTodo);

      // Return context with snapshot
      return { previousTodo };
    },
    onError: (err, updatedTodo, context) => {
      // Rollback on error
      if (context?.previousTodo) {
        queryClient.setQueryData(
          todoKeys.detail(updatedTodo.id),
          context.previousTodo
        );
      }
    },
    onSettled: (data, error, variables) => {
      // Always refetch after error or success
      queryClient.invalidateQueries({ queryKey: todoKeys.detail(variables.id) });
    },
  });
}
```

## Infinite Queries

```typescript
// hooks/queries/use-infinite-posts.ts
import { useInfiniteQuery } from '@tanstack/react-query';
import { postKeys } from '@/lib/query-keys';
import { fetchPosts } from '@/lib/api/posts';

export function useInfinitePosts(filters: PostFilters) {
  return useInfiniteQuery({
    queryKey: postKeys.list(filters),
    queryFn: ({ pageParam = 0 }) => fetchPosts({ ...filters, page: pageParam }),
    getNextPageParam: (lastPage, pages) => {
      return lastPage.hasMore ? pages.length : undefined;
    },
    initialPageParam: 0,
  });
}

// Usage in component
function PostList(): JSX.Element {
  const { data, fetchNextPage, hasNextPage, isFetchingNextPage } = useInfinitePosts({});

  return (
    <>
      {data?.pages.map((page, i) => (
        <Fragment key={i}>
          {page.posts.map((post) => (
            <PostCard key={post.id} post={post} />
          ))}
        </Fragment>
      ))}
      <button
        onClick={() => fetchNextPage()}
        disabled={!hasNextPage || isFetchingNextPage}
      >
        {isFetchingNextPage ? 'Loading...' : hasNextPage ? 'Load More' : 'No more posts'}
      </button>
    </>
  );
}
```

## Prefetching

```typescript
// Prefetch on hover
function UserLink({ userId }: { userId: string }): JSX.Element {
  const queryClient = useQueryClient();

  const prefetchUser = () => {
    queryClient.prefetchQuery({
      queryKey: userKeys.detail(userId),
      queryFn: () => fetchUser(userId),
      staleTime: 5 * 60 * 1000,
    });
  };

  return (
    <Link href={`/users/${userId}`} onMouseEnter={prefetchUser}>
      View User
    </Link>
  );
}

// Server-side prefetching (Next.js App Router)
// app/users/[id]/page.tsx
import { dehydrate, HydrationBoundary, QueryClient } from '@tanstack/react-query';
import { userKeys } from '@/lib/query-keys';
import { fetchUser } from '@/lib/api/users';

export default async function UserPage({ params }: { params: { id: string } }) {
  const queryClient = new QueryClient();

  await queryClient.prefetchQuery({
    queryKey: userKeys.detail(params.id),
    queryFn: () => fetchUser(params.id),
  });

  return (
    <HydrationBoundary state={dehydrate(queryClient)}>
      <UserProfile userId={params.id} />
    </HydrationBoundary>
  );
}
```

## Error Handling

```typescript
// Global error handler
const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: (failureCount, error) => {
        if (error instanceof ApiError && error.status === 404) {
          return false; // Don't retry 404s
        }
        return failureCount < 3;
      },
    },
    mutations: {
      onError: (error) => {
        toast.error(error instanceof Error ? error.message : 'An error occurred');
      },
    },
  },
});
```

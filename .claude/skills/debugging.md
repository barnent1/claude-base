# Debugging Skill

Use this skill when diagnosing and fixing issues in the codebase.

## Debugging Approach

### 1. Understand the Problem

- What is the expected behavior?
- What is the actual behavior?
- When did this start happening?
- Is it reproducible consistently?
- What changed recently?

### 2. Gather Information

```bash
# Check recent changes
git log --oneline -20
git diff HEAD~5

# Check for similar issues
grep -r "error pattern" src/

# Check environment
node -v
npm ls | grep packagename
```

### 3. Isolate the Issue

- Identify the minimal reproduction case
- Check if issue exists in isolation
- Binary search through commits if needed

```bash
# Find when issue was introduced
git bisect start
git bisect bad HEAD
git bisect good v1.0.0
# Test each commit, mark good/bad
```

## Common Issue Categories

### Build/Compile Errors

```bash
# Clear caches and rebuild
rm -rf .next node_modules
npm install
npm run build

# Check TypeScript specifically
npm run type-check

# Check for circular dependencies
npx madge --circular src/
```

### Runtime Errors

```typescript
// Add strategic logging
console.log('[DEBUG] Function called with:', { params });
console.log('[DEBUG] State before:', state);
console.log('[DEBUG] State after:', newState);

// Use Error boundaries
<ErrorBoundary fallback={<ErrorUI />}>
  <SuspiciousComponent />
</ErrorBoundary>
```

### React/Next.js Specific

#### Hydration Errors

```typescript
// Common causes:
// 1. Date/time rendering
// BAD
<span>{new Date().toLocaleString()}</span>

// GOOD
const [mounted, setMounted] = useState(false);
useEffect(() => setMounted(true), []);
if (!mounted) return null;
<span>{new Date().toLocaleString()}</span>

// 2. Browser-only APIs
// BAD
const width = window.innerWidth;

// GOOD
const [width, setWidth] = useState(0);
useEffect(() => {
  setWidth(window.innerWidth);
}, []);
```

#### Infinite Re-renders

```typescript
// Check useEffect dependencies
useEffect(() => {
  fetchData(); // If fetchData changes each render...
}, [fetchData]); // This causes infinite loop

// Fix with useCallback
const fetchData = useCallback(() => {
  // ...
}, [/* stable deps */]);

// Or use ref for stable reference
const fetchDataRef = useRef(fetchData);
useEffect(() => {
  fetchDataRef.current = fetchData;
});
```

#### Data Fetching Issues

```typescript
// Debug React Query
const { data, error, isLoading, status, fetchStatus } = useQuery({
  queryKey: ['user', id],
  queryFn: () => fetchUser(id),
});

console.log('[DEBUG] Query state:', { status, fetchStatus, error });

// Check cache
const queryClient = useQueryClient();
console.log('[DEBUG] Cache:', queryClient.getQueryData(['user', id]));
```

### API Route Debugging

```typescript
// app/api/debug/route.ts
export async function POST(request: Request): Promise<NextResponse> {
  try {
    console.log('[API] Headers:', Object.fromEntries(request.headers));
    const body = await request.json();
    console.log('[API] Body:', body);

    // Process request
    const result = await processRequest(body);
    console.log('[API] Result:', result);

    return NextResponse.json(result);
  } catch (error) {
    console.error('[API] Error:', error);
    return NextResponse.json({ error: String(error) }, { status: 500 });
  }
}
```

### Database Issues

```typescript
// Enable Prisma query logging
const prisma = new PrismaClient({
  log: ['query', 'info', 'warn', 'error'],
});

// Check connection
async function checkConnection(): Promise<void> {
  try {
    await prisma.$queryRaw`SELECT 1`;
    console.log('Database connected');
  } catch (error) {
    console.error('Database connection failed:', error);
  }
}
```

### State Management (Zustand)

```typescript
// Debug with middleware
const useStore = create<Store>()(
  devtools(
    subscribeWithSelector((set, get) => ({
      // Store implementation
    })),
    { name: 'StoreName' }
  )
);

// Log state changes
useStore.subscribe(
  (state) => state.user,
  (user) => console.log('[Store] User changed:', user)
);
```

## Debugging Tools

### Browser DevTools

- **Network tab**: Check API calls
- **Console tab**: Check errors and logs
- **React DevTools**: Inspect component tree
- **Performance tab**: Check for slow renders

### VS Code

```json
// .vscode/launch.json
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "node",
      "request": "launch",
      "name": "Debug Next.js",
      "runtimeExecutable": "npm",
      "runtimeArgs": ["run", "dev"],
      "port": 9229,
      "console": "integratedTerminal"
    }
  ]
}
```

### Commands for Quick Diagnosis

```bash
# Check for type errors
npm run type-check

# Check for lint errors
npm run lint

# Run tests
npm run test

# Check bundle size
npm run build && npx @next/bundle-analyzer
```

## Resolution Steps

1. **Identify** the root cause
2. **Write a test** that fails (if applicable)
3. **Fix** the issue
4. **Verify** the test passes
5. **Test** edge cases
6. **Document** if it's a tricky fix
7. **Commit** with descriptive message

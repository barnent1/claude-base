# Performance Optimization Skill

Use this skill when optimizing Next.js application performance.

## Performance Checklist

### Core Web Vitals

- **LCP** (Largest Contentful Paint): < 2.5s
- **FID** (First Input Delay): < 100ms
- **CLS** (Cumulative Layout Shift): < 0.1
- **TTFB** (Time to First Byte): < 600ms

### Quick Wins

1. Use Server Components by default
2. Optimize images with next/image
3. Use next/font for fonts
4. Implement proper caching
5. Code split with dynamic imports

## Optimization Techniques

### Server Components (Default)

```typescript
// Server Component - fetches data directly
export default async function ProductPage({ params }: Props): Promise<JSX.Element> {
  const product = await getProduct(params.id);

  return <ProductDetails product={product} />;
}

// Only add 'use client' when necessary
```

### Image Optimization

```typescript
import Image from 'next/image';

// Always use next/image
<Image
  src="/hero.jpg"
  alt="Hero image"
  width={1200}
  height={600}
  priority // For above-the-fold images
  placeholder="blur"
  blurDataURL={blurUrl}
/>

// For responsive images
<Image
  src="/product.jpg"
  alt="Product"
  fill
  sizes="(max-width: 768px) 100vw, (max-width: 1200px) 50vw, 33vw"
  className="object-cover"
/>
```

### Font Optimization

```typescript
// app/layout.tsx
import { Inter } from 'next/font/google';

const inter = Inter({
  subsets: ['latin'],
  display: 'swap',
  variable: '--font-inter',
});

export default function RootLayout({ children }: Props): JSX.Element {
  return (
    <html lang="en" className={inter.variable}>
      <body>{children}</body>
    </html>
  );
}
```

### Code Splitting

```typescript
import dynamic from 'next/dynamic';

// Lazy load heavy components
const HeavyChart = dynamic(() => import('@/components/heavy-chart'), {
  loading: () => <ChartSkeleton />,
  ssr: false, // Only if component needs browser APIs
});

// Named exports
const Modal = dynamic(
  () => import('@/components/modal').then((mod) => mod.Modal)
);
```

### Caching Strategies

```typescript
// Static page (cached indefinitely)
export const revalidate = false;

// ISR (revalidate every hour)
export const revalidate = 3600;

// Dynamic (no caching)
export const dynamic = 'force-dynamic';

// Per-request caching
async function getData(): Promise<Data> {
  const res = await fetch('https://api.example.com/data', {
    next: { revalidate: 3600 },
  });
  return res.json();
}

// On-demand revalidation
import { revalidatePath, revalidateTag } from 'next/cache';

export async function updateProduct(id: string): Promise<void> {
  await db.product.update({ where: { id }, data: {} });
  revalidateTag('products');
  revalidatePath('/products');
}
```

### React Query Optimization

```typescript
const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 60 * 1000, // 1 minute
      gcTime: 5 * 60 * 1000, // 5 minutes
      refetchOnWindowFocus: false,
    },
  },
});

// Prefetch on hover
function ProductLink({ id }: { id: string }): JSX.Element {
  const queryClient = useQueryClient();

  return (
    <Link
      href={`/products/${id}`}
      onMouseEnter={() => {
        queryClient.prefetchQuery({
          queryKey: ['product', id],
          queryFn: () => fetchProduct(id),
        });
      }}
    >
      View Product
    </Link>
  );
}
```

### Component Optimization

```typescript
// Memoize expensive computations
const expensiveValue = useMemo(() => {
  return items.reduce((acc, item) => acc + item.price, 0);
}, [items]);

// Memoize callbacks
const handleClick = useCallback(() => {
  onClick(id);
}, [id, onClick]);

// Memoize components (use sparingly)
const MemoizedComponent = memo(function MyComponent({ data }: Props): JSX.Element {
  return <div>{data.name}</div>;
});
```

### List Virtualization

```typescript
import { useVirtualizer } from '@tanstack/react-virtual';

function VirtualList({ items }: { items: Item[] }): JSX.Element {
  const parentRef = useRef<HTMLDivElement>(null);

  const virtualizer = useVirtualizer({
    count: items.length,
    getScrollElement: () => parentRef.current,
    estimateSize: () => 50,
  });

  return (
    <div ref={parentRef} className="h-[400px] overflow-auto">
      <div
        className="relative w-full"
        style={{ height: `${virtualizer.getTotalSize()}px` }}
      >
        {virtualizer.getVirtualItems().map((virtualItem) => (
          <div
            key={virtualItem.key}
            className="absolute top-0 left-0 w-full"
            style={{
              height: `${virtualItem.size}px`,
              transform: `translateY(${virtualItem.start}px)`,
            }}
          >
            <ListItem item={items[virtualItem.index]} />
          </div>
        ))}
      </div>
    </div>
  );
}
```

### Bundle Analysis

```bash
# Install analyzer
npm install @next/bundle-analyzer

# next.config.js
const withBundleAnalyzer = require('@next/bundle-analyzer')({
  enabled: process.env.ANALYZE === 'true',
});

module.exports = withBundleAnalyzer({});

# Run analysis
ANALYZE=true npm run build
```

## Measurement

```typescript
// Using web-vitals
import { onCLS, onFID, onLCP, onTTFB } from 'web-vitals';

export function reportWebVitals(): void {
  onCLS(console.log);
  onFID(console.log);
  onLCP(console.log);
  onTTFB(console.log);
}
```

## Common Performance Issues

1. **Large JavaScript bundles**: Use dynamic imports
2. **Unoptimized images**: Use next/image
3. **Blocking requests**: Parallelize data fetching
4. **No caching**: Implement proper cache headers
5. **Client-side data fetching**: Move to Server Components
6. **Unnecessary re-renders**: Memoize appropriately

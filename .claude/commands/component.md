# Create React Component

Create a new React component following project conventions.

## Instructions

When creating a component, follow these steps:

1. **Determine component location**:
   - UI primitives: `src/components/ui/`
   - Feature components: `src/components/[feature]/`
   - Layout components: `src/components/layouts/`
   - Form components: `src/components/forms/`

2. **Create the component file** with this structure:
   ```typescript
   'use client'; // Only if needed (hooks, events, browser APIs)

   import { forwardRef } from 'react';
   import { cn } from '@/lib/utils';
   import type { ComponentProps } from './types';

   interface ${ComponentName}Props extends React.HTMLAttributes<HTMLDivElement> {
     // Define props with JSDoc comments for complex ones
   }

   export const ${ComponentName} = forwardRef<HTMLDivElement, ${ComponentName}Props>(
     function ${ComponentName}({ className, children, ...props }, ref) {
       return (
         <div ref={ref} className={cn('base-classes', className)} {...props}>
           {children}
         </div>
       );
     }
   );
   ```

3. **Create barrel export** in `index.ts`:
   ```typescript
   export { ${ComponentName} } from './${component-name}';
   export type { ${ComponentName}Props } from './${component-name}';
   ```

4. **Add tests** if component has logic:
   ```typescript
   // ${component-name}.test.tsx
   import { render, screen } from '@testing-library/react';
   import { ${ComponentName} } from './${component-name}';

   describe('${ComponentName}', () => {
     it('renders correctly', () => {
       render(<${ComponentName}>Content</${ComponentName}>);
       expect(screen.getByText('Content')).toBeInTheDocument();
     });
   });
   ```

## Naming Conventions

- Component files: `kebab-case.tsx`
- Component names: `PascalCase`
- Props interfaces: `${ComponentName}Props`
- Test files: `${component-name}.test.tsx`

## Example Usage

User: /component Button primary variant

This would create:
- `src/components/ui/button/button.tsx`
- `src/components/ui/button/index.ts`
- `src/components/ui/button/button.test.tsx`

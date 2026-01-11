---
name: Glen's Custom Frontend Design
description: Production-grade UI design avoiding generic AI aesthetics
trigger: frontend, UI, design, component, page, layout, interface, dashboard
---

# Frontend Design Skill

Glen values **distinctive, production-grade UI design** that avoids the generic aesthetics often seen in AI-generated applications.

## Core Principles

### 1. Choose a Bold Design Direction

**NEVER** default to:
- Generic blue (#3B82F6) and gray color schemes
- Stock ShadCN component styles without customization
- Default system fonts
- Minimal white backgrounds with sparse black text

**ALWAYS** consider:
- Glen's project domain (fintech, creative agency, SaaS, e-commerce, etc.)
- Brand personality (bold/energetic, professional/trustworthy, creative/artistic)
- Target audience and their expectations

### 2. Typography System

**Font Selection:**
- **Geometric Sans** (modern SaaS): Inter, DM Sans, Satoshi, Space Grotesk
- **Humanist Sans** (friendly): Nunito, Source Sans, Open Sans, Public Sans
- **Display Fonts** (headlines): Clash Display, Cal Sans, General Sans, Bricolage Grotesque

**Typography Rules:**
- Limit to 2 font families maximum (body + display)
- Create clear hierarchy with size/weight differences (not just 14px vs 16px)
- Use distinctive fonts, not just default system fonts

Example:
```typescript
// tailwind.config.ts
fontFamily: {
  sans: ['Inter', 'system-ui', 'sans-serif'],
  display: ['Clash Display', 'Inter', 'sans-serif'],
}
```

### 3. Color System Customization

**NEVER ship with stock ShadCN colors.** Always customize for the project.

**Palette Types:**
- **Bold/Energetic**: Vibrant primaries (oranges, purples, teals), high contrast
- **Professional/Trustworthy**: Blues, structured grays, subtle accents
- **Creative/Artistic**: Unexpected colors, gradients, duotones

**Required Colors:**
- Primary (brand color, CTAs)
- Accent (highlights, hover states)
- Neutral scale (backgrounds, borders, text)
- Semantic (success, error, warning, info)

Example:
```typescript
// tailwind.config.ts
colors: {
  primary: {
    50: '#fef2f2',
    // ... custom palette
    900: '#7f1d1d',
  },
  accent: {
    // distinctive accent color
  },
}
```

### 4. ShadCN Customization

**ALWAYS customize the default theme:**

```typescript
// components/ui/button.tsx
// DON'T use stock button styles
// DO customize with project-specific design

<Button className="bg-gradient-to-br from-primary-500 to-primary-700
  text-white shadow-2xl hover:shadow-primary-500/50
  transition-all duration-300">
  Click Me
</Button>
```

**Design Token Customization:**
- Border radius (rounded-lg vs rounded-xl vs rounded-2xl)
- Shadow system (subtle vs dramatic)
- Spacing scale
- Animation duration and easing

### 5. Framer Motion Animations

**Use animations purposefully**, not gratuitously.

**Spring Physics for Natural Feel:**
```typescript
import { motion } from 'framer-motion'

<motion.div
  initial={{ opacity: 0, y: 20 }}
  animate={{ opacity: 1, y: 0 }}
  transition={{
    type: "spring",
    stiffness: 300,
    damping: 30
  }}
>
  {content}
</motion.div>
```

**Accessibility - Respect Reduced Motion:**
```typescript
import { useReducedMotion } from 'framer-motion'

const shouldReduceMotion = useReducedMotion()
const transition = shouldReduceMotion
  ? { duration: 0 }
  : { type: "spring", stiffness: 300, damping: 30 }
```

**GPU-Accelerated Properties Only:**
- ✅ Use: `transform`, `opacity`, `filter`
- ❌ Avoid: `width`, `height`, `top`, `left` (causes layout thrashing)

### 6. Dark Mode Design

**Design dark mode intentionally**, not just inverted colors.

**Best Practices:**
- Use true black (#000) sparingly (prefer dark grays: #0a0a0a, #111)
- Reduce color saturation in dark mode
- Increase contrast for readability
- Use subtle borders/dividers (not stark white lines)

### 7. Component Design Patterns

**Cards Example:**
```typescript
// ✅ GOOD: Distinctive, thoughtful design
<Card className="bg-gradient-to-br from-primary-500 to-primary-700
  text-white border-none shadow-2xl hover:shadow-primary-500/50
  transition-all duration-300">
  <CardHeader className="pb-2">
    <CardTitle className="text-2xl font-display tracking-tight">
      Revenue Overview
    </CardTitle>
  </CardHeader>
  <CardContent>
    <motion.div
      initial={{ scale: 0.95 }}
      animate={{ scale: 1 }}
      transition={{ type: "spring" }}
    >
      {/* Content */}
    </motion.div>
  </CardContent>
</Card>

// ❌ BAD: Generic, stock AI aesthetic
<Card>
  <CardHeader>
    <CardTitle>Revenue Overview</CardTitle>
  </CardHeader>
  <CardContent>
    {/* Content */}
  </CardContent>
</Card>
```

### 8. Accessibility Requirements (WCAG AA Minimum)

**Always include:**
- Keyboard navigation (focus states, tab order)
- Screen reader support (ARIA labels, roles, live regions)
- Color contrast (4.5:1 for normal text, 3:1 for large text)
- Focus management (clear focus indicators)
- Error states (clear, helpful error messages)

**Test with:**
- Tab through entire interface
- Use screen reader (VoiceOver, NVDA)
- Check contrast with browser dev tools

## Domain-Specific Guidance

### SaaS Dashboard
- Clean, data-focused layouts
- Subtle gradients and shadows
- Professional color palette (blues, purples)
- Clear information hierarchy

### E-commerce
- Product-focused design
- Trust signals (reviews, security badges)
- Bold CTAs for purchases
- Image-heavy with grid layouts

### Creative Portfolio
- Unique, artistic layouts
- Unexpected color combinations
- Large typography
- Generous white space

### Fintech
- Trust and security visual language
- Professional, conservative colors
- Data visualization emphasis
- Clear, simple interactions

## Implementation Checklist

When building any frontend component, ensure:
- [ ] Custom color palette (not stock ShadCN)
- [ ] Distinctive typography (2 fonts max)
- [ ] Meaningful animations (Framer Motion with spring physics)
- [ ] Dark mode designed intentionally
- [ ] Accessibility tested (keyboard, screen reader, contrast)
- [ ] Responsive design (mobile-first)
- [ ] Performance optimized (GPU-accelerated animations only)
- [ ] Context-aware design (matches project domain)

## Remember

Glen wants **production-grade, distinctive UI** that stands out from generic AI-generated applications. Every design decision should be intentional and contribute to a cohesive visual system.

**When in doubt, ask Glen:**
- "What's the brand personality for this project?"
- "Should this feel bold and energetic, or professional and trustworthy?"
- "Are there any design references or inspirations?"

This skill automatically triggers when working on frontend, UI, design, components, pages, layouts, interfaces, or dashboards.

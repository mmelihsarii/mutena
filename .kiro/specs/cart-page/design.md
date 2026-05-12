# Design Document: Cart Page

## Overview

The Cart Page feature implements a full-page shopping cart view at the `/cart` route, providing users with a comprehensive interface to review and manage their cart items before proceeding to checkout. This design leverages the existing CartContext state management system and maintains visual consistency with the CartDrawer component.

### Key Design Goals

1. **State Management Reuse**: Utilize existing CartContext without introducing new state management
2. **Visual Consistency**: Match CartDrawer and checkout page design patterns
3. **Responsive Layout**: Provide optimal experience across mobile, tablet, and desktop devices
4. **Accessibility**: Ensure keyboard navigation and screen reader support
5. **Performance**: Optimize image loading and minimize re-renders

### Technology Stack

- **Framework**: Next.js 14 App Router
- **Language**: TypeScript (strict mode)
- **Styling**: Tailwind CSS
- **State Management**: React Context (existing CartContext)
- **Image Optimization**: Next.js Image component

## Architecture

### Component Hierarchy

```
app/(shop)/cart/page.tsx (CartPage)
├── Header (variant="solid")
├── Main Content Container
│   ├── Cart Items Section (Left Column - Desktop)
│   │   ├── Empty State (conditional)
│   │   └── Cart Item List
│   │       └── CartItemCard (repeated)
│   │           ├── Product Image (Link)
│   │           ├── Product Info
│   │           │   ├── Title (Link)
│   │           │   ├── Size Display
│   │           │   ├── Unit Price
│   │           │   └── Quantity Controls
│   │           └── Remove Button
│   └── Cart Summary Section (Right Column - Desktop, Sticky)
│       ├── Summary Header
│       ├── Price Breakdown
│       │   ├── Subtotal
│       │   ├── Shipping (Free)
│       │   └── Total
│       └── Checkout Button
```

### State Management Flow

```mermaid
graph TD
    A[CartPage Component] -->|useCart hook| B[CartContext]
    B -->|provides| C[cart state]
    B -->|provides| D[updateQuantity]
    B -->|provides| E[removeFromCart]
    
    C -->|renders| F[Cart Items List]
    C -->|renders| G[Cart Summary]
    
    F -->|user action| D
    F -->|user action| E
    
    D -->|updates| B
    E -->|updates| B
    
    B -->|persists| H[localStorage]
```

### Routing Structure

- **Route**: `/cart`
- **Layout Group**: `(shop)` - includes Header and Footer
- **File Location**: `src/app/(shop)/cart/page.tsx`
- **Route Type**: Client Component (`'use client'`)

## Components and Interfaces

### CartPage Component

**File**: `src/app/(shop)/cart/page.tsx`

**Type**: Client Component

**Responsibilities**:
- Consume CartContext via useCart hook
- Render cart items or empty state
- Handle user interactions (quantity changes, item removal)
- Navigate to checkout or home page

**Props**: None (uses context)

**State**: None (all state from CartContext)

### CartItemCard (Inline Component)

**Responsibilities**:
- Display single cart item with image, title, size, price
- Provide quantity controls (-, quantity, +)
- Provide remove button
- Handle click navigation to product page

**Props**:
```typescript
interface CartItemCardProps {
  item: CartItem;
  onUpdateQuantity: (id: string, size: string, quantity: number) => void;
  onRemove: (id: string, size: string) => void;
}
```

### EmptyCartState (Inline Component)

**Responsibilities**:
- Display empty cart icon and message
- Provide "Alışverişe Başla" button
- Navigate to home page on button click

**Props**: None

### CartSummary (Inline Component)

**Responsibilities**:
- Display subtotal, shipping, and total
- Provide checkout button
- Handle navigation to checkout page

**Props**:
```typescript
interface CartSummaryProps {
  total: number;
  itemCount: number;
  onCheckout: () => void;
}
```

## Data Models

### Existing Types (from CartContext)

```typescript
// From src/lib/cart.ts
interface CartItem {
  id: string;          // Product ID
  slug: string;        // Product URL slug
  title: string;       // Product name
  price: number;       // Unit price in TRY
  image_url: string;   // Product image URL
  size: string;        // Selected size (XS, S, M, L, XL)
  quantity: number;    // Item quantity
}

interface Cart {
  items: CartItem[];   // Array of cart items
  total: number;       // Total price (sum of all items)
  itemCount: number;   // Total quantity (sum of all quantities)
}
```

### CartContext Interface

```typescript
// From src/context/CartContext.tsx
interface CartContextType {
  cart: Cart;
  addToCart: (item: Omit<CartItem, 'quantity'>) => void;
  removeFromCart: (itemId: string, size: string) => void;
  updateQuantity: (itemId: string, size: string, quantity: number) => void;
  clearCart: () => void;
  isCartOpen: boolean;
  openCart: () => void;
  closeCart: () => void;
}
```

### Component-Specific Types

```typescript
// Layout breakpoint types
type LayoutMode = 'mobile' | 'tablet' | 'desktop';

// Button states
type ButtonState = 'idle' | 'hover' | 'disabled';
```

## Testing Strategy

### Unit Testing Approach

This feature is primarily UI-focused with state management handled by the existing CartContext. Property-based testing is **not applicable** because:

1. **UI Rendering**: The cart page is primarily concerned with rendering UI components based on cart state
2. **State Management Delegation**: All cart logic (add, remove, update) is handled by CartContext, which should be tested separately
3. **Navigation and User Interactions**: Testing involves user actions (clicks, navigation) rather than pure functions with universal properties

### Recommended Testing Strategy

**Unit Tests** (using Jest + React Testing Library):

1. **Empty State Rendering**
   - Verify empty cart displays correct message and icon
   - Verify "Alışverişe Başla" button navigates to home page

2. **Cart Items Display**
   - Verify all cart items render with correct data
   - Verify product images, titles, sizes, prices display correctly
   - Verify product links navigate to correct product pages

3. **Quantity Controls**
   - Verify increase button calls updateQuantity with +1
   - Verify decrease button calls updateQuantity with -1
   - Verify quantity reaches zero removes item
   - Verify quantity display shows current value

4. **Item Removal**
   - Verify remove button calls removeFromCart with correct id and size
   - Verify hover state changes button color to red

5. **Cart Summary**
   - Verify subtotal displays cart.total
   - Verify shipping displays "Ücretsiz"
   - Verify total equals subtotal (free shipping)
   - Verify formatPrice utility is used for all prices

6. **Checkout Navigation**
   - Verify "Siparişi Tamamla" button navigates to /checkout
   - Verify button is disabled when cart is empty

7. **Responsive Layout**
   - Verify single-column layout on mobile (< 768px)
   - Verify two-column layout on desktop (>= 1024px)
   - Verify cart summary is sticky on desktop

8. **Accessibility**
   - Verify all buttons have aria-label attributes
   - Verify keyboard navigation works (Tab key)
   - Verify semantic HTML elements are used

**Integration Tests**:

1. **CartContext Integration**
   - Verify cart page correctly subscribes to CartContext updates
   - Verify cart page re-renders when cart state changes
   - Verify cart operations (add, remove, update) reflect in UI

2. **Navigation Integration**
   - Verify navigation to product pages works
   - Verify navigation to checkout works
   - Verify navigation to home page works

**Visual Regression Tests** (optional):
- Snapshot tests for empty state
- Snapshot tests for cart with items
- Snapshot tests for mobile vs desktop layouts

### Test Coverage Goals

- **Unit Test Coverage**: 80%+ for component logic
- **Integration Test Coverage**: Key user flows (view cart → update quantity → checkout)
- **Accessibility**: WCAG 2.1 Level AA compliance (manual testing with screen readers)

## Error Handling

### CartContext Loading States

**Scenario**: CartContext is initializing (loading from localStorage)

**Handling**:
- Component renders immediately with current cart state
- If cart is empty during load, display empty state
- No loading spinner needed (cart loads synchronously from localStorage)

### Missing Product Images

**Scenario**: Product image URL is invalid or fails to load

**Handling**:
- Next.js Image component handles errors automatically
- Fallback to placeholder image via Image component's error handling
- No custom error boundary needed

### Navigation Errors

**Scenario**: Navigation to product page or checkout fails

**Handling**:
- Use Next.js Link component for client-side navigation
- Link component handles navigation errors gracefully
- No custom error handling needed

### CartContext Update Failures

**Scenario**: updateQuantity or removeFromCart fails (edge case)

**Handling**:
- CartContext operations are synchronous and update local state
- localStorage failures are logged to console (handled in cart.ts)
- UI remains functional even if localStorage fails

### Empty Cart Checkout Attempt

**Scenario**: User tries to checkout with empty cart

**Handling**:
- "Siparişi Tamamla" button is disabled when cart.items.length === 0
- Checkout page also validates empty cart and redirects to home

### Invalid Quantity Values

**Scenario**: Quantity becomes negative or non-numeric

**Handling**:
- updateQuantity helper in cart.ts handles quantity <= 0 by removing item
- TypeScript ensures quantity is always a number
- UI buttons prevent invalid input (no manual quantity entry)

### Browser Compatibility

**Scenario**: localStorage is not available (private browsing, old browsers)

**Handling**:
- cart.ts loadCart/saveCart functions handle localStorage errors
- Cart state persists in memory during session
- User can still use cart, but state won't persist across page reloads

## Implementation Details

### Responsive Layout Implementation

**Mobile (< 768px)**:
```tsx
<div className="max-w-7xl mx-auto px-4 py-8">
  <div className="space-y-6">
    {/* Cart Items - Full Width */}
    <div className="space-y-4">
      {/* Cart items render here */}
    </div>
    
    {/* Cart Summary - Full Width */}
    <div className="bg-white rounded-lg shadow-sm p-6">
      {/* Summary content */}
    </div>
  </div>
</div>
```

**Desktop (>= 1024px)**:
```tsx
<div className="max-w-7xl mx-auto px-4 py-12">
  <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
    {/* Cart Items - 2/3 Width */}
    <div className="lg:col-span-2 space-y-4">
      {/* Cart items render here */}
    </div>
    
    {/* Cart Summary - 1/3 Width, Sticky */}
    <div className="lg:col-span-1">
      <div className="bg-white rounded-lg shadow-sm p-6 sticky top-4">
        {/* Summary content */}
      </div>
    </div>
  </div>
</div>
```

### Quantity Control Implementation

```tsx
<div className="flex items-center gap-2 mt-2">
  <button
    onClick={() => updateQuantity(item.id, item.size, item.quantity - 1)}
    className="w-8 h-8 flex items-center justify-center border border-gray-300 rounded hover:bg-gray-100 transition-colors"
    aria-label="Miktarı azalt"
  >
    −
  </button>
  <span className="w-10 text-center text-sm font-medium">{item.quantity}</span>
  <button
    onClick={() => updateQuantity(item.id, item.size, item.quantity + 1)}
    className="w-8 h-8 flex items-center justify-center border border-gray-300 rounded hover:bg-gray-100 transition-colors"
    aria-label="Miktarı artır"
  >
    +
  </button>
</div>
```

### Remove Button Implementation

```tsx
<button
  onClick={() => removeFromCart(item.id, item.size)}
  className="text-gray-400 hover:text-red-500 transition-colors"
  aria-label={`${item.title} ürününü sepetten çıkar`}
>
  <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
  </svg>
</button>
```

### Empty State Implementation

```tsx
<div className="flex flex-col items-center justify-center py-16 text-center">
  <svg className="w-20 h-20 text-gray-300 mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={1.5} d="M16 11V7a4 4 0 00-8 0v4M5 9h14l1 12H4L5 9z" />
  </svg>
  <h2 className="text-2xl font-semibold mb-2">Sepetiniz Boş</h2>
  <p className="text-gray-600 mb-6">Alışverişe başlamak için ürünlerimize göz atın</p>
  <Link
    href="/"
    className="bg-[#8B7355] text-white px-8 py-3 rounded hover:bg-[#6d5940] transition-colors"
  >
    Alışverişe Başla
  </Link>
</div>
```

### Cart Summary Implementation

```tsx
<div className="bg-white rounded-lg shadow-sm p-6 sticky top-4">
  <h2 className="text-xl font-semibold mb-4">Sipariş Özeti</h2>
  
  <div className="space-y-3 mb-6">
    <div className="flex justify-between text-sm">
      <span className="text-gray-600">Ara Toplam:</span>
      <span className="font-medium">{formatPrice(cart.total)}</span>
    </div>
    <div className="flex justify-between text-sm">
      <span className="text-gray-600">Kargo:</span>
      <span className="text-green-600 font-medium">Ücretsiz</span>
    </div>
    <div className="border-t pt-3 flex justify-between text-lg font-bold">
      <span>Toplam:</span>
      <span>{formatPrice(cart.total)}</span>
    </div>
  </div>
  
  <Link
    href="/checkout"
    className={`block w-full text-center py-3 rounded transition-colors ${
      cart.items.length === 0
        ? 'bg-gray-300 text-gray-500 cursor-not-allowed'
        : 'bg-[#8B7355] text-white hover:bg-[#6d5940]'
    }`}
    onClick={(e) => {
      if (cart.items.length === 0) {
        e.preventDefault();
      }
    }}
  >
    Siparişi Tamamla
  </Link>
</div>
```

### Image Optimization

```tsx
<Link href={`/product/${item.slug}`}>
  <Image
    src={item.image_url}
    alt={item.title}
    width={120}
    height={120}
    className="object-cover rounded"
    loading="lazy"
    sizes="(max-width: 768px) 80px, 120px"
  />
</Link>
```

### Accessibility Features

**Keyboard Navigation**:
- All buttons are focusable with Tab key
- Focus visible with default browser outline
- Enter/Space keys trigger button actions

**Screen Reader Support**:
- Descriptive aria-label on all icon buttons
- Semantic HTML (button, nav, main, section)
- Cart count announced in page title

**Touch Targets**:
- Minimum 44x44 pixels for all interactive elements
- Adequate spacing between buttons (gap-2, gap-4)

### Performance Optimizations

1. **Image Loading**:
   - Use Next.js Image component for automatic optimization
   - Lazy loading for images below the fold
   - Responsive image sizes based on viewport

2. **Re-render Prevention**:
   - CartContext uses React.memo for provider value
   - Component only re-renders when cart state changes
   - No unnecessary state in component

3. **Code Splitting**:
   - Page is automatically code-split by Next.js App Router
   - Client component boundary at page level

4. **CSS Optimization**:
   - Tailwind CSS purges unused styles
   - No custom CSS files needed

## Visual Design Specifications

### Color Palette

- **Brand Primary**: `#8B7355` (buttons, links)
- **Brand Hover**: `#6d5940` (button hover state)
- **Success**: `#10b981` (free shipping text)
- **Error**: `#ef4444` (remove button hover)
- **Gray Scale**:
  - `#111827` (headings)
  - `#4b5563` (body text)
  - `#9ca3af` (secondary text)
  - `#e5e7eb` (borders)
  - `#f9fafb` (backgrounds)

### Typography

- **Headings**: `font-semibold` or `font-bold`
- **Body**: `text-sm` or `text-base`
- **Prices**: `font-semibold` or `font-bold`
- **Labels**: `text-sm text-gray-600`

### Spacing

- **Container Padding**: `px-4` (mobile), `px-4` (desktop)
- **Section Spacing**: `py-8` (mobile), `py-12` (desktop)
- **Card Padding**: `p-6`
- **Element Gaps**: `gap-2`, `gap-4`, `gap-8`

### Borders and Shadows

- **Card Shadow**: `shadow-sm`
- **Border Radius**: `rounded` (4px), `rounded-lg` (8px)
- **Border Color**: `border-gray-200` or `border-gray-300`

### Icons

- **Style**: Stroke-based SVG icons (Heroicons style)
- **Size**: `w-5 h-5` (small), `w-6 h-6` (medium), `w-20 h-20` (large)
- **Stroke Width**: `strokeWidth={1.5}` or `strokeWidth={2}`

## Dependencies

### Existing Dependencies (No New Installations)

- **next**: ^14.x (App Router, Image, Link)
- **react**: ^18.x (hooks, context)
- **typescript**: ^5.x (type safety)
- **tailwindcss**: ^3.x (styling)

### Internal Dependencies

- `@/context/CartContext` - Cart state management
- `@/lib/cart` - Cart utility functions (formatPrice, CartItem, Cart types)
- `@/components/Header` - Page header component

## Migration and Rollout

### Implementation Steps

1. **Create Page File**: Create `src/app/(shop)/cart/page.tsx`
2. **Implement Empty State**: Start with empty cart UI
3. **Implement Cart Items List**: Add cart items rendering
4. **Implement Quantity Controls**: Add increase/decrease buttons
5. **Implement Remove Button**: Add item removal
6. **Implement Cart Summary**: Add summary section with totals
7. **Implement Responsive Layout**: Add mobile/desktop layouts
8. **Add Accessibility**: Add aria-labels and keyboard support
9. **Test Integration**: Test with CartContext and navigation
10. **Visual QA**: Verify design consistency with CartDrawer

### Testing Checklist

- [ ] Empty cart displays correct message and button
- [ ] Cart items display with correct data
- [ ] Product images and titles link to product pages
- [ ] Quantity controls update cart correctly
- [ ] Remove button deletes items from cart
- [ ] Cart summary displays correct totals
- [ ] Checkout button navigates to /checkout
- [ ] Checkout button is disabled when cart is empty
- [ ] Mobile layout is single-column
- [ ] Desktop layout is two-column with sticky summary
- [ ] All buttons have aria-labels
- [ ] Keyboard navigation works (Tab key)
- [ ] Screen reader announces cart updates
- [ ] Images load optimally with Next.js Image
- [ ] Page loads in under 2 seconds

### Rollout Plan

**Phase 1: Development**
- Implement cart page component
- Test locally with existing CartContext

**Phase 2: Testing**
- Unit tests for component logic
- Integration tests with CartContext
- Manual accessibility testing

**Phase 3: Deployment**
- Deploy to staging environment
- QA testing on staging
- Deploy to production

**Phase 4: Monitoring**
- Monitor page load performance
- Monitor user navigation patterns (cart → checkout conversion)
- Collect user feedback

### Rollback Plan

If issues are discovered:
1. Cart page is a new route, so rollback is simple (remove page file)
2. CartContext and CartDrawer remain unchanged
3. Users can still use CartDrawer for cart management
4. No database migrations or API changes required

## Future Enhancements

### Potential Improvements (Out of Scope)

1. **Saved for Later**: Allow users to move items to a "saved for later" list
2. **Product Recommendations**: Show related products in cart page
3. **Coupon Codes**: Add promo code input in cart summary
4. **Stock Warnings**: Display low stock warnings for cart items
5. **Estimated Delivery**: Show estimated delivery date in cart summary
6. **Cart Sharing**: Generate shareable cart links
7. **Bulk Actions**: Select multiple items for removal
8. **Cart Analytics**: Track cart abandonment and conversion rates

### Technical Debt Considerations

- **No Technical Debt**: This implementation follows existing patterns and doesn't introduce new dependencies
- **Maintainability**: Component is self-contained and easy to modify
- **Scalability**: Design supports future enhancements without major refactoring

---

**Document Version**: 1.0  
**Last Updated**: 2024  
**Status**: Ready for Implementation

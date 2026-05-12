# Implementation Plan: Cart Page

## Overview

This implementation plan creates a full-page cart view at `/cart` route using TypeScript and Next.js 14 App Router. The implementation leverages the existing CartContext for state management and maintains visual consistency with the CartDrawer component. The page will be responsive, accessible, and optimized for performance.

## Tasks

- [x] 1. Create cart page file structure and basic layout
  - Create `src/app/(shop)/cart/page.tsx` as a client component
  - Import and configure Header component with solid variant
  - Set up main container with responsive grid layout (single-column mobile, two-column desktop)
  - Import CartContext via useCart hook
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 8.1, 8.2_

- [x] 2. Implement empty cart state
  - [x] 2.1 Create EmptyCartState inline component
    - Display cart icon SVG (stroke-based, 80x80 pixels)
    - Add "Sepetiniz Boş" heading with proper typography
    - Add descriptive text "Alışverişe başlamak için ürünlerimize göz atın"
    - Implement "Alışverişe Başla" button with brand colors (#8B7355)
    - Add Link navigation to home page (`/`)
    - _Requirements: 3.1, 3.2, 3.3, 9.1, 9.5_
  
  - [ ]* 2.2 Write unit tests for empty cart state
    - Test empty state renders when cart.items.length === 0
    - Test "Alışverişe Başla" button navigation
    - Test icon and text display correctly

- [x] 3. Implement cart items display
  - [x] 3.1 Create CartItemCard inline component
    - Accept CartItem props (item, onUpdateQuantity, onRemove)
    - Display product image using Next.js Image component (120x120, lazy loading)
    - Wrap image in Link to product detail page (`/product/${item.slug}`)
    - Display product title as clickable link
    - Display size in format "Beden: {size}"
    - Display unit price using formatPrice utility
    - Calculate and display item subtotal (price × quantity)
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 12.1, 12.5_
  
  - [ ]* 3.2 Write unit tests for cart item display
    - Test all cart items render with correct data
    - Test product image and title links navigate correctly
    - Test formatPrice is used for all prices
    - Test size display format

- [x] 4. Implement quantity controls
  - [x] 4.1 Add quantity control UI to CartItemCard
    - Create decrease button with minus icon (−)
    - Create quantity display showing current value
    - Create increase button with plus icon (+)
    - Style buttons with border, rounded corners, hover states
    - Add aria-label attributes for accessibility ("Miktarı azalt", "Miktarı artır")
    - _Requirements: 4.1, 4.5, 8.5, 11.1, 11.2_
  
  - [x] 4.2 Wire quantity controls to CartContext
    - Connect decrease button to updateQuantity(id, size, quantity - 1)
    - Connect increase button to updateQuantity(id, size, quantity + 1)
    - Handle quantity reaching zero (item removal)
    - _Requirements: 4.2, 4.3, 4.4_
  
  - [ ]* 4.3 Write unit tests for quantity controls
    - Test increase button calls updateQuantity with +1
    - Test decrease button calls updateQuantity with -1
    - Test quantity display shows current value
    - Test quantity zero removes item

- [x] 5. Implement item removal
  - [x] 5.1 Add remove button to CartItemCard
    - Create button with trash icon SVG (stroke-based, 20x20)
    - Style with gray color (#9ca3af) and red hover state (#ef4444)
    - Add aria-label for accessibility ("${item.title} ürününü sepetten çıkar")
    - Wire to CartContext.removeFromCart(id, size)
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 9.5, 11.1_
  
  - [ ]* 5.2 Write unit tests for item removal
    - Test remove button calls removeFromCart with correct id and size
    - Test hover state changes button color
    - Test aria-label is descriptive

- [x] 6. Checkpoint - Ensure cart items render and update correctly
  - Ensure all tests pass, ask the user if questions arise.

- [x] 7. Implement cart summary section
  - [x] 7.1 Create CartSummary inline component
    - Accept total, itemCount, onCheckout props
    - Display "Sipariş Özeti" heading
    - Show subtotal row with cart.total formatted
    - Show shipping row with "Ücretsiz" in green text
    - Show total row with bold typography
    - Apply sticky positioning on desktop (sticky top-4)
    - Use white background, rounded corners, shadow-sm
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 8.3, 9.3, 9.4_
  
  - [ ]* 7.2 Write unit tests for cart summary
    - Test subtotal displays cart.total
    - Test shipping displays "Ücretsiz"
    - Test total equals subtotal
    - Test formatPrice is used for all prices
    - Test sticky positioning on desktop

- [x] 8. Implement checkout navigation
  - [x] 8.1 Add checkout button to CartSummary
    - Create "Siparişi Tamamla" button with full width
    - Style with brand colors (#8B7355 background, #6d5940 hover)
    - Disable button when cart.items.length === 0
    - Apply disabled styles (gray background, no pointer)
    - Wire to Link navigation to `/checkout`
    - Prevent navigation when cart is empty
    - _Requirements: 7.1, 7.2, 7.3, 7.4_
  
  - [ ]* 8.2 Write unit tests for checkout navigation
    - Test button navigates to /checkout when cart has items
    - Test button is disabled when cart is empty
    - Test disabled button prevents navigation

- [x] 9. Implement responsive layout
  - [x] 9.1 Configure mobile layout (< 768px)
    - Use single-column layout with space-y-6
    - Stack cart items and summary vertically
    - Apply full-width to both sections
    - Use px-4 padding and py-8 vertical spacing
    - _Requirements: 8.1, 8.4_
  
  - [x] 9.2 Configure desktop layout (>= 1024px)
    - Use CSS Grid with 3 columns (2:1 ratio)
    - Place cart items in lg:col-span-2
    - Place summary in lg:col-span-1
    - Apply gap-8 between columns
    - Use py-12 vertical spacing
    - _Requirements: 8.2, 8.3, 8.4_
  
  - [ ]* 9.3 Write responsive layout tests
    - Test single-column layout on mobile viewport
    - Test two-column layout on desktop viewport
    - Test summary is sticky on desktop

- [x] 10. Add accessibility features
  - [x] 10.1 Enhance semantic HTML and ARIA attributes
    - Use semantic elements (main, section, button)
    - Add aria-label to all icon buttons
    - Ensure focus visibility for keyboard navigation
    - Test Tab key navigation through all interactive elements
    - _Requirements: 11.1, 11.2, 11.3, 11.4_
  
  - [ ]* 10.2 Write accessibility tests
    - Test all buttons have aria-label attributes
    - Test keyboard navigation works (Tab key)
    - Test semantic HTML elements are used
    - Test focus visibility is maintained

- [x] 11. Optimize performance and error handling
  - [x] 11.1 Configure Next.js Image optimization
    - Set loading="lazy" for images below the fold
    - Configure responsive sizes attribute
    - Set width and height for layout stability
    - _Requirements: 12.1, 12.5_
  
  - [x] 11.2 Handle loading and error states
    - Ensure component renders without errors during CartContext initialization
    - Handle missing images via Next.js Image error handling
    - Ensure component re-renders on CartContext updates
    - _Requirements: 10.1, 10.2, 10.3, 10.4_
  
  - [ ]* 11.3 Write integration tests
    - Test cart page subscribes to CartContext updates
    - Test cart page re-renders when cart state changes
    - Test navigation integration (product pages, checkout, home)

- [x] 12. Visual consistency and final polish
  - [x] 12.1 Apply design system styles
    - Use brand colors (#8B7355, #6d5940) for buttons
    - Apply gray scale colors for text and borders
    - Use consistent border radius (rounded, rounded-lg)
    - Apply shadow-sm for card elevation
    - Match typography with checkout page
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_
  
  - [x] 12.2 Verify visual consistency with CartDrawer
    - Compare color scheme with CartDrawer
    - Verify icon style matches (stroke-based SVG)
    - Ensure spacing and typography are consistent
    - _Requirements: 9.1, 9.5_

- [x] 13. Final checkpoint - Ensure all tests pass and feature is complete
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- The implementation uses existing CartContext without creating new state
- No new dependencies are required - all features use existing libraries
- Property-based tests are not applicable for this UI-focused feature
- Unit tests focus on component rendering, user interactions, and navigation
- Integration tests verify CartContext subscription and state updates
- Checkpoints ensure incremental validation at key milestones

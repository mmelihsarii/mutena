# Requirements Document

## Introduction

This document defines the requirements for implementing a full-page cart view at `/cart` route for the Mutenaa e-commerce application. The feature enables users to view, modify, and manage their shopping cart in a dedicated page before proceeding to checkout. The implementation must integrate with the existing CartContext state management and maintain consistency with the current cart drawer UX.

## Glossary

- **Cart_Page**: The full-page view component that displays cart contents at `/cart` route
- **CartContext**: The existing React context that manages cart state (items, total, itemCount)
- **Cart_Drawer**: The existing side panel component that displays cart contents
- **Cart_Item**: A product in the cart with properties: id, slug, title, price, image_url, size, quantity
- **Checkout_Flow**: The process of navigating from cart to checkout page (`/checkout`)
- **Empty_Cart_State**: The UI state displayed when the cart contains zero items
- **Quantity_Control**: UI component allowing users to increase or decrease item quantity
- **Remove_Action**: User action to delete an item from the cart
- **Cart_Summary**: Display section showing subtotal, shipping, and total amount
- **Responsive_Layout**: UI that adapts to mobile, tablet, and desktop screen sizes

## Requirements

### Requirement 1: Cart Page Route

**User Story:** As a user, I want to access a dedicated cart page at `/cart`, so that I can view my cart in a full-page layout.

#### Acceptance Criteria

1. THE Cart_Page SHALL be accessible at the `/cart` route
2. WHEN a user navigates to `/cart`, THE Cart_Page SHALL render within the shop layout group `(shop)`
3. THE Cart_Page SHALL include the Header component with solid variant
4. THE Cart_Page SHALL use the existing CartContext for state management
5. THE Cart_Page SHALL NOT create new cart state or duplicate cart logic

### Requirement 2: Cart Items Display

**User Story:** As a user, I want to see all items in my cart with their details, so that I can review my selections.

#### Acceptance Criteria

1. FOR ALL Cart_Items in CartContext, THE Cart_Page SHALL display the product image, title, size, unit price, quantity, and subtotal
2. THE Cart_Page SHALL display product images with 120x120 pixel dimensions
3. WHEN a user clicks on a product image or title, THE Cart_Page SHALL navigate to the product detail page
4. THE Cart_Page SHALL display size information in the format "Beden: {size}"
5. THE Cart_Page SHALL format all prices using the formatPrice utility function with Turkish Lira symbol

### Requirement 3: Empty Cart State

**User Story:** As a user, I want to see a helpful message when my cart is empty, so that I know what to do next.

#### Acceptance Criteria

1. WHEN the cart contains zero items, THE Cart_Page SHALL display the Empty_Cart_State
2. THE Empty_Cart_State SHALL include a cart icon, "Sepetiniz Boş" heading, and descriptive text
3. THE Empty_Cart_State SHALL include a "Alışverişe Başla" button
4. WHEN a user clicks the "Alışverişe Başla" button, THE Cart_Page SHALL navigate to the home page (`/`)

### Requirement 4: Quantity Management

**User Story:** As a user, I want to change the quantity of items in my cart, so that I can adjust my order.

#### Acceptance Criteria

1. FOR ALL Cart_Items, THE Cart_Page SHALL display a Quantity_Control with decrease button, quantity display, and increase button
2. WHEN a user clicks the decrease button, THE Cart_Page SHALL call CartContext.updateQuantity with quantity reduced by 1
3. WHEN a user clicks the increase button, THE Cart_Page SHALL call CartContext.updateQuantity with quantity increased by 1
4. WHEN quantity reaches zero, THE Cart_Page SHALL remove the item from the cart
5. THE Quantity_Control SHALL display the current quantity as a numeric value between the buttons

### Requirement 5: Item Removal

**User Story:** As a user, I want to remove items from my cart, so that I can delete products I no longer want.

#### Acceptance Criteria

1. FOR ALL Cart_Items, THE Cart_Page SHALL display a Remove_Action button with a trash icon
2. WHEN a user clicks the Remove_Action button, THE Cart_Page SHALL call CartContext.removeFromCart with the item id and size
3. THE Remove_Action button SHALL display a trash icon in gray color
4. WHEN a user hovers over the Remove_Action button, THE button SHALL change color to red

### Requirement 6: Cart Summary

**User Story:** As a user, I want to see the total cost of my cart, so that I know how much I will pay.

#### Acceptance Criteria

1. THE Cart_Page SHALL display a Cart_Summary section with subtotal, shipping cost, and total amount
2. THE Cart_Summary SHALL display the subtotal as the sum of all item subtotals from CartContext.total
3. THE Cart_Summary SHALL display "Ücretsiz" for shipping cost
4. THE Cart_Summary SHALL display the total amount equal to the subtotal (since shipping is free)
5. THE Cart_Summary SHALL format all monetary values using the formatPrice utility function

### Requirement 7: Checkout Navigation

**User Story:** As a user, I want to proceed to checkout from the cart page, so that I can complete my purchase.

#### Acceptance Criteria

1. THE Cart_Page SHALL display a "Siparişi Tamamla" button in the Cart_Summary section
2. WHEN a user clicks the "Siparişi Tamamla" button, THE Cart_Page SHALL navigate to `/checkout`
3. THE "Siparişi Tamamla" button SHALL be disabled when the cart is empty
4. THE "Siparişi Tamamla" button SHALL use the brand color (#8B7355) with hover state (#6d5940)

### Requirement 8: Responsive Design

**User Story:** As a user, I want the cart page to work on all devices, so that I can manage my cart on mobile, tablet, or desktop.

#### Acceptance Criteria

1. THE Cart_Page SHALL use a single-column layout on mobile screens (width < 768px)
2. THE Cart_Page SHALL use a two-column layout on desktop screens (width >= 1024px) with items on the left and Cart_Summary on the right
3. THE Cart_Summary SHALL be sticky on desktop screens with `sticky top-4` positioning
4. THE Cart_Page SHALL be scrollable when content exceeds viewport height
5. FOR ALL interactive elements, THE Cart_Page SHALL provide touch-friendly tap targets (minimum 44x44 pixels)

### Requirement 9: Visual Consistency

**User Story:** As a user, I want the cart page to match the existing design system, so that the experience feels cohesive.

#### Acceptance Criteria

1. THE Cart_Page SHALL use the same color scheme as Cart_Drawer (brand color #8B7355, gray tones)
2. THE Cart_Page SHALL use the same typography and spacing patterns as the checkout page
3. THE Cart_Page SHALL use rounded corners (rounded, rounded-lg) consistent with existing components
4. THE Cart_Page SHALL use shadow-sm for card elevation
5. THE Cart_Page SHALL use the same icon style (stroke-based SVG icons) as Cart_Drawer

### Requirement 10: Loading and Error States

**User Story:** As a developer, I want proper handling of loading and error states, so that the application is robust.

#### Acceptance Criteria

1. WHILE CartContext is loading initial state, THE Cart_Page SHALL render without errors
2. IF CartContext fails to load, THE Cart_Page SHALL display the Empty_Cart_State
3. THE Cart_Page SHALL handle missing product images by using the Next.js Image component's built-in error handling
4. WHEN CartContext updates (add, remove, update), THE Cart_Page SHALL re-render automatically via React context subscription

### Requirement 11: Accessibility

**User Story:** As a user with accessibility needs, I want the cart page to be usable with keyboard and screen readers, so that I can manage my cart independently.

#### Acceptance Criteria

1. FOR ALL interactive buttons, THE Cart_Page SHALL include descriptive aria-label attributes
2. THE Cart_Page SHALL support keyboard navigation with Tab key for all interactive elements
3. THE Cart_Page SHALL use semantic HTML elements (button, nav, main, section)
4. THE Cart_Page SHALL maintain focus visibility for keyboard users
5. THE Cart_Page SHALL announce cart updates to screen readers when items are added or removed

### Requirement 12: Performance

**User Story:** As a user, I want the cart page to load quickly, so that I can review my cart without delay.

#### Acceptance Criteria

1. THE Cart_Page SHALL use Next.js Image component for optimized image loading
2. THE Cart_Page SHALL render as a client component with 'use client' directive
3. THE Cart_Page SHALL avoid unnecessary re-renders by using React context efficiently
4. THE Cart_Page SHALL load in under 2 seconds on a standard broadband connection
5. THE Cart_Page SHALL use lazy loading for product images below the fold

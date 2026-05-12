# Requirements Document

## Introduction

This document specifies the requirements for Day 1 Critical Infrastructure Fixes in the Mutenaa e-commerce application. These fixes address the highest priority technical debt items that block other features and pose security risks. The scope includes database migrations for the page editor, authentication protection for admin routes, price formatting standardization, code deduplication for slug generation, product gallery functionality, and admin image management capabilities.

## Glossary

- **Page_Editor**: The admin interface component that allows administrators to edit page content stored in the database
- **Page_Contents_Table**: Database table storing editable content for pages (home, about, contact)
- **Admin_Panel**: The collection of administrative interfaces accessible under the `/dashboard/*` route pattern
- **Authentication_Middleware**: Server-side code that verifies user session before allowing access to protected routes
- **Price_Formatter**: Utility function that converts numeric price values to Turkish locale format with ₺ symbol
- **Slug_Generator**: Utility function that converts text strings to URL-safe slugs with Turkish character normalization
- **Product_Gallery**: Collection of images associated with a product, stored in the `product_images` table with display order
- **Display_Order**: Numeric field indicating the sequence in which product images should be shown
- **Turkish_Locale**: Number and currency formatting following Turkish conventions (₺1.250,00 format)

## Requirements

### Requirement 1: Page Editor Database Infrastructure

**User Story:** As an administrator, I want the page editor to have proper database storage, so that I can edit and persist page content for the website.

#### Acceptance Criteria

1. THE Database_Migration_System SHALL create a `page_contents` table with columns for page identifier, content sections, and metadata
2. WHEN the PAGE_EDITOR_MIGRATION.sql script is executed, THE Database_Migration_System SHALL create all required tables and indexes
3. THE Database_Migration_System SHALL seed initial data for home page, about page, and contact page
4. WHEN an administrator navigates to `/dashboard/page-editor`, THE Page_Editor SHALL display the editable page content from the Page_Contents_Table
5. WHEN an administrator saves changes in the Page_Editor, THE Page_Editor SHALL persist the updated content to the Page_Contents_Table

### Requirement 2: Admin Panel Authentication Protection

**User Story:** As a system administrator, I want all admin routes to require authentication, so that unauthorized users cannot access administrative functions.

#### Acceptance Criteria

1. WHEN an unauthenticated user attempts to access any route matching `/dashboard/*`, THE Authentication_Middleware SHALL redirect the user to `/login?redirect=/dashboard`
2. WHEN an authenticated user accesses any route matching `/dashboard/*`, THE Authentication_Middleware SHALL allow the request to proceed
3. THE Authentication_Middleware SHALL verify user session using Supabase authentication
4. WHEN a user successfully logs in with a redirect parameter, THE Login_Page SHALL redirect the user to the URL specified in the redirect parameter
5. THE Login_Page SHALL preserve the redirect parameter value through the authentication flow

### Requirement 3: Turkish Currency Price Formatting

**User Story:** As a customer or administrator, I want all prices to display in Turkish Lira format, so that pricing is clear and follows local conventions.

#### Acceptance Criteria

1. THE Price_Formatter SHALL convert numeric price values to Turkish_Locale format with ₺ symbol (example: ₺1.250,00)
2. THE Price_Formatter SHALL use thousands separator (.) and decimal separator (,) according to Turkish_Locale conventions
3. THE Price_Formatter SHALL display exactly two decimal places for all price values
4. WHEN any component renders a product price, THE component SHALL use the Price_Formatter function instead of direct string interpolation
5. THE Price_Formatter SHALL handle null, undefined, and zero values gracefully by returning ₺0,00

### Requirement 4: Slug Generation Consolidation

**User Story:** As a developer, I want a single slug generation function, so that URL slug creation is consistent across the application and code duplication is eliminated.

#### Acceptance Criteria

1. THE Slug_Generator SHALL convert Turkish characters to ASCII equivalents (ğ→g, ü→u, ş→s, ı→i, ö→o, ç→c, Ğ→G, Ü→U, Ş→S, İ→I, Ö→O, Ç→C)
2. THE Slug_Generator SHALL convert uppercase letters to lowercase
3. THE Slug_Generator SHALL replace spaces and special characters with hyphens
4. THE Slug_Generator SHALL remove consecutive hyphens and trim leading/trailing hyphens
5. WHEN any admin form requires slug generation, THE form SHALL use the centralized Slug_Generator function from `src/lib/utils.ts`

### Requirement 5: Product Gallery Display

**User Story:** As a customer, I want to see all product images in the product detail page, so that I can view the product from multiple angles before purchasing.

#### Acceptance Criteria

1. WHEN a product detail page loads, THE Product_Detail_Page SHALL fetch all images from the `product_images` table for that product
2. THE Product_Detail_Page SHALL order gallery images by the Display_Order field in ascending order
3. WHEN the `product_images` table contains images for a product, THE Product_Detail_Page SHALL display all images in the gallery
4. IF the `product_images` table contains no images for a product, THEN THE Product_Detail_Page SHALL display the product main image as a fallback
5. THE Product_Detail_Page SHALL display images in a gallery component that allows customers to view each image

### Requirement 6: Product Image Gallery Management

**User Story:** As an administrator, I want to manage product image galleries in the product edit page, so that I can control which images are displayed and in what order.

#### Acceptance Criteria

1. WHEN an administrator opens the product edit page, THE Product_Edit_Page SHALL fetch and display all existing images from the `product_images` table for that product
2. THE Product_Edit_Page SHALL display the Display_Order number on each gallery image
3. WHEN an administrator clicks the delete button on a gallery image, THE Product_Edit_Page SHALL remove that image from the `product_images` table
4. WHEN an administrator clicks the up arrow on a gallery image, THE Product_Edit_Page SHALL decrease the Display_Order value and swap positions with the previous image
5. WHEN an administrator clicks the down arrow on a gallery image, THE Product_Edit_Page SHALL increase the Display_Order value and swap positions with the next image
6. WHEN an administrator reorders images, THE Product_Edit_Page SHALL update the Display_Order values in the `product_images` table to reflect the new sequence
7. THE Product_Edit_Page SHALL disable the up arrow on the first image and the down arrow on the last image

### Requirement 7: Price Formatter Implementation Location

**User Story:** As a developer, I want the price formatting utility in a standard location, so that it is easily discoverable and maintainable.

#### Acceptance Criteria

1. THE Price_Formatter SHALL be implemented as a function named `formatPrice` in the file `src/lib/utils.ts`
2. THE Price_Formatter SHALL accept a numeric price parameter and return a formatted string
3. THE Price_Formatter SHALL be exported for use throughout the application

### Requirement 8: Slug Generator Implementation Location

**User Story:** As a developer, I want the slug generation utility in a standard location, so that it is easily discoverable and maintainable.

#### Acceptance Criteria

1. THE Slug_Generator SHALL be implemented as a function named `generateSlug` in the file `src/lib/utils.ts`
2. THE Slug_Generator SHALL accept a string parameter and return a URL-safe slug string
3. THE Slug_Generator SHALL be exported for use throughout the application

### Requirement 9: Price Formatter Integration

**User Story:** As a developer, I want all price displays to use the centralized formatter, so that price formatting is consistent across the application.

#### Acceptance Criteria

1. THE ProductGrid component SHALL use the Price_Formatter for all price displays
2. THE ProductCard component SHALL use the Price_Formatter for all price displays
3. THE Product_Detail_Page (`product/[slug]/page.tsx`) SHALL use the Price_Formatter for all price displays
4. THE Collection_Detail_Page (`collections/[slug]/page.tsx`) SHALL use the Price_Formatter for all price displays
5. THE Admin_Products_Page (`dashboard/products/page.tsx`) SHALL use the Price_Formatter for all price displays
6. THE Cart_Page (`cart/page.tsx`) SHALL use the Price_Formatter for all price displays
7. THE Checkout_Page (`checkout/page.tsx`) SHALL use the Price_Formatter for all price displays

### Requirement 10: Slug Generator Integration

**User Story:** As a developer, I want all slug generation to use the centralized function, so that slug creation is consistent and duplicate code is removed.

#### Acceptance Criteria

1. THE Collections_Admin_Page (`dashboard/collections/page.tsx`) SHALL use the centralized Slug_Generator and remove any local slug generation code
2. THE Product_New_Page (`dashboard/products/new/page.tsx`) SHALL use the centralized Slug_Generator and remove any local slug generation code
3. THE Product_Edit_Page (`dashboard/products/[id]/page.tsx`) SHALL use the centralized Slug_Generator and remove any local slug generation code

## Success Criteria

The Day 1 Critical Infrastructure Fixes are complete when:

1. The Page_Editor is functional and administrators can edit homepage content through the `/dashboard/page-editor` interface
2. All routes under `/dashboard/*` require authentication and redirect unauthenticated users to the login page
3. All price displays throughout the application show the ₺ symbol with Turkish locale formatting
4. Slug generation uses a single centralized function across all admin forms
5. Product detail pages display multiple images from the product gallery with proper ordering
6. Administrators can view, delete, and reorder product images in the product edit interface

## Notes

- **Estimated Implementation Time**: 6 hours total
- **Priority**: Critical - blocks other features and addresses security vulnerabilities
- **Dependencies**: Supabase database access, existing authentication system
- **Risk**: Admin panel is currently accessible without authentication, posing a security risk

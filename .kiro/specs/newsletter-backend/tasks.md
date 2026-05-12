# Implementation Plan: Newsletter Backend

## Overview

This implementation plan converts the newsletter backend design into discrete coding tasks. The system will create a Supabase database table, implement a Next.js API route with validation and rate limiting, and integrate with the existing Footer component to provide real-time feedback to users.

**Implementation Language:** TypeScript

**Key Components:**
- Supabase migration for newsletter_subscribers table
- API route with Zod validation and rate limiting
- TypeScript types for database and API
- Footer component updates with state management
- Error handling and user feedback UI

## Tasks

- [x] 1. Create database schema and types
  - [x] 1.1 Create Supabase migration file for newsletter_subscribers table
    - Create migration file: `mutenaa/src/lib/supabase/migrations/010_create_newsletter_subscribers.sql`
    - Define table with id (UUID), email (VARCHAR 255), subscribed_at (TIMESTAMPTZ), created_at (TIMESTAMPTZ)
    - Add UNIQUE constraint on email field
    - Create index on email field for performance
    - Add RLS policies: allow INSERT for anon, allow SELECT for admin only
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 7.3, 7.4_
  
  - [x] 1.2 Add TypeScript types for newsletter_subscribers
    - Update or create types file with Database interface extension
    - Add newsletter_subscribers table types (Row, Insert, Update)
    - Define NewsletterSubscriber type
    - _Requirements: 9.1, 9.4_

- [x] 2. Implement validation and API types
  - [x] 2.1 Create Zod validation schema
    - Create validation schema file or add to existing validation utilities
    - Define newsletterSubscribeSchema with email validation rules
    - Add email format validation, min/max length, trim and lowercase transformation
    - Export NewsletterSubscribeInput type
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 9.2_
  
  - [x] 2.2 Define API request and response types
    - Create or update API types file
    - Define NewsletterSubscribeRequest interface
    - Define NewsletterSubscribeSuccess interface
    - Define NewsletterSubscribeError interface with error codes
    - Define NewsletterSubscribeResponse union type
    - _Requirements: 9.2, 9.3_

- [x] 3. Implement rate limiting utility
  - [x] 3.1 Create rate limiter module
    - Create rate limiter utility file
    - Implement in-memory rate limit tracking with Map
    - Define RateLimitEntry interface (count, resetTime)
    - Implement checkRateLimit function with 5 requests per minute limit
    - Add cleanup logic for expired entries
    - _Requirements: 7.6_
  
  - [ ]* 3.2 Write unit tests for rate limiter
    - Test first request passes
    - Test 5th request passes
    - Test 6th request fails with rate limit
    - Test rate limit resets after 1 minute
    - Test different IPs have separate limits
    - _Requirements: 7.6_

- [x] 4. Checkpoint - Verify foundation components
  - Ensure all tests pass, ask the user if questions arise.

- [x] 5. Implement API route handler
  - [x] 5.1 Create API route file structure
    - Create file: `mutenaa/src/app/api/newsletter/subscribe/route.ts`
    - Import necessary dependencies (Supabase client, Zod schema, rate limiter)
    - Set up route handler function signature
    - _Requirements: 4.1, 4.2_
  
  - [x] 5.2 Implement request validation and rate limiting
    - Extract IP address from request headers
    - Check rate limit before processing
    - Return 429 response if rate limit exceeded
    - Parse and validate request body with Zod schema
    - Return 400 response with validation errors if invalid
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5, 2.6, 4.5, 7.6_
  
  - [x] 5.3 Implement database insertion logic
    - Initialize Supabase client
    - Attempt to insert normalized email into newsletter_subscribers table
    - Handle successful insertion (return 201 with data)
    - Handle duplicate email error (return 409 with specific message)
    - Handle database errors (return 500 with generic message)
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 4.3, 4.4, 4.6, 4.7_
  
  - [x] 5.4 Implement error handling and logging
    - Add try-catch wrapper for entire handler
    - Log errors to console with timestamp and context
    - Sanitize email addresses in logs (mask domain)
    - Return consistent error response structure
    - Never expose internal error details to client
    - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 7.1, 7.2, 7.5_
  
  - [x] 5.5 Implement response formatting
    - Format success response with email and subscribedAt timestamp
    - Ensure timestamp is in ISO 8601 format
    - Return consistent JSON structure for all responses
    - Add appropriate HTTP status codes
    - _Requirements: 4.4, 4.8, 8.3_
  
  - [ ]* 5.6 Write unit tests for API route
    - Test valid email submission returns 201
    - Test invalid email format returns 400
    - Test duplicate email returns 409
    - Test rate limit exceeded returns 429
    - Test missing email field returns 400
    - Test email normalization (trim and lowercase)
    - _Requirements: 2.1, 2.5, 2.6, 3.1, 4.4, 4.5, 4.6, 7.6_

- [x] 6. Checkpoint - Verify API functionality
  - Ensure all tests pass, ask the user if questions arise.

- [x] 7. Update Footer component
  - [x] 7.1 Add state management to Footer component
    - Open `mutenaa/src/components/Footer.tsx`
    - Define NewsletterFormState interface
    - Add useState hook for form state (email, isLoading, message, messageType)
    - Initialize state with default values
    - _Requirements: 5.1, 5.7, 5.8, 9.5_
  
  - [x] 7.2 Implement form submission handler
    - Create handleSubmit async function
    - Prevent default form submission
    - Set loading state and clear previous messages
    - Make POST request to /api/newsletter/subscribe
    - Parse JSON response
    - _Requirements: 5.1, 5.2_
  
  - [x] 7.3 Implement success handling
    - Check if response indicates success
    - Clear email input field on success
    - Display success message
    - Set 5-second timeout to clear success message
    - _Requirements: 5.3, 5.7_
  
  - [x] 7.4 Implement error handling
    - Handle duplicate email error with specific message
    - Handle validation errors with error details
    - Handle server errors with generic message
    - Keep email field populated on error
    - Display error messages to user
    - _Requirements: 5.4, 5.5, 5.6, 5.8_
  
  - [x] 7.5 Update JSX with loading states and feedback UI
    - Add disabled state to submit button during loading
    - Add loading indicator (spinner or text)
    - Add conditional rendering for success/error messages
    - Style messages appropriately (green for success, red for error)
    - Bind form inputs to state
    - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6_
  
  - [ ]* 7.6 Write component tests for Footer
    - Test form submission disables button
    - Test success message displays for 5 seconds
    - Test error message displays and persists
    - Test email field clears on success
    - Test email field persists on error
    - Test loading state shows during request
    - _Requirements: 5.1, 5.2, 5.3, 5.7, 5.8_

- [x] 8. Code quality and cleanup
  - [x] 8.1 Remove console.log statements and commented code
    - Search for and remove any console.log statements in production code
    - Remove any commented-out code
    - Ensure no debug statements remain
    - _Requirements: 10.1, 10.2_
  
  - [x] 8.2 Add JSDoc comments and improve code documentation
    - Add JSDoc comments to exported functions
    - Ensure meaningful variable and function names
    - Follow project's existing code style and conventions
    - _Requirements: 10.3, 10.4, 10.5_
  
  - [x] 8.3 Verify type safety across all components
    - Ensure all functions have proper TypeScript types
    - Verify no 'any' types are used
    - Check that Supabase client is properly typed
    - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

- [x] 9. Final checkpoint - End-to-end verification
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- The implementation uses TypeScript throughout for type safety
- Rate limiting is implemented in-memory (consider Redis for production scale)
- RLS policies ensure data security at the database level
- All error responses follow a consistent structure for easier client handling
- Email addresses are normalized (lowercase + trim) before storage to prevent duplicates
- The Footer component provides immediate user feedback for better UX

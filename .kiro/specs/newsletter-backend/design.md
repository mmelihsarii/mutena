# Newsletter Backend Implementation - Design Document

## Overview

Newsletter Backend Implementation sistemi, e-ticaret sitesinin footer bölümünde bulunan newsletter formundan gelen e-posta adreslerini güvenli bir şekilde Supabase veritabanında saklayan, duplicate kontrolü yapan ve kullanıcıya anında geri bildirim sağlayan tam bir backend sistemidir.

### Sistem Bileşenleri

1. **Database Layer**: Supabase PostgreSQL tablosu (newsletter_subscribers)
2. **API Layer**: Next.js 14 API Route (/api/newsletter/subscribe)
3. **Frontend Layer**: Footer component ile entegrasyon
4. **Validation Layer**: E-posta format ve duplicate kontrolü
5. **Security Layer**: RLS policies, rate limiting, input sanitization

### Teknik Stack

- **Database**: Supabase PostgreSQL
- **Backend**: Next.js 14 App Router API Routes
- **Language**: TypeScript (strict mode)
- **Client**: Supabase SSR client
- **Validation**: Zod schema validation

## Architecture

### System Architecture

```mermaid
graph TD
    A[Footer Component] -->|POST /api/newsletter/subscribe| B[API Route Handler]
    B -->|Validate Input| C[Zod Schema Validator]
    C -->|Valid| D[Rate Limiter]
    C -->|Invalid| E[400 Bad Request]
    D -->|Pass| F[Supabase Client]
    D -->|Fail| G[429 Too Many Requests]
    F -->|Insert| H[(newsletter_subscribers)]
    H -->|Success| I[201 Created]
    H -->|Duplicate| J[409 Conflict]
    H -->|Error| K[500 Internal Error]
    I -->|Response| A
    J -->|Response| A
    K -->|Response| A
    E -->|Response| A
    G -->|Response| A
```

### Data Flow

1. **User Input**: Kullanıcı footer formuna e-posta adresini girer
2. **Client Validation**: Frontend'de temel format kontrolü
3. **API Request**: POST request /api/newsletter/subscribe endpoint'ine gönderilir
4. **Server Validation**: Zod schema ile detaylı validasyon
5. **Rate Limiting**: IP bazlı rate limit kontrolü (5 req/min)
6. **Database Operation**: Supabase'e insert işlemi
7. **Response**: Başarı/hata mesajı kullanıcıya gösterilir

### Security Architecture

```mermaid
graph LR
    A[Client Request] --> B[Rate Limiter]
    B --> C[Input Sanitization]
    C --> D[Zod Validation]
    D --> E[Supabase RLS]
    E --> F[Database]
```

## Components and Interfaces

### 1. Database Schema

**Table: newsletter_subscribers**

```sql
CREATE TABLE newsletter_subscribers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) NOT NULL UNIQUE,
  subscribed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_newsletter_subscribers_email ON newsletter_subscribers(email);
```

**RLS Policies:**
- INSERT: Anonim kullanıcılar insert yapabilir (API route üzerinden)
- SELECT: Sadece admin rolüne sahip kullanıcılar okuyabilir
- UPDATE/DELETE: Hiçbir kullanıcı yapamaz (immutable data)

### 2. TypeScript Types

**Database Types (types.ts'e eklenecek):**

```typescript
export interface Database {
  public: {
    Tables: {
      // ... existing tables
      newsletter_subscribers: {
        Row: {
          id: string
          email: string
          subscribed_at: string
          created_at: string
        }
        Insert: {
          id?: string
          email: string
          subscribed_at?: string
          created_at?: string
        }
        Update: {
          id?: string
          email?: string
          subscribed_at?: string
          created_at?: string
        }
      }
    }
  }
}

export type NewsletterSubscriber = Database['public']['Tables']['newsletter_subscribers']['Row']
```

**API Types:**

```typescript
// Request payload
export interface NewsletterSubscribeRequest {
  email: string
}

// Success response
export interface NewsletterSubscribeSuccess {
  success: true
  message: string
  data: {
    email: string
    subscribedAt: string
  }
}

// Error response
export interface NewsletterSubscribeError {
  success: false
  error: string
  code: 'VALIDATION_ERROR' | 'DUPLICATE_EMAIL' | 'RATE_LIMIT_EXCEEDED' | 'INTERNAL_ERROR'
  details?: string[]
}

export type NewsletterSubscribeResponse = NewsletterSubscribeSuccess | NewsletterSubscribeError
```

### 3. API Route Implementation

**File: /api/newsletter/subscribe/route.ts**

**Endpoint:** POST /api/newsletter/subscribe

**Request:**
```json
{
  "email": "user@example.com"
}
```

**Success Response (201):**
```json
{
  "success": true,
  "message": "Bültenimize başarıyla abone oldunuz!",
  "data": {
    "email": "user@example.com",
    "subscribedAt": "2024-01-15T10:30:00.000Z"
  }
}
```

**Error Responses:**

**400 Bad Request (Validation Error):**
```json
{
  "success": false,
  "error": "Geçersiz e-posta formatı",
  "code": "VALIDATION_ERROR",
  "details": ["E-posta adresi geçerli bir format olmalıdır"]
}
```

**409 Conflict (Duplicate):**
```json
{
  "success": false,
  "error": "Bu e-posta adresi zaten kayıtlı",
  "code": "DUPLICATE_EMAIL"
}
```

**429 Too Many Requests:**
```json
{
  "success": false,
  "error": "Çok fazla istek gönderdiniz. Lütfen 1 dakika sonra tekrar deneyin.",
  "code": "RATE_LIMIT_EXCEEDED"
}
```

**500 Internal Server Error:**
```json
{
  "success": false,
  "error": "Bir hata oluştu. Lütfen daha sonra tekrar deneyin.",
  "code": "INTERNAL_ERROR"
}
```

### 4. Validation Schema

**Zod Schema:**

```typescript
import { z } from 'zod'

export const newsletterSubscribeSchema = z.object({
  email: z
    .string()
    .min(1, 'E-posta adresi gereklidir')
    .email('Geçerli bir e-posta adresi giriniz')
    .max(255, 'E-posta adresi çok uzun')
    .transform(val => val.toLowerCase().trim())
})

export type NewsletterSubscribeInput = z.infer<typeof newsletterSubscribeSchema>
```

### 5. Rate Limiter

**Implementation:**

```typescript
interface RateLimitEntry {
  count: number
  resetTime: number
}

const rateLimitMap = new Map<string, RateLimitEntry>()

function checkRateLimit(ip: string): boolean {
  const now = Date.now()
  const limit = rateLimitMap.get(ip)
  const maxRequests = 5
  const windowMs = 60 * 1000 // 1 dakika

  if (!limit || now > limit.resetTime) {
    rateLimitMap.set(ip, {
      count: 1,
      resetTime: now + windowMs
    })
    return true
  }

  if (limit.count >= maxRequests) {
    return false
  }

  limit.count++
  return true
}
```

### 6. Footer Component Updates

**State Management:**

```typescript
interface NewsletterFormState {
  email: string
  isLoading: boolean
  message: string | null
  messageType: 'success' | 'error' | null
}
```

**Component Logic:**

```typescript
const [formState, setFormState] = useState<NewsletterFormState>({
  email: '',
  isLoading: false,
  message: null,
  messageType: null
})

const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
  e.preventDefault()
  
  setFormState(prev => ({ ...prev, isLoading: true, message: null }))
  
  try {
    const response = await fetch('/api/newsletter/subscribe', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: formState.email })
    })
    
    const data = await response.json()
    
    if (data.success) {
      setFormState({
        email: '',
        isLoading: false,
        message: data.message,
        messageType: 'success'
      })
      
      // 5 saniye sonra mesajı temizle
      setTimeout(() => {
        setFormState(prev => ({ ...prev, message: null, messageType: null }))
      }, 5000)
    } else {
      setFormState(prev => ({
        ...prev,
        isLoading: false,
        message: data.error,
        messageType: 'error'
      }))
    }
  } catch (error) {
    setFormState(prev => ({
      ...prev,
      isLoading: false,
      message: 'Bir hata oluştu. Lütfen daha sonra tekrar deneyin.',
      messageType: 'error'
    }))
  }
}
```

## Data Models

### Newsletter Subscriber Model

```typescript
interface NewsletterSubscriber {
  id: string                    // UUID, primary key
  email: string                 // VARCHAR(255), unique, not null
  subscribed_at: string         // TIMESTAMPTZ, ISO 8601 format
  created_at: string            // TIMESTAMPTZ, ISO 8601 format
}
```

**Constraints:**
- `id`: Auto-generated UUID
- `email`: Unique constraint, case-insensitive comparison
- `subscribed_at`: Automatically set to current timestamp on insert
- `created_at`: Automatically set to current timestamp on insert

**Indexes:**
- Primary key index on `id`
- Unique index on `email` (case-insensitive)

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Email Format Validation

*For any* submitted email string, the validation service SHALL accept it if and only if it matches RFC 5322 email format (contains @, has domain, valid characters).

**Validates: Requirements 2.1, 2.2, 2.3, 2.4**

### Property 2: Email Normalization Idempotence

*For any* email address, normalizing it (trim + lowercase) multiple times SHALL produce the same result as normalizing it once.

**Validates: Requirements 2.5, 2.6**

### Property 3: Duplicate Prevention

*For any* email address that already exists in the database, attempting to insert it again SHALL result in a 409 Conflict response, regardless of case differences.

**Validates: Requirements 3.1, 3.2, 3.3, 3.4**

### Property 4: Successful Subscription Response

*For any* valid and unique email address, a successful subscription SHALL return HTTP 201 status with the normalized email and ISO 8601 timestamp.

**Validates: Requirements 4.3, 4.4, 8.3**

### Property 5: Rate Limiting Enforcement

*For any* IP address, making more than 5 requests within a 1-minute window SHALL result in HTTP 429 status for subsequent requests until the window resets.

**Validates: Requirements 7.6**

### Property 6: Input Sanitization

*For any* input containing SQL injection patterns or XSS attempts, the validation layer SHALL reject the input before it reaches the database layer.

**Validates: Requirements 7.1, 7.2**

### Property 7: Timestamp Immutability

*For any* newsletter subscriber record, the subscribed_at timestamp SHALL be set exactly once at creation time and SHALL NOT be modifiable afterward.

**Validates: Requirements 8.1, 8.2, 8.4**

### Property 8: Error Response Consistency

*For any* error condition (validation, duplicate, rate limit, server error), the API SHALL return a JSON response with consistent structure containing success: false, error message, and error code.

**Validates: Requirements 4.5, 4.6, 4.7, 4.8, 6.4**

## Error Handling

### Error Categories

1. **Validation Errors (400)**
   - Invalid email format
   - Missing email field
   - Email too long (>255 chars)
   - Empty or whitespace-only email

2. **Duplicate Errors (409)**
   - Email already exists in database
   - Case-insensitive duplicate detection

3. **Rate Limit Errors (429)**
   - Too many requests from same IP
   - 5 requests per minute limit exceeded

4. **Server Errors (500)**
   - Database connection failure
   - Supabase client error
   - Unexpected runtime errors

### Error Handling Strategy

**Client-Side:**
- Display user-friendly error messages
- Keep form data on error (except success)
- Clear error messages after 5 seconds
- Disable submit button during loading

**Server-Side:**
- Log all errors with timestamp and context
- Never expose internal error details to client
- Use structured error codes for client handling
- Sanitize email addresses in logs (mask domain)

**Database-Side:**
- RLS policies prevent unauthorized access
- Unique constraint prevents duplicates at DB level
- Parameterized queries prevent SQL injection

### Error Logging Format

```typescript
interface ErrorLog {
  timestamp: string
  level: 'error' | 'warn' | 'info'
  code: string
  message: string
  context?: {
    ip?: string
    email?: string  // masked: user@***
    endpoint: string
  }
}
```

## Testing Strategy

### Unit Tests

**API Route Tests:**
- Valid email submission returns 201
- Invalid email format returns 400
- Duplicate email returns 409
- Rate limit exceeded returns 429
- Database error returns 500
- Request without email field returns 400
- Email with whitespace is trimmed
- Email is converted to lowercase

**Validation Tests:**
- Valid email formats pass validation
- Invalid email formats fail validation
- Email normalization works correctly
- Zod schema rejects invalid inputs

**Rate Limiter Tests:**
- First request passes
- 5th request passes
- 6th request fails with 429
- Rate limit resets after 1 minute
- Different IPs have separate limits

**Frontend Tests:**
- Form submission disables button
- Success message displays for 5 seconds
- Error message displays and persists
- Email field clears on success
- Email field persists on error
- Loading state shows during request

### Property-Based Tests

Property-based testing is NOT applicable for this feature because:

1. **Infrastructure Integration**: The system primarily tests integration with Supabase (external service), not pure logic
2. **Side Effects**: Newsletter subscription is a side-effect operation (database insert) with no meaningful return value to verify universal properties
3. **Simple CRUD**: The core operation is a simple database insert with validation, better suited for example-based tests
4. **Rate Limiting**: Rate limiting behavior is time-dependent and stateful, not suitable for property-based testing

Instead, we will use:
- **Example-based unit tests** for validation logic and API responses
- **Integration tests** for database operations with Supabase
- **Mock-based tests** for rate limiting behavior

### Integration Tests

**Database Integration:**
- Migration creates table correctly
- RLS policies work as expected
- Unique constraint prevents duplicates
- Indexes improve query performance
- Admin users can read subscribers
- Anonymous users can insert subscribers

**End-to-End Tests:**
- Complete flow from form to database
- Error handling across all layers
- Rate limiting in production-like environment

### Test Configuration

**Test Framework:** Jest + React Testing Library
**Minimum Coverage:** 80% for all new code
**Test Files:**
- `route.test.ts` - API route tests
- `validation.test.ts` - Zod schema tests
- `rate-limiter.test.ts` - Rate limiting tests
- `Footer.test.tsx` - Component tests

**Test Tags:**
- Unit tests: `@unit`
- Integration tests: `@integration`
- E2E tests: `@e2e`


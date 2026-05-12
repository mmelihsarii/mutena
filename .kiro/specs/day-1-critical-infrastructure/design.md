# Design Document: Day 1 Critical Infrastructure

## Overview

This design document specifies the technical implementation for six critical infrastructure components in the Mutenaa e-commerce application. These components address high-priority technical debt that blocks other features and poses security risks. The design covers database migrations for the page editor, authentication middleware for admin routes, price formatting standardization, slug generation consolidation, product gallery display functionality, and admin image management capabilities.

### Goals

1. **Database Infrastructure**: Establish a robust CMS system for editable page content
2. **Security**: Protect all admin routes with authentication middleware
3. **Consistency**: Standardize price formatting across the application using Turkish locale
4. **Code Quality**: Eliminate code duplication in slug generation
5. **User Experience**: Enable product gallery display for customers
6. **Admin Functionality**: Provide image management capabilities for product galleries

### Non-Goals

- Advanced CMS features (versioning, workflows, multi-language)
- Role-based access control beyond admin/non-admin
- Price calculation or discount logic
- SEO optimization for slugs
- Image optimization or CDN integration
- Bulk image operations

## Architecture

### System Context

```mermaid
graph TB
    Customer[Customer Browser]
    Admin[Admin Browser]
    NextJS[Next.js Application]
    Supabase[(Supabase Database)]
    Storage[Supabase Storage]
    
    Customer -->|View Products| NextJS
    Admin -->|Manage Content| NextJS
    NextJS -->|Auth Check| Supabase
    NextJS -->|Query Data| Supabase
    NextJS -->|Upload Images| Storage
    
    subgraph "Critical Infrastructure"
        Middleware[Auth Middleware]
        PageEditor[Page Editor]
        PriceFormatter[Price Formatter]
        SlugGenerator[Slug Generator]
        Gallery[Product Gallery]
    end
    
    NextJS --> Middleware
    NextJS --> PageEditor
    NextJS --> PriceFormatter
    NextJS --> SlugGenerator
    NextJS --> Gallery

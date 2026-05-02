# Mimari Kurallar

> AI asistanlar: Yeni özellik eklerken bu dosyadaki yapıyı bozmadan geliştirme yap.
> Mevcut pattern'den sapma yapmadan önce bu dosyayı oku.

---

## Klasör Yapısı

```
mutenaa/
├── src/
│   ├── app/
│   │   ├── (shop)/              # Müşteri vitrini — URL'e yansımaz
│   │   │   ├── layout.tsx       # Shop layout (boş, header/footer sayfalarda)
│   │   │   ├── page.tsx         # Ana sayfa /
│   │   │   ├── collections/
│   │   │   │   ├── page.tsx     # /collections
│   │   │   │   └── [slug]/
│   │   │   │       └── page.tsx # /collections/[slug]
│   │   │   └── product/
│   │   │       └── [slug]/
│   │   │           └── page.tsx # /product/[slug]
│   │   │
│   │   ├── (admin)/             # Admin paneli — URL'e yansımaz
│   │   │   ├── layout.tsx       # Sidebar + auth kontrolü
│   │   │   └── dashboard/
│   │   │       ├── page.tsx     # /dashboard
│   │   │       ├── products/
│   │   │       │   ├── page.tsx         # /dashboard/products
│   │   │       │   ├── new/page.tsx     # /dashboard/products/new
│   │   │       │   └── [id]/page.tsx    # /dashboard/products/[id]
│   │   │       ├── collections/
│   │   │       │   ├── page.tsx                    # /dashboard/collections
│   │   │       │   └── [id]/products/page.tsx      # koleksiyon-ürün ilişkisi
│   │   │       └── orders/
│   │   │           └── page.tsx         # /dashboard/orders (YAPILACAK)
│   │   │
│   │   ├── api/                 # Route handlers
│   │   │   └── products/
│   │   │       ├── route.ts     # GET /api/products
│   │   │       └── [slug]/
│   │   │           └── route.ts # GET /api/products/[slug]
│   │   │
│   │   ├── login/page.tsx       # /login
│   │   ├── layout.tsx           # Root layout (HTML, body, fontlar)
│   │   └── globals.css
│   │
│   ├── components/              # Paylaşılan UI bileşenleri
│   │   ├── Header.tsx           # Ana sayfa header (şeffaf → beyaz)
│   │   ├── HeaderProduct.tsx    # Ürün/koleksiyon sayfaları header
│   │   ├── HeroSection.tsx
│   │   ├── ProductGrid.tsx
│   │   ├── VideoSection.tsx
│   │   ├── Footer.tsx
│   │   ├── ImageUpload.tsx      # Tek görsel yükleme
│   │   ├── MultiImageUpload.tsx # Çoklu görsel yükleme (sıralı)
│   │   └── CategoryImageUpload.tsx
│   │
│   └── lib/
│       └── supabase/
│           ├── client.ts        # Browser-side Supabase client
│           ├── server.ts        # Server-side Supabase client
│           ├── middleware.ts    # Auth middleware
│           └── types.ts         # TypeScript tip tanımları
│
├── public/
│   └── images/                  # Statik görseller (placeholder vb.)
│
└── docs/                        # Bu klasör — AI bağlam dosyaları
```

---

## Route Group Kuralı

`(shop)` ve `(admin)` route grupları **kesinlikle birbirinden izole** tutulur.

- Müşteri Navbar/Footer'ı `(admin)` layout'una **asla** girmez
- Admin Sidebar'ı `(shop)` layout'una **asla** girmez
- Root `app/layout.tsx` sadece HTML, body, font tanımları içerir — UI bileşeni içermez

---

## Supabase Veri Akışı

### Client Component (Browser)
```typescript
// 'use client' olan sayfalarda
import { createClient } from '@/lib/supabase/client';

const supabase = createClient();
const { data } = await supabase.from('products').select('*');
```

### Server Component / Route Handler
```typescript
// Server component veya API route'larda
import { createClient } from '@/lib/supabase/server';

const supabase = await createClient();
const { data } = await supabase.from('products').select('*');
```

**Kural:** Admin sayfaları `'use client'` kullanır çünkü form state yönetimi gerektirir.
Müşteri sayfaları mümkün olduğunda Server Component olmalıdır (SEO için).

---

## State Yönetimi

Harici state kütüphanesi (Redux, Zustand, Jotai) **kullanılmıyor**.

| Durum | Çözüm |
|---|---|
| Sayfa içi UI state | `useState` |
| Veri fetch | `useEffect` + Supabase client |
| Sepet (yapılacak) | `localStorage` + `useState` veya React Context |
| Auth state | Supabase Auth + middleware |

---

## API Route Kuralları

`/api/*` route'ları yalnızca dışarıdan erişim gereken durumlarda kullanılır.
Admin CRUD işlemleri doğrudan Supabase client üzerinden yapılır (API route gereksiz).

Mevcut API route'lar:
- `GET /api/products` — aktif ürünleri listeler
- `GET /api/products/[slug]` — ürün detayı

---

## Görsel Yükleme Mimarisi

```
Kullanıcı görsel seçer
    → MultiImageUpload / ImageUpload component
    → Supabase Storage'a yükler (bucket: 'product-images' veya 'category-images')
    → Public URL alınır
    → URL veritabanına kaydedilir (image_url veya product_images tablosu)
```

Supabase Storage bucket'ları:
- `product-images` — ürün görselleri
- `category-images` — koleksiyon görselleri

---

## TypeScript Tip Sistemi

Tüm veritabanı tipleri `src/lib/supabase/types.ts` dosyasında tanımlıdır.

```typescript
// Kullanım
import type { Product, Category, Order, OrderItem, ProductImage } from '@/lib/supabase/types';

// Genişletilmiş tip örneği
interface ProductWithImages extends Product {
  product_images: ProductImage[];
}
```

Yeni tablo eklendiğinde `types.ts` dosyası güncellenmeli.

---

## Middleware ve Auth Koruması

`src/lib/supabase/middleware.ts` — session yenileme ve route koruması.
`/dashboard/*` rotaları auth gerektirmeli (middleware'de tanımlanacak).
`/login` sayfası auth olmadan erişilebilir.

---

## Performans Kuralları

- `next/image` — tüm görseller için zorunlu (harici URL'ler `next.config.ts`'de tanımlı)
- `loading="eager"` — sadece above-the-fold görseller için
- `priority` prop — sadece hero/LCP görseli için
- `unoptimized` — sadece Supabase Storage URL'leri için (CDN zaten optimize ediyor)
- Sayfa başına gereksiz `useEffect` zinciri kurma — veriyi tek seferde çek

# Kodlama Kuralları

> Bu dosya spagetti kod oluşmasını engeller.
> Her yeni component veya sayfa yazılmadan önce bu kurallar okunmalı.

---

## Genel Prensipler

1. **Sadelik önce gelir.** Çalışan basit kod, çalışmayan karmaşık koddan iyidir.
2. **Yeni bağımlılık ekleme.** Mevcut stack ile çözülemeyen bir sorun yoksa `npm install` yapma.
3. **Bir component, bir sorumluluk.** Hem veri çekip hem render eden dev component'ler bölünmeli.
4. **Türkçe UI, İngilizce kod.** Değişken, fonksiyon, tip isimleri İngilizce. Kullanıcıya gösterilen metinler Türkçe.

---

## TypeScript Kuralları

```typescript
// ✅ DOĞRU — Explicit tip tanımı
interface ProductCardProps {
  product: Product;
  onAddToCart?: (id: string) => void;
}

// ❌ YANLIŞ — any kullanımı
const handleSubmit = async (data: any) => { ... }

// ✅ DOĞRU — Type assertion yerine type guard
if (error instanceof Error) {
  console.error(error.message);
}

// ❌ YANLIŞ — as any ile tip atlatma
const { error } = await (supabase.from('products') as any).insert(...)
// NOT: Mevcut kodda bu pattern var, refactor edilmeli (bkz. tech-debt.md)

// ✅ DOĞRU — Optional chaining
const price = product?.price ?? 0;

// ✅ DOĞRU — Enum yerine const object
const ORDER_STATUS = {
  PENDING: 'pending',
  PAID: 'paid',
  SHIPPED: 'shipped',
  CANCELLED: 'cancelled',
} as const;
type OrderStatus = typeof ORDER_STATUS[keyof typeof ORDER_STATUS];
```

---

## Component Kuralları

### Component Yeniden Kullanılabilirlik

```typescript
// ✅ DOĞRU — Variant prop ile tek component
interface HeaderProps {
  variant?: 'transparent' | 'solid';
}

export default function Header({ variant = 'transparent' }: HeaderProps) {
  // Ana sayfa: <Header /> veya <Header variant="transparent" />
  // Diğer sayfalar: <Header variant="solid" />
}

// ❌ YANLIŞ — Aynı mantığı iki ayrı component'te tekrarlamak
// Header.tsx ve HeaderProduct.tsx — DRY ihlali
```

### Custom Hook Kullanımı

```typescript
// ✅ DOĞRU — Ortak mantığı hook'a çıkar
// src/hooks/useImageUpload.ts
export function useImageUpload({ folder, onSuccess }: Options) {
  const [uploading, setUploading] = useState(false);
  
  async function uploadImage(file: File) {
    // Upload mantığı
  }
  
  return { uploading, uploadImage };
}

// Component'te kullanım
const { uploading, uploadImage } = useImageUpload({
  folder: 'products',
  onSuccess: (url) => setPreview(url)
});

// ❌ YANLIŞ — Aynı upload mantığını her component'te tekrarlamak
// ImageUpload.tsx, CategoryImageUpload.tsx, MultiImageUpload.tsx
```

### `'use client'` Kullanımı

```typescript
// ✅ DOĞRU — Sadece state/event gerektiren component'lerde
'use client';
// useState, useEffect, onClick, onChange varsa gerekli

// ❌ YANLIŞ — Statik içerik için use client
'use client'; // Sadece metin ve görsel render ediyorsa gereksiz
export default function StaticBanner() {
  return <div>Yeni Koleksiyon</div>
}
```

**Kural:** Mümkün olan her sayfa/component Server Component olmalı.
`'use client'` sadece interaktivite (state, event handler) gerektiğinde eklenir.

### Component Dosya Yapısı

```typescript
// 1. Import'lar (önce next/react, sonra lib, sonra components, sonra types)
import { useState } from 'react';
import Link from 'next/link';
import { createClient } from '@/lib/supabase/client';
import type { Product } from '@/lib/supabase/types';

// 2. Interface/Type tanımları
interface Props { ... }

// 3. Default export — ana component
export default function ComponentName({ prop }: Props) { ... }

// 4. Yardımcı sub-component'ler (aynı dosyada küçük olanlar)
function SubComponent() { ... }
```

---

## Supabase Sorgu Kuralları

```typescript
// ✅ DOĞRU — Error handling ile
const { data, error } = await supabase
  .from('products')
  .select('*')
  .eq('is_active', true)
  .order('created_at', { ascending: false });

if (error) {
  console.error('Products fetch error:', error.message);
  return;
}

// ❌ YANLIŞ — Error'u görmezden gelme
const { data } = await supabase.from('products').select('*');
// data null olabilir, kontrol edilmeli

// ✅ DOĞRU — İlişkili veri çekme (JOIN yerine Supabase select syntax)
const { data } = await supabase
  .from('category_products')
  .select(`
    product_id,
    products (
      *,
      product_images (*)
    )
  `)
  .eq('category_id', categoryId);

// ✅ DOĞRU — Tek kayıt için .single()
const { data: product, error } = await supabase
  .from('products')
  .select('*')
  .eq('slug', slug)
  .single();
// Not: .single() kayıt bulunamazsa error döner, kontrol et
```

---

## Form ve Mutation Kuralları

```typescript
// ✅ DOĞRU — Loading state ile kullanıcıyı bilgilendir
const [loading, setLoading] = useState(false);

async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
  e.preventDefault();
  setLoading(true);
  try {
    // işlem
  } catch (error) {
    // hata göster
  } finally {
    setLoading(false); // her durumda loading'i kapat
  }
}

// ❌ YANLIŞ — finally olmadan loading state
setLoading(true);
await doSomething(); // hata olursa loading sonsuza kadar true kalır
setLoading(false);
```

---

## Slug Üretimi

Türkçe karakter dönüşümü için standart fonksiyon — her yerde aynı kullanılmalı:

```typescript
function generateSlug(text: string): string {
  return text
    .toLowerCase()
    .replace(/ğ/g, 'g')
    .replace(/ü/g, 'u')
    .replace(/ş/g, 's')
    .replace(/ı/g, 'i')
    .replace(/ö/g, 'o')
    .replace(/ç/g, 'c')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}
```

Bu fonksiyon `src/lib/utils.ts` dosyasına taşınmalı ve import edilmeli.
Şu an her sayfada tekrar yazılıyor — bu bir tech debt (bkz. tech-debt.md).

---

## Fiyat Gösterimi

```typescript
// ✅ DOĞRU — Türk Lirası formatı
const formattedPrice = price.toLocaleString('tr-TR', {
  style: 'currency',
  currency: 'TRY',
});
// Çıktı: ₺1.250,00

// ❌ YANLIŞ — Hardcoded dolar işareti
<span>${product.price}</span>
// Mevcut kodda bu var, düzeltilmeli
```

---

## Anti-Pattern'ler — Bunları Yapma

| Anti-Pattern | Neden Kötü | Doğrusu |
|---|---|---|
| `as any` ile tip atlatma | TypeScript'i devre dışı bırakır | Doğru tip tanımla |
| `console.log` production'da | Performans + güvenlik | `console.error` sadece hata için |
| Hardcoded URL/ID | Değişince her yerde kırılır | Constant veya env variable |
| `useEffect` içinde `useEffect` | Sonsuz döngü riski | Bağımlılıkları doğru yönet |
| Inline style `style={{}}` | Tailwind varken gereksiz | Tailwind class kullan |
| `<img>` tag | Optimizasyon yok | `next/image` kullan |
| `alert()` ile hata gösterme | Kötü UX | Toast/inline error mesajı |
| Boş `catch` bloğu | Hata sessizce yutulur | En azından `console.error` |

---

## Dosya İsimlendirme

```
components/   → PascalCase.tsx        (ProductCard.tsx)
pages/        → page.tsx              (Next.js convention)
lib/          → camelCase.ts          (supabaseClient.ts)
hooks/        → use + PascalCase.ts   (useCart.ts)
utils/        → camelCase.ts          (formatPrice.ts)
types/        → camelCase.ts veya types.ts
```

---

## Import Sırası

```typescript
// 1. React / Next.js
import { useState, useEffect } from 'react';
import Link from 'next/link';
import Image from 'next/image';

// 2. Lib / Utils
import { createClient } from '@/lib/supabase/client';
import { formatPrice, generateSlug } from '@/lib/utils';

// 3. Components
import Header from '@/components/Header';

// 4. Types
import type { Product, Category } from '@/lib/supabase/types';
```

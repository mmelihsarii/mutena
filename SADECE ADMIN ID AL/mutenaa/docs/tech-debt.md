# Teknik Borç Kaydı

> Geçici çözümler, eksik refactor alanları ve ileride düzeltilmesi gereken sorunlar.
> Yeni özellik eklerken bu sorunları büyütme. Fırsat buldukça temizle.

---

## Kritik Borçlar (Düzeltilmeli)

### TD-001 — `as any` ile Tip Atlatma
**Dosya:** `src/app/(admin)/dashboard/collections/page.tsx`
**Satır:** `await (supabase.from('categories') as any).update(payload)`

**Sorun:** TypeScript'in tip güvenliği devre dışı bırakılıyor. Runtime hatası yakalanmaz.
**Çözüm:** Supabase client'ın doğru tip çıkarımı yapması için `types.ts` ile generic kullanımı:
```typescript
// Şu an
await (supabase.from('categories') as any).update(payload)

// Olması gereken
await supabase.from('categories').update(payload).eq('id', editingId)
// Supabase v2'de bu zaten doğru çalışıyor, as any gereksiz
```

---

### TD-002 — Slug Fonksiyonu Her Yerde Tekrar Yazılıyor
**Dosyalar:**
- `src/app/(admin)/dashboard/collections/page.tsx` — `handleNameChange`
- `src/app/(admin)/dashboard/products/new/page.tsx` — `handleChange`
- `src/app/(admin)/dashboard/products/[id]/page.tsx` — muhtemelen aynı

**Sorun:** DRY (Don't Repeat Yourself) ihlali. Bir yerde değişince diğerleri güncellenmez.
**Çözüm:** `src/lib/utils.ts` dosyası oluştur:
```typescript
export function generateSlug(text: string): string {
  return text
    .toLowerCase()
    .replace(/ğ/g, 'g').replace(/ü/g, 'u').replace(/ş/g, 's')
    .replace(/ı/g, 'i').replace(/ö/g, 'o').replace(/ç/g, 'c')
    .replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
}
```

---

### TD-003 — Fiyat Dolar ($) Gösteriliyor, Türk Lirası (₺) Olmalı
**Dosyalar:**
- `src/components/ProductGrid.tsx` — `${price}`
- `src/app/(shop)/product/[slug]/page.tsx` — `${product.price}`
- `src/app/(admin)/dashboard/products/page.tsx` — `${product.price}`

**Sorun:** Türkiye pazarına yönelik bir site dolar gösteriyor.
**Çözüm:** `src/lib/utils.ts`'e `formatPrice` fonksiyonu ekle:
```typescript
export function formatPrice(price: number): string {
  return price.toLocaleString('tr-TR', {
    style: 'currency',
    currency: 'TRY',
  });
}
```

---

### TD-004 — Header Mega Menu Hardcoded Kategoriler
**Dosya:** `src/components/Header.tsx`
**Satırlar:** Barbecue, Dipping, Gifts, Merch linkleri

**Sorun:** Veritabanındaki gerçek kategorilerle eşleşmiyor. Admin yeni koleksiyon eklediğinde header güncellenmez.
**Çözüm:** Header'ı Server Component'e çevir veya kategorileri API'dan çek:
```typescript
// Header'ı Server Component yap, kategorileri fetch et
const supabase = await createClient();
const { data: categories } = await supabase.from('categories').select('name, slug');
```

---

### TD-005 — VideoSection Hardcoded YouTube ID (Rick Roll)
**Dosya:** `src/components/VideoSection.tsx`
**Satır:** `src="https://www.youtube.com/embed/dQw4w9WgXcQ?autoplay=1"`

**Sorun:** Gerçek bir video yok, placeholder Rick Roll videosu var.
**Çözüm:** Video ID'yi environment variable veya admin panelinden yönetilebilir yap.

---

### TD-006 — Footer Linkleri Tümü `#` Placeholder
**Dosya:** `src/components/Footer.tsx`

**Sorun:** Tüm footer linkleri `href="#"` — hiçbiri çalışmıyor.
**Çözüm:** Faza 4'te ilgili sayfalar oluşturulduğunda gerçek URL'lerle güncelle.

---

### TD-007 — Ürün Detay Sayfasında Görsel Galerisi Placeholder
**Dosya:** `src/app/(shop)/product/[slug]/page.tsx`
**Satırlar:** `[1, 2, 3, 4].map((index) => ...)` — 4 adet aynı görsel

**Sorun:** `product_images` tablosu var ama ürün detay sayfasında kullanılmıyor. Tüm görseller `product.image_url`'den geliyor.
**Çözüm:** `product_images` tablosundan görselleri çek, `display_order`'a göre sırala:
```typescript
const { data } = await supabase
  .from('product_images')
  .select('*')
  .eq('product_id', product.id)
  .order('display_order', { ascending: true });
```

---

### TD-008 — Admin Paneli Auth Koruması Eksik
**Dosya:** `src/app/(admin)/layout.tsx`

**Sorun:** Admin layout'u sadece logout butonu içeriyor. `/dashboard` URL'ine giriş yapmadan erişilebilir.
**Çözüm:** Middleware'de `/dashboard/*` rotalarını koru:
```typescript
// src/lib/supabase/middleware.ts içinde
if (request.nextUrl.pathname.startsWith('/dashboard')) {
  if (!session) {
    return NextResponse.redirect(new URL('/login', request.url));
  }
}
```

---

## Orta Öncelikli Borçlar

### TD-009 — `'use client'` Müşteri Sayfalarında Gereksiz Kullanım
**Dosyalar:** `collections/page.tsx`, `collections/[slug]/page.tsx`, `product/[slug]/page.tsx`

**Sorun:** Müşteri sayfaları `'use client'` ile işaretlenmiş. Bu SEO'yu olumsuz etkiler ve ilk yüklemeyi yavaşlatır.
**Çözüm:** Veri fetch işlemlerini Server Component'e taşı, sadece interaktif kısımları (beden seçimi, adet) Client Component yap.

---

### TD-010 — `<img>` Tag Kullanımı (next/image Yerine)
**Dosyalar:** `collections/page.tsx`, `collections/[slug]/page.tsx`

**Sorun:** `<img>` tag Next.js image optimizasyonundan yararlanmıyor.
**Çözüm:** `next/image` kullan. Supabase Storage URL'leri `next.config.ts`'de zaten tanımlı.

---

### TD-011 — `alert()` ile Hata Gösterimi
**Dosyalar:** Admin sayfaları genelinde

**Sorun:** `alert('Hata: ...')` kötü UX. Sayfayı bloklar, stilsiz.
**Çözüm:** Inline error state veya toast notification sistemi kur.

---

### TD-012 — Boş `product/[id]/` Dizini
**Dosya:** `src/app/(shop)/product/[id]/` — boş klasör

**Sorun:** Hem `[id]` hem `[slug]` klasörü var, `[id]` boş.
**Çözüm:** Boş `[id]` klasörünü sil.

---

### TD-013 — `src/scripts/seed-product-images.ts` Durumu
**Dosya:** `src/scripts/seed-product-images.ts`

**Sorun:** Bu script'in ne yaptığı ve hâlâ gerekli olup olmadığı belirsiz.
**Çözüm:** İncele, gereksizse sil.

---

## Düşük Öncelikli Borçlar

### TD-014 — README.md Default Next.js Template
**Dosya:** `mutenaa/README.md`

**Sorun:** Proje hakkında hiçbir bilgi yok, default Next.js README.
**Çözüm:** Proje kurulum adımları, env variables, deploy talimatları ekle.

---

### TD-015 — `colorpalette.txt` Boş
**Dosya:** `colorpalette.txt`

**Sorun:** Renk paleti dosyası boş.
**Çözüm:** `docs/ui-guidelines.md`'deki renk sistemi yeterli, bu dosyayı sil veya doldur.

---

### TD-016 — Duplicate SQL Dosyaları
**Dosyalar:**
- `mutenaa/supabase-storage-policy.sql`
- `mutenaa/supabase-storage-policies.sql`

**Sorun:** İki benzer isimli dosya var, hangisinin güncel olduğu belirsiz.
**Çözüm:** İkisini karşılaştır, birini sil.

---

## Borç Özeti

| ID | Öncelik | Durum | Konu |
|---|---|---|---|
| TD-001 | 🔴 Kritik | Açık | `as any` tip atlatma |
| TD-002 | 🔴 Kritik | Açık | Slug fonksiyonu tekrarı |
| TD-003 | 🔴 Kritik | Açık | Dolar → Türk Lirası |
| TD-004 | 🟠 Yüksek | Açık | Header hardcoded kategoriler |
| TD-005 | 🟠 Yüksek | Açık | Video placeholder |
| TD-006 | 🟠 Yüksek | Açık | Footer linkleri |
| TD-007 | 🟠 Yüksek | Açık | Ürün galerisi placeholder |
| TD-008 | 🔴 Kritik | Açık | Admin auth koruması eksik |
| TD-009 | 🟡 Orta | Açık | use client SEO sorunu |
| TD-010 | 🟡 Orta | Açık | img → next/image |
| TD-011 | 🟡 Orta | Açık | alert() → toast |
| TD-012 | 🟢 Düşük | Açık | Boş [id] klasörü |
| TD-013 | 🟢 Düşük | Açık | Seed script belirsizliği |
| TD-014 | 🟢 Düşük | Açık | README güncellenmeli |
| TD-015 | 🟢 Düşük | Açık | colorpalette.txt boş |
| TD-016 | 🟢 Düşük | Açık | Duplicate SQL dosyaları |

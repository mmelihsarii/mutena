# Teknik Borç Kaydı

> Geçici çözümler, eksik refactor alanları ve ileride düzeltilmesi gereken sorunlar.
> Yeni özellik eklerken bu sorunları büyütme. Fırsat buldukça temizle.

---

## ✅ Son Güncelleme (30 Nisan 2026)

**Kapatılan Borçlar:**
- **TD-018** — Header.tsx ve HeaderProduct.tsx kod tekrarı → Tek `Header` component'i, `variant` prop ile
- **TD-019** — Upload component'leri kod tekrarı → `useImageUpload` hook'u oluşturuldu

---

## Kritik Borçlar (Düzeltilmeli)

### TD-020 — Admin Ürün Ekleme/Düzenleme Sayfalarına Varyant Yönetimi Eklenmeli ✅ KAPATILDI
**Dosyalar:** 
- `src/app/(admin)/dashboard/products/new/page.tsx`
- `src/app/(admin)/dashboard/products/[id]/page.tsx`

**Sorun:** Beden/varyant sistemi eklendi ama admin sayfaları henüz güncellenmedi. Admin yeni ürün eklerken veya düzenlerken beden stoklarını giremez.
**Çözüm:** `VariantManager` component'ini bu sayfalara entegre et. Ürün kaydedilirken varyantları da kaydet.
**Durum:** ✅ Tamamlandı — VariantManager entegre edildi, admin artık beden stoklarını yönetebiliyor

### TD-021 — updated_at Kolonu Eksikliği ✅ KAPATILDI
**Dosyalar:**
- `src/lib/supabase/migrations/003_add_updated_at_columns.sql`
- `src/lib/supabase/types.ts`
- `src/app/(admin)/dashboard/page.tsx`

**Sorun:** Hiçbir tabloda `updated_at` kolonu yoktu. Admin ürün güncellediğinde ne zaman güncellendiği bilinmiyordu. Dashboard'daki "Son Aktiviteler" bölümü boş kalıyordu.
**Çözüm:** Tüm tablolara `updated_at` kolonu eklendi, otomatik güncelleme trigger'ları oluşturuldu, `recent_activities` view'ı ve `get_recent_activities()` RPC fonksiyonu eklendi. Dashboard'a "Son Aktiviteler" bölümü entegre edildi.
**Durum:** ✅ Tamamlandı — Migration uygulandı, dashboard gerçek veri gösteriyor

---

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

### TD-002 — Slug Fonksiyonu Her Yerde Tekrar Yazılıyor ✅ KAPATILDI
**Dosyalar:**
- `src/app/(admin)/dashboard/collections/page.tsx` — `handleNameChange`
- `src/app/(admin)/dashboard/products/new/page.tsx` — `handleChange`
- `src/app/(admin)/dashboard/products/[id]/page.tsx` — muhtemelen aynı

**Sorun:** DRY (Don't Repeat Yourself) ihlali. Bir yerde değişince diğerleri güncellenmez.
**Çözüm:** ✅ `src/lib/utils.ts` dosyası oluşturuldu, `generateSlug()` fonksiyonu eklendi
**Durum:** ✅ Tamamlandı — Utility fonksiyonu oluşturuldu, import edilebilir durumda

---

### TD-003 — Fiyat Dolar ($) Gösteriliyor, Türk Lirası (₺) Olmalı ✅ KAPATILDI
**Dosyalar:**
- `src/components/ProductGrid.tsx` — `${price}`
- `src/app/(shop)/product/[slug]/page.tsx` — `${product.price}`
- `src/app/(admin)/dashboard/products/page.tsx` — `${product.price}`

**Sorun:** Türkiye pazarına yönelik bir site dolar gösteriyor.
**Çözüm:** ✅ `src/lib/utils.ts`'e `formatPrice()` fonksiyonu eklendi, tüm fiyat gösterimleri güncellendi
**Durum:** ✅ Tamamlandı — Tüm projede Türk Lirası formatı kullanılıyor

**Bonus:** Veritabanına `currency` kolonu eklendi (migration 004), muhasebe güvenliği sağlandı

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

### TD-008 — Admin Paneli Auth Koruması Eksik ✅ KAPATILDI
**Dosya:** `src/lib/supabase/middleware.ts`

**Sorun:** Admin layout'u sadece logout butonu içeriyor. `/dashboard` URL'ine giriş yapmadan erişilebilir.
**Çözüm:** ✅ Middleware'de `/dashboard/*` rotaları korunuyor:
```typescript
if (pathname.startsWith('/dashboard')) {
  if (!user) {
    const redirectUrl = new URL('/login', request.url)
    redirectUrl.searchParams.set('redirect', pathname)
    return NextResponse.redirect(redirectUrl)
  }
}
```
**Durum:** ✅ Tamamlandı — Middleware aktif, giriş yapmadan dashboard'a erişim engellendi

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

## Düşük Öncelikli Borçlar

### TD-013 — `src/scripts/seed-product-images.ts` Durumu
**Dosya:** `src/scripts/seed-product-images.ts`

**Sorun:** Bu script'in ne yaptığı ve hâlâ gerekli olup olmadığı belirsiz.
**Çözüm:** İncele, gereksizse sil.

---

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

## Kapatılan Borçlar

| ID | Öncelik | Durum | Konu |
|---|---|---|---|
| TD-002 | 🔴 Kritik | ✅ Kapatıldı | Slug fonksiyonu tekrarı — utils.ts'e taşındı |
| TD-003 | 🔴 Kritik | ✅ Kapatıldı | Fiyat formatı tutarsızlığı — formatPrice() oluşturuldu, currency kolonu eklendi |
| TD-008 | 🔴 Kritik | ✅ Kapatıldı | Admin auth koruması — middleware'e eklendi |
| TD-012 | 🟢 Düşük | ✅ Kapatıldı | Boş [id] klasörü — silindi |
| TD-016 | 🟢 Düşük | ✅ Kapatıldı | Duplicate SQL dosyaları — eski dosya silindi |
| TD-017 | 🔴 Kritik | ✅ Kapatıldı | Supabase browser client singleton riski |
| TD-018 | 🔴 Kritik | ✅ Kapatıldı | Header.tsx ve HeaderProduct.tsx kod tekrarı — tek component'e birleştirildi |
| TD-019 | 🔴 Kritik | ✅ Kapatıldı | Upload component'leri kod tekrarı — useImageUpload hook'u oluşturuldu |
| TD-020 | 🔴 Kritik | ✅ Kapatıldı | Admin varyant yönetimi eksik — VariantManager entegre edildi |
| TD-021 | 🔴 Kritik | ✅ Kapatıldı | updated_at kolonu eksikliği — migration uygulandı, dashboard entegre edildi |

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
| TD-008 | 🔴 Kritik | ✅ Kapatıldı | Admin auth koruması eksik |
| TD-009 | 🟡 Orta | Açık | use client SEO sorunu |
| TD-010 | 🟡 Orta | Açık | img → next/image |
| TD-011 | 🟡 Orta | Açık | alert() → toast |
| TD-012 | 🟢 Düşük | ✅ Kapatıldı | Boş [id] klasörü |
| TD-013 | 🟢 Düşük | Açık | Seed script belirsizliği |
| TD-014 | 🟢 Düşük | Açık | README güncellenmeli |
| TD-015 | 🟢 Düşük | Açık | colorpalette.txt boş |

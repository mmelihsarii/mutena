# Para Birimi Standardizasyonu

**Tarih:** 30 Nisan 2026  
**Sorun:** `total_amount DECIMAL(10,2)` — bu dolar mı, lira mı belirsizdi. Frontend'de hem dolar ($) hem lira (₺) gösterimi vardı. Muhasebe sorunu riski.  
**Çözüm:** `currency` kolonu eklendi, `formatPrice()` utility fonksiyonu oluşturuldu, tüm fiyat gösterimleri standartlaştırıldı.

---

## Yapılan Değişiklikler

### 1. Utility Fonksiyonu Oluşturuldu
**Dosya:** `mutenaa/src/lib/utils.ts` ← YENİ

```typescript
/**
 * Fiyatı Türk Lirası formatında gösterir
 * @param price - Fiyat (number)
 * @returns Formatlanmış fiyat string (örn: "₺1.250,00")
 */
export function formatPrice(price: number): string {
  return price.toLocaleString('tr-TR', {
    style: 'currency',
    currency: 'TRY',
  });
}

/**
 * Türkçe karakterleri İngilizce karşılıklarına çevirir
 * @param text - Slug'a çevrilecek metin
 * @returns URL-safe slug (örn: "saten-elbise")
 */
export function generateSlug(text: string): string {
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

**Neden Gerekli:**
- DRY (Don't Repeat Yourself) prensibi
- Tek bir yerde değişiklik yapınca tüm proje güncellenir
- Kodlama kurallarına uygun (bkz. `docs/coding-rules.md`)

---

### 2. Migration Dosyası
**Dosya:** `mutenaa/src/lib/supabase/migrations/004_add_currency_standardization.sql`

#### Eklenen Kolonlar:
- `orders.currency` — VARCHAR(3), DEFAULT 'TRY', NOT NULL
- `products.currency` — VARCHAR(3), DEFAULT 'TRY', NOT NULL
- `order_items.currency` — VARCHAR(3), DEFAULT 'TRY', NOT NULL

#### Check Constraints:
```sql
ALTER TABLE orders
ADD CONSTRAINT orders_currency_check 
CHECK (currency IN ('TRY'));
```

**Neden:** Şu an sadece Türk Lirası destekleniyor. İleride USD, EUR eklenirse constraint güncellenebilir.

#### Index'ler:
```sql
CREATE INDEX idx_orders_currency ON orders(currency);
CREATE INDEX idx_products_currency ON products(currency);
```

**Neden:** Multi-currency desteği eklendiğinde currency'ye göre filtreleme hızlanır.

#### Dokümantasyon (SQL Comments):
```sql
COMMENT ON COLUMN orders.currency IS 'Para birimi kodu (ISO 4217). Şu an sadece TRY destekleniyor.';
COMMENT ON COLUMN orders.total_amount IS 'Toplam tutar (currency kolonu ile birlikte kullanılır)';
```

---

### 3. TypeScript Tipleri Güncellendi
**Dosya:** `mutenaa/src/lib/supabase/types.ts`

```typescript
products: {
  Row: {
    // ...
    price: number
    currency: string  // ← YENİ
    // ...
  }
  Insert: {
    // ...
    price: number
    currency?: string  // ← YENİ (opsiyonel, varsayılan TRY)
    // ...
  }
}

orders: {
  Row: {
    // ...
    total_amount: number
    currency: string  // ← YENİ
    // ...
  }
}

order_items: {
  Row: {
    // ...
    unit_price: number
    total_price: number
    currency: string  // ← YENİ
    // ...
  }
}
```

---

### 4. Tüm Fiyat Gösterimleri Güncellendi

#### Güncellenen Dosyalar:
1. ✅ `src/components/ProductCard.tsx`
2. ✅ `src/app/(shop)/product/[slug]/page.tsx`
3. ✅ `src/app/(shop)/collections/[slug]/page.tsx`
4. ✅ `src/app/(admin)/dashboard/page.tsx`
5. ✅ `src/app/(admin)/dashboard/products/page.tsx`
6. ✅ `src/app/(admin)/dashboard/collections/[id]/products/page.tsx`

#### Öncesi (Tutarsız):
```typescript
// Bazı yerlerde dolar
<span>${product.price}</span>

// Bazı yerlerde lira (inline)
<span>₺{product.price.toLocaleString('tr-TR')}</span>

// Bazı yerlerde lira (verbose)
{stats.totalRevenue.toLocaleString('tr-TR', {
  style: 'currency',
  currency: 'TRY',
})}
```

#### Sonrası (Standart):
```typescript
import { formatPrice } from '@/lib/utils';

// Her yerde aynı
<span>{formatPrice(product.price)}</span>
<span>{formatPrice(stats.totalRevenue)}</span>
```

---

## Kullanım Örnekleri

### 1. Ürün Kartında Fiyat Gösterimi
```typescript
import { formatPrice } from '@/lib/utils';

<span className="text-gray-600 font-semibold">
  {formatPrice(price)}
</span>
// Çıktı: ₺1.250,00
```

### 2. Dashboard İstatistiklerinde
```typescript
<p className="text-3xl font-bold mt-2">
  {formatPrice(stats.totalRevenue)}
</p>
// Çıktı: ₺45.750,00
```

### 3. Ürün Detay Sayfasında
```typescript
<p className="text-2xl font-semibold mb-6">
  {formatPrice(productData.price)}
</p>
// Çıktı: ₺850,00
```

### 4. Meta Description'da (SEO)
```typescript
description: `${productData.title} - ${formatPrice(productData.price)}`
// Çıktı: "Saten Elbise - ₺850,00"
```

---

## Migration Uygulama

### Supabase Dashboard'dan:
1. https://app.supabase.com → Projenizi seçin
2. SQL Editor → New query
3. `src/lib/supabase/migrations/004_add_currency_standardization.sql` dosyasını kopyala-yapıştır
4. Run butonuna tıkla
5. ✅ "Success" mesajını gör

### Doğrulama:
```sql
-- Currency kolonlarını kontrol et
SELECT column_name, data_type, column_default 
FROM information_schema.columns 
WHERE table_name = 'products' AND column_name = 'currency';

-- Tüm kayıtlar TRY olmalı
SELECT DISTINCT currency FROM products;
SELECT DISTINCT currency FROM orders;
SELECT DISTINCT currency FROM order_items;

-- Beklenen sonuç: Sadece 'TRY' görünmeli
```

---

## Avantajlar

### 1. Muhasebe Güvenliği
- ✅ Her fiyatın para birimi açıkça belirtilmiş
- ✅ Dolar/Lira karışıklığı yok
- ✅ Veritabanı seviyesinde constraint var

### 2. Kod Kalitesi
- ✅ DRY prensibi uygulandı
- ✅ Tek bir yerde değişiklik yapınca tüm proje güncellenir
- ✅ Kodlama kurallarına uygun

### 3. Bakım Kolaylığı
- ✅ Fiyat formatı değişirse sadece `formatPrice()` fonksiyonu güncellenir
- ✅ Yeni para birimi eklemek kolay (constraint güncelle)

### 4. Tutarlılık
- ✅ Tüm projede aynı format
- ✅ Kullanıcı deneyimi tutarlı
- ✅ SEO için de doğru format

---

## İleride Yapılabilecekler

### 1. Multi-Currency Desteği
```sql
-- Constraint'i güncelle
ALTER TABLE products
DROP CONSTRAINT products_currency_check;

ALTER TABLE products
ADD CONSTRAINT products_currency_check 
CHECK (currency IN ('TRY', 'USD', 'EUR'));
```

```typescript
// formatPrice fonksiyonunu güncelle
export function formatPrice(price: number, currency: string = 'TRY'): string {
  const locales: Record<string, string> = {
    TRY: 'tr-TR',
    USD: 'en-US',
    EUR: 'de-DE',
  };
  
  return price.toLocaleString(locales[currency] || 'tr-TR', {
    style: 'currency',
    currency,
  });
}
```

### 2. Döviz Kuru Entegrasyonu
```typescript
// Gerçek zamanlı döviz kuru API'si
async function convertCurrency(amount: number, from: string, to: string) {
  const rate = await fetchExchangeRate(from, to);
  return amount * rate;
}
```

### 3. Kullanıcı Para Birimi Tercihi
```typescript
// localStorage veya user settings
const userCurrency = localStorage.getItem('preferredCurrency') || 'TRY';
<span>{formatPrice(product.price, userCurrency)}</span>
```

---

## Kapatılan Tech Debt

### TD-003 — Fiyat Formatı Tutarsızlığı ✅ KAPATILDI
**Öncelik:** 🔴 Kritik  
**Durum:** ✅ Tamamlandı  

**Önceki Durum:**
- Bazı yerlerde dolar ($)
- Bazı yerlerde lira (₺)
- Inline formatlar her yerde tekrar yazılmış

**Yeni Durum:**
- ✅ Tüm projede Türk Lirası (₺)
- ✅ `formatPrice()` utility fonksiyonu
- ✅ Veritabanında `currency` kolonu
- ✅ TypeScript tipleri güncellendi

### TD-002 — Slug Fonksiyonu Tekrarı ✅ KAPATILDI
**Öncelik:** 🔴 Kritik  
**Durum:** ✅ Tamamlandı  

**Çözüm:** `generateSlug()` fonksiyonu `src/lib/utils.ts`'e taşındı

---

## Test Senaryoları

### 1. Fiyat Formatı Testi
- ✅ Ürün kartlarında ₺ formatı görünüyor
- ✅ Ürün detay sayfasında ₺ formatı görünüyor
- ✅ Dashboard'da ₺ formatı görünüyor
- ✅ Admin ürün listesinde ₺ formatı görünüyor

### 2. Migration Testi
```sql
-- Currency kolonları var mı?
SELECT * FROM information_schema.columns 
WHERE column_name = 'currency';

-- Varsayılan değer TRY mi?
SELECT column_default FROM information_schema.columns 
WHERE table_name = 'products' AND column_name = 'currency';

-- Constraint çalışıyor mu?
INSERT INTO products (title, slug, price, currency) 
VALUES ('Test', 'test', 100, 'USD');
-- Beklenen: ERROR: check constraint "products_currency_check" violated
```

### 3. TypeScript Testi
- ✅ `formatPrice()` fonksiyonu import edilebiliyor
- ✅ Tip hataları yok
- ✅ `currency` alanı tiplerde var

---

## Özet

✅ **Sorun çözüldü:** Para birimi belirsizliği giderildi  
✅ **Veritabanı:** `currency` kolonu eklendi (TRY varsayılan)  
✅ **Frontend:** Tüm fiyat gösterimleri standartlaştırıldı  
✅ **Utility:** `formatPrice()` ve `generateSlug()` fonksiyonları oluşturuldu  
✅ **Tip güvenliği:** TypeScript tipleri güncellendi  
✅ **Dokümantasyon:** SQL comments eklendi  

**Sonuç:** Proje artık Türkiye pazarı için tam uyumlu. Fiyat formatı tutarlı, muhasebe güvenli, kod bakımı kolay.

---

**İlgili Dosyalar:**
- `mutenaa/src/lib/utils.ts` ← YENİ
- `mutenaa/src/lib/supabase/migrations/004_add_currency_standardization.sql` ← YENİ
- `mutenaa/src/lib/supabase/types.ts` ← GÜNCELLENDİ
- 6 adet component/page dosyası ← GÜNCELLENDİ

**Kapatılan Tech Debt:**
- TD-003 — Fiyat formatı tutarsızlığı
- TD-002 — Slug fonksiyonu tekrarı

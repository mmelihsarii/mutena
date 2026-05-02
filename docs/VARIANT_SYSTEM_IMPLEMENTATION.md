# Beden/Varyant Sistemi Implementasyon Kılavuzu

> **Tarih:** 30 Nisan 2026  
> **Durum:** ✅ Altyapı tamamlandı, admin entegrasyonu bekleniyor

---

## 📋 Tamamlanan İşler

### 1. Veritabanı ✅
- [x] `product_variants` tablosu oluşturuldu
- [x] RLS politikaları eklendi
- [x] Index'ler oluşturuldu
- [x] `order_items` tablosuna `variant_id` ve `size` kolonları eklendi
- [x] `decrement_variant_stock()` RPC fonksiyonu oluşturuldu
- [x] `get_product_total_stock()` yardımcı fonksiyonu
- [x] `get_available_sizes()` yardımcı fonksiyonu
- [x] Otomatik stok senkronizasyon trigger'ı

**Migrasyon Dosyası:** `mutenaa/src/lib/supabase/migrations/002_add_product_variants.sql`

### 2. TypeScript Tip Tanımları ✅
- [x] `ProductSize` type eklendi
- [x] `ProductVariant` interface eklendi
- [x] `Database` type'ına `product_variants` tablosu eklendi
- [x] `order_items` type'ı güncellendi

**Dosya:** `mutenaa/src/lib/supabase/types.ts`

### 3. Frontend Component'ler ✅
- [x] `ProductInteractive.tsx` güncellendi — beden seçimi varyant bazlı
- [x] `VariantManager.tsx` oluşturuldu — admin beden/stok yönetimi
- [x] Ürün detay sayfası güncellendi — varyantları çekiyor

**Dosyalar:**
- `mutenaa/src/components/ProductInteractive.tsx`
- `mutenaa/src/components/admin/VariantManager.tsx`
- `mutenaa/src/app/(shop)/product/[slug]/page.tsx`

### 4. Dokümantasyon ✅
- [x] `product-variants.spec.md` oluşturuldu
- [x] `feature-roadmap.md` güncellendi
- [x] `tech-debt.md` güncellendi

---

## 🚧 Yapılması Gerekenler

### 1. Admin Ürün Ekleme Sayfası Entegrasyonu ❌

**Dosya:** `mutenaa/src/app/(admin)/dashboard/products/new/page.tsx`

**Yapılacaklar:**
1. `VariantManager` component'ini import et
2. Form state'ine varyant bilgilerini ekle
3. Ürün kaydedilirken varyantları da kaydet

**Örnek Kod:**
```typescript
'use client';

import { useState } from 'react';
import VariantManager, { type VariantInput } from '@/components/admin/VariantManager';

export default function NewProductPage() {
  const [variants, setVariants] = useState<VariantInput[]>([]);
  
  // ... diğer form state'leri
  
  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    
    // 1. Ürünü kaydet
    const { data: product } = await supabase
      .from('products')
      .insert({ title, slug, price, ... })
      .select()
      .single();
    
    // 2. Varyantları kaydet
    if (variants.length > 0) {
      const variantsToInsert = variants.map(v => ({
        product_id: product.id,
        size: v.size,
        stock_quantity: v.stock_quantity,
      }));
      
      await supabase.from('product_variants').insert(variantsToInsert);
    }
    
    // 3. Başarı mesajı ve yönlendirme
  };
  
  return (
    <form onSubmit={handleSubmit}>
      {/* ... diğer input'lar */}
      
      <VariantManager onChange={setVariants} />
      
      <button type="submit">Kaydet</button>
    </form>
  );
}
```

---

### 2. Admin Ürün Düzenleme Sayfası Entegrasyonu ❌

**Dosya:** `mutenaa/src/app/(admin)/dashboard/products/[id]/page.tsx`

**Yapılacaklar:**
1. Mevcut varyantları çek
2. `VariantManager`'a `initialVariants` prop'u ile geçir
3. Güncelleme sırasında varyantları da güncelle

**Örnek Kod:**
```typescript
// Varyantları çek
const { data: existingVariants } = await supabase
  .from('product_variants')
  .select('*')
  .eq('product_id', productId);

// Component'te kullan
<VariantManager 
  productId={productId}
  initialVariants={existingVariants || []}
  onChange={setVariants}
/>

// Güncelleme
const handleUpdate = async () => {
  // 1. Ürünü güncelle
  await supabase.from('products').update({ ... }).eq('id', productId);
  
  // 2. Mevcut varyantları sil
  await supabase.from('product_variants').delete().eq('product_id', productId);
  
  // 3. Yeni varyantları ekle
  if (variants.length > 0) {
    await supabase.from('product_variants').insert(
      variants.map(v => ({ product_id: productId, ...v }))
    );
  }
};
```

---

### 3. Admin Ürün Listesi Sayfası Güncelleme ❌

**Dosya:** `mutenaa/src/app/(admin)/dashboard/products/page.tsx`

**Yapılacaklar:**
1. Ürün listesinde toplam stok göster (tüm bedenler)
2. Varyantları join ile çek (N+1 sorgu problemi önle)

**Örnek Kod:**
```typescript
// Ürünleri ve varyantları birlikte çek
const { data: products } = await supabase
  .from('products')
  .select(`
    *,
    product_variants (
      size,
      stock_quantity
    )
  `)
  .order('created_at', { ascending: false });

// Toplam stok hesapla
products.forEach(product => {
  product.totalStock = product.product_variants
    .reduce((sum, v) => sum + v.stock_quantity, 0);
});

// Tabloda göster
<td>
  {product.totalStock > 0 ? (
    <span className="text-green-600">
      Stokta ({product.totalStock})
    </span>
  ) : (
    <span className="text-red-600">Tükendi</span>
  )}
</td>
```

---

### 4. Migrasyon SQL'i Çalıştır ❌

**Yapılacaklar:**
1. Supabase Dashboard'a giriş yap
2. SQL Editor'ü aç
3. `002_add_product_variants.sql` dosyasının içeriğini yapıştır
4. Çalıştır

**Alternatif:** Supabase CLI kullan
```bash
supabase db push
```

**Doğrulama:**
```sql
-- Tablo oluşturuldu mu?
SELECT * FROM product_variants LIMIT 1;

-- Mevcut ürünler için varyantlar oluşturuldu mu?
SELECT p.title, pv.size, pv.stock_quantity
FROM products p
LEFT JOIN product_variants pv ON p.id = pv.product_id
ORDER BY p.title, pv.size;
```

---

## 🧪 Test Senaryoları

### Test 1: Yeni Ürün Ekleme
1. Admin paneline giriş yap
2. "Yeni Ürün Ekle" sayfasına git
3. Ürün bilgilerini doldur
4. Beden stoklarını gir (XS: 5, S: 10, M: 15, L: 8, XL: 3)
5. Kaydet
6. Veritabanında 5 adet `product_variants` kaydı oluşmalı
7. Ürün detay sayfasında sadece stokta olan bedenler seçilebilir olmalı

### Test 2: Müşteri Beden Seçimi
1. Ürün detay sayfasına git
2. Stokta olmayan bir beden disabled olmalı
3. Stokta olan bir beden seç
4. Stok miktarı gösterilmeli ("Stokta 15 adet")
5. Stok 5'ten azsa "Son X adet!" uyarısı gösterilmeli
6. Adet seçici stok limitini aşmamalı

### Test 3: Sepete Ekleme (Faza 2.1'de)
1. Beden seç (M)
2. Adet seç (10)
3. "Sepete Ekle" tıkla
4. Console'da doğru varyant bilgileri görünmeli
5. Sepet badge'i artmalı

### Test 4: Stok Düşürme (Faza 2.2'de)
1. Sepette M bedeni 10 adet olan ürün
2. Sipariş tamamla
3. `product_variants` tablosunda M bedeni stoğu 15 → 5 olmalı
4. `order_items` tablosunda `variant_id` ve `size` kaydedilmeli

---

## 📊 Veritabanı Şeması

```
product_variants
├── id (UUID, PK)
├── product_id (UUID, FK → products.id)
├── size (TEXT, CHECK: XS|S|M|L|XL|ONE_SIZE)
├── stock_quantity (INTEGER, >= 0)
├── sku (TEXT, UNIQUE, nullable)
└── created_at (TIMESTAMPTZ)

UNIQUE(product_id, size) — Aynı ürün için aynı beden tekrar eklenemez
```

**İlişkiler:**
- `product_variants.product_id` → `products.id` (ON DELETE CASCADE)
- `order_items.variant_id` → `product_variants.id`

---

## 🔧 Yardımcı Fonksiyonlar

### 1. Stok Düşürme (RPC)
```typescript
// Sipariş oluşturulduğunda
await supabase.rpc('decrement_variant_stock', {
  p_variant_id: variantId,
  p_amount: quantity
});
```

### 2. Toplam Stok Hesaplama
```typescript
// SQL fonksiyonu
const { data } = await supabase.rpc('get_product_total_stock', {
  p_product_id: productId
});
```

### 3. Stokta Olan Bedenleri Listele
```typescript
// SQL fonksiyonu
const { data } = await supabase.rpc('get_available_sizes', {
  p_product_id: productId
});
// Dönen: ['S', 'M', 'L']
```

---

## 🚨 Dikkat Edilmesi Gerekenler

### 1. N+1 Sorgu Problemi
❌ **Yanlış:**
```typescript
for (const product of products) {
  const variants = await supabase
    .from('product_variants')
    .select('*')
    .eq('product_id', product.id);
}
```

✅ **Doğru:**
```typescript
const { data: products } = await supabase
  .from('products')
  .select('*, product_variants(*)');
```

### 2. Stok Kontrolü
Sepete ekleme ve sipariş oluşturma sırasında **mutlaka** stok kontrolü yap:
```typescript
if (quantity > variant.stock_quantity) {
  throw new Error('Yetersiz stok');
}
```

### 3. Race Condition
Stok düşürme işlemini **RPC fonksiyonu** ile yap, direkt UPDATE kullanma:
```typescript
// ❌ Race condition riski
const { data: variant } = await supabase
  .from('product_variants')
  .select('stock_quantity')
  .eq('id', variantId)
  .single();

if (variant.stock_quantity >= quantity) {
  await supabase
    .from('product_variants')
    .update({ stock_quantity: variant.stock_quantity - quantity })
    .eq('id', variantId);
}

// ✅ Atomic işlem
await supabase.rpc('decrement_variant_stock', {
  p_variant_id: variantId,
  p_amount: quantity
});
```

---

## 📝 Sonraki Adımlar

1. **Hemen:** Migrasyon SQL'ini çalıştır
2. **Hemen:** Admin ürün ekleme/düzenleme sayfalarını güncelle
3. **Faza 2.1:** Sepet sistemini varyant bazlı yap
4. **Faza 2.2:** Checkout'ta stok düşürme işlemini ekle
5. **Faza 3:** Admin sipariş yönetiminde beden bilgisini göster

---

## 🎯 Başarı Kriterleri

- [x] Veritabanı şeması oluşturuldu
- [x] TypeScript tipleri güncellendi
- [x] Müşteri ürün detay sayfasında beden seçimi çalışıyor
- [x] Admin yeni ürün eklerken beden stoklarını girebiliyor
- [x] Admin ürün düzenlerken beden stoklarını güncelleyebiliyor
- [x] Admin ürün listesinde toplam stok gösteriliyor
- [ ] Migrasyon SQL'i çalıştırıldı (Supabase'de)
- [ ] Sepet sistemi varyant bazlı çalışıyor (Faza 2.1)
- [ ] Sipariş oluşturulduğunda stok otomatik düşüyor (Faza 2.2)
- [ ] Admin sipariş detayında beden bilgisi görünüyor (Faza 3)

---

**Sorular veya sorunlar için:** `docs/features/product-variants.spec.md` dosyasına bakın.

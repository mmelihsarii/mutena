# Ürün Varyantları (Beden Sistemi) — Spec

**Faza:** 2.0 (Sepet sisteminden önce)
**Öncelik:** KRİTİK
**Bağımlılık:** Yok
**Sonraki:** `cart.spec.md`

---

## Genel Bakış

Ürünler farklı bedenlerde (XS, S, M, L, XL) satılır. Her beden için ayrı stok takibi yapılır.
Müşteri ürün detay sayfasında sadece stokta olan bedenleri seçebilir.
Sepete ekleme ve sipariş oluşturma beden bazlı stok kontrolü yapar.

---

## Veritabanı Şeması

### Yeni Tablo: `product_variants`

```sql
CREATE TABLE product_variants (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  size TEXT NOT NULL CHECK (size IN ('XS', 'S', 'M', 'L', 'XL', 'ONE_SIZE')),
  stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
  sku TEXT UNIQUE, -- Stok Kodu (opsiyonel, ileride barkod için)
  created_at TIMESTAMPTZ DEFAULT NOW(),
  
  -- Aynı ürün için aynı beden tekrar eklenemez
  UNIQUE(product_id, size)
);

-- Index'ler (performans için)
CREATE INDEX idx_product_variants_product_id ON product_variants(product_id);
CREATE INDEX idx_product_variants_size ON product_variants(size);
CREATE INDEX idx_product_variants_stock ON product_variants(stock_quantity);

-- RLS Politikaları
ALTER TABLE product_variants ENABLE ROW LEVEL SECURITY;

-- Herkes okuyabilir (müşteriler stok görmeli)
CREATE POLICY "Anyone can view product variants"
  ON product_variants FOR SELECT
  USING (true);

-- Sadece authenticated kullanıcılar (admin) ekleyebilir
CREATE POLICY "Authenticated users can insert variants"
  ON product_variants FOR INSERT
  WITH CHECK (auth.role() = 'authenticated');

-- Sadece authenticated kullanıcılar (admin) güncelleyebilir
CREATE POLICY "Authenticated users can update variants"
  ON product_variants FOR UPDATE
  USING (auth.role() = 'authenticated');

-- Sadece authenticated kullanıcılar (admin) silebilir
CREATE POLICY "Authenticated users can delete variants"
  ON product_variants FOR DELETE
  USING (auth.role() = 'authenticated');
```

### Mevcut `products` Tablosu Değişikliği

`products.stock_quantity` kolonu **kaldırılmaz** — toplam stok için kullanılır (opsiyonel).
Alternatif: `stock_quantity` kolonu kaldırılıp tüm stok `product_variants` üzerinden yönetilir.

**Karar:** `stock_quantity` kolonunu **koru** ama sadece admin panelinde toplam stok gösterimi için kullan.
Gerçek stok kontrolü `product_variants` üzerinden yapılır.

---

## TypeScript Tip Tanımları

```typescript
// src/lib/supabase/types.ts içine eklenecek

export type ProductSize = 'XS' | 'S' | 'M' | 'L' | 'XL' | 'ONE_SIZE';

export interface ProductVariant {
  id: string;
  product_id: string;
  size: ProductSize;
  stock_quantity: number;
  sku: string | null;
  created_at: string;
}

// Database type'a eklenecek
export interface Database {
  public: {
    Tables: {
      // ... mevcut tablolar
      product_variants: {
        Row: ProductVariant;
        Insert: Omit<ProductVariant, 'id' | 'created_at'> & {
          id?: string;
          created_at?: string;
        };
        Update: Partial<Omit<ProductVariant, 'id' | 'created_at'>>;
      };
    };
  };
}
```

---

## UI Değişiklikleri

### 1. Ürün Detay Sayfası — Beden Seçimi

**Mevcut Durum:**
```tsx
// Tüm bedenler her zaman seçilebilir (hardcoded)
const sizes = ['XS', 'S', 'M', 'L', 'XL'];
```

**Yeni Durum:**
```tsx
// Sadece stokta olan bedenler seçilebilir
const availableSizes = variants.filter(v => v.stock_quantity > 0);

{sizes.map((size) => {
  const variant = variants.find(v => v.size === size);
  const isAvailable = variant && variant.stock_quantity > 0;
  
  return (
    <button
      disabled={!isAvailable}
      className={isAvailable ? 'border-black' : 'border-gray-200 opacity-50 cursor-not-allowed'}
    >
      {size}
    </button>
  );
})}
```

**Stok Gösterimi:**
- Beden seçildiğinde: "Stokta (12 adet)" göster
- Stok azsa (< 5): "Son 3 adet!" uyarısı
- Stok yoksa: Buton disabled, üstü çizili

### 2. Admin — Ürün Ekleme/Düzenleme

**Yeni Bölüm: Beden ve Stok Yönetimi**

```tsx
// Beden listesi
const SIZES: ProductSize[] = ['XS', 'S', 'M', 'L', 'XL', 'ONE_SIZE'];

// Her beden için stok input'u
{SIZES.map(size => (
  <div key={size}>
    <label>{size}</label>
    <input 
      type="number" 
      min="0"
      value={variants[size] || 0}
      onChange={(e) => handleVariantChange(size, parseInt(e.target.value))}
    />
  </div>
))}
```

**Kaydetme Mantığı:**
1. Ürünü kaydet
2. Her beden için `product_variants` tablosuna kayıt ekle
3. Stok 0 olan bedenler için kayıt ekleme (opsiyonel)

### 3. Admin — Ürün Listesi

**Stok Gösterimi:**
```tsx
// Toplam stok (tüm bedenler)
const totalStock = variants.reduce((sum, v) => sum + v.stock_quantity, 0);

<td>
  {totalStock > 0 ? (
    <span className="text-green-600">Stokta ({totalStock})</span>
  ) : (
    <span className="text-red-600">Tükendi</span>
  )}
</td>
```

---

## API ve Veri Çekme

### Ürün Detay Sayfası

```typescript
// Server Component
const { data: product } = await supabase
  .from('products')
  .select('*')
  .eq('slug', slug)
  .single();

// Varyantları çek
const { data: variants } = await supabase
  .from('product_variants')
  .select('*')
  .eq('product_id', product.id)
  .order('size', { ascending: true });

// Client Component'e geçir
<ProductInteractive 
  product={product} 
  variants={variants || []} 
/>
```

### Admin — Ürün Kaydetme

```typescript
// 1. Ürünü kaydet
const { data: product } = await supabase
  .from('products')
  .insert({ title, slug, price, ... })
  .select()
  .single();

// 2. Varyantları kaydet
const variantsToInsert = Object.entries(sizeStocks)
  .filter(([_, stock]) => stock > 0) // Sadece stokta olanlar
  .map(([size, stock]) => ({
    product_id: product.id,
    size: size as ProductSize,
    stock_quantity: stock,
  }));

if (variantsToInsert.length > 0) {
  await supabase.from('product_variants').insert(variantsToInsert);
}
```

---

## Sepet Sistemi Entegrasyonu

### CartItem Interface Güncellemesi

```typescript
interface CartItem {
  productId: string;
  variantId: string; // ✅ Yeni — hangi varyant (beden)
  slug: string;
  title: string;
  price: number;
  imageUrl: string;
  size: ProductSize; // ✅ Beden bilgisi
  quantity: number;
  stockQuantity: number; // ✅ O bedenin stoğu
}
```

### Sepete Ekleme Kontrolü

```typescript
function addToCart(item: CartItem) {
  // 1. Aynı ürün + aynı beden var mı?
  const existingItem = items.find(
    i => i.productId === item.productId && i.size === item.size
  );
  
  if (existingItem) {
    // 2. Stok kontrolü
    const newQuantity = existingItem.quantity + item.quantity;
    if (newQuantity > item.stockQuantity) {
      alert(`Maksimum ${item.stockQuantity} adet ekleyebilirsiniz`);
      return;
    }
    // 3. Adet artır
    updateQuantity(item.productId, item.size, newQuantity);
  } else {
    // 4. Yeni item ekle
    setItems([...items, item]);
  }
}
```

---

## Sipariş Sistemi Entegrasyonu

### Stok Düşürme (Checkout Sonrası)

```typescript
// Sipariş oluşturulduğunda
for (const item of cartItems) {
  // Varyant stoğunu düşür
  await supabase.rpc('decrement_variant_stock', {
    variant_id: item.variantId,
    amount: item.quantity
  });
}

// PostgreSQL fonksiyonu (RPC)
CREATE OR REPLACE FUNCTION decrement_variant_stock(
  variant_id UUID,
  amount INTEGER
)
RETURNS void AS $$
BEGIN
  UPDATE product_variants
  SET stock_quantity = stock_quantity - amount
  WHERE id = variant_id AND stock_quantity >= amount;
  
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Insufficient stock for variant %', variant_id;
  END IF;
END;
$$ LANGUAGE plpgsql;
```

### order_items Tablosu Güncellemesi

```sql
-- Mevcut order_items tablosuna variant_id kolonu ekle
ALTER TABLE order_items
ADD COLUMN variant_id UUID REFERENCES product_variants(id);

-- Beden bilgisini de kaydet (denormalizasyon — sipariş geçmişi için)
ALTER TABLE order_items
ADD COLUMN size TEXT;
```

---

## Migrasyon Stratejisi

### Mevcut Ürünler İçin Varyant Oluşturma

```sql
-- Tüm mevcut ürünler için varsayılan varyantlar oluştur
INSERT INTO product_variants (product_id, size, stock_quantity)
SELECT 
  id as product_id,
  'M' as size, -- Varsayılan beden
  stock_quantity
FROM products
WHERE is_active = true;

-- Diğer bedenler için stok 0 ile kayıt oluştur (opsiyonel)
INSERT INTO product_variants (product_id, size, stock_quantity)
SELECT id, 'XS', 0 FROM products
UNION ALL
SELECT id, 'S', 0 FROM products
UNION ALL
SELECT id, 'L', 0 FROM products
UNION ALL
SELECT id, 'XL', 0 FROM products;
```

---

## Test Senaryoları

1. **Admin — Yeni ürün ekle:**
   - XS: 5, S: 10, M: 15, L: 8, XL: 3 stok gir
   - Kaydet
   - Veritabanında 5 adet `product_variants` kaydı oluşmalı

2. **Müşteri — Ürün detay:**
   - Sadece stokta olan bedenler seçilebilir olmalı
   - Stok 0 olan beden disabled olmalı
   - Beden seçildiğinde stok miktarı gösterilmeli

3. **Sepete ekleme:**
   - M bedeni 15 adet stokta
   - 10 adet sepete ekle → başarılı
   - 6 adet daha ekle → hata: "Maksimum 15 adet"

4. **Sipariş oluşturma:**
   - Sepette M bedeni 10 adet
   - Sipariş tamamla
   - `product_variants` tablosunda M bedeni stoğu 15 → 5 olmalı

5. **Admin — Stok güncelleme:**
   - Ürün düzenleme sayfasında mevcut stoklar gösterilmeli
   - L bedeni stoğunu 8 → 20 güncelle
   - Kaydet
   - Müşteri sayfasında L bedeni seçilebilir olmalı

---

## Dosya Listesi (Oluşturulacak/Değiştirilecek)

```
YENİ:
docs/features/product-variants.spec.md           — Bu dosya
src/lib/supabase/migrations/add-variants.sql     — Migrasyon SQL
src/components/admin/VariantManager.tsx          — Admin beden/stok yönetimi

DEĞİŞECEK:
src/lib/supabase/types.ts                        — ProductVariant tip ekle
src/app/(shop)/product/[slug]/page.tsx           — Varyantları çek
src/components/ProductInteractive.tsx            — Beden seçimi varyant bazlı
src/app/(admin)/dashboard/products/new/page.tsx  — Varyant input'ları
src/app/(admin)/dashboard/products/[id]/page.tsx — Varyant düzenleme
src/app/(admin)/dashboard/products/page.tsx      — Toplam stok gösterimi
```

---

## Performans Notları

- **N+1 Sorgu Problemi:** Ürün listesinde her ürün için ayrı varyant sorgusu yapma
  ```typescript
  // ❌ YANLIŞ
  products.map(async p => {
    const variants = await supabase.from('product_variants').select('*').eq('product_id', p.id);
  });
  
  // ✅ DOĞRU
  const { data: variants } = await supabase
    .from('product_variants')
    .select('*')
    .in('product_id', products.map(p => p.id));
  ```

- **Index Kullanımı:** `product_id` üzerinde index var, sorgu hızlı

---

## Gelecek Genişletmeler

Bu yapı ileride şu özellikleri destekler:
- **Renk varyantları:** `color` kolonu ekle
- **Fiyat farklılıkları:** `price_modifier` kolonu (XL +10₺)
- **Barkod sistemi:** `sku` kolonu zaten var
- **Toplu stok güncelleme:** CSV import

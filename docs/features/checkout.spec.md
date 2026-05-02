# Checkout (Ödeme) Sistemi — Spec

**Faza:** 2.2
**Öncelik:** KRİTİK
**Bağımlılık:** Sepet sistemi (Faza 2.1 — `cart.spec.md`)
**Sonraki:** `orders.spec.md`

---

## Genel Bakış

Müşteri sepetini doldurduktan sonra checkout sayfasına geçer.
Bilgilerini girer, siparişi onaylar.
Sipariş veritabanına kaydedilir, stok düşürülür.
Müşteriye sipariş numarası gösterilir.

**Ödeme yöntemi (ilk aşama):** Kapıda ödeme veya havale — ödeme gateway entegrasyonu Faza 2.3'e ertelendi.

---

## Sayfa Akışı

```
Sepet Drawer
    ↓ "Ödemeye Geç" butonu
/checkout
    ↓ Form doldur + "Siparişi Tamamla"
    ↓ Supabase'e kaydet
/checkout/success?order=[order_number]
```

---

## URL Yapısı

```
/checkout          — Checkout formu
/checkout/success  — Sipariş başarı sayfası
```

---

## Checkout Sayfası (`/checkout`)

### Layout

```
┌──────────────────────────────────────────────────┐
│ MUTENAA                                          │
├──────────────────────────────────────────────────┤
│                                                  │
│  ┌─────────────────────┐  ┌──────────────────┐  │
│  │  MÜŞTERİ BİLGİLERİ  │  │  SİPARİŞ ÖZETİ  │  │
│  │                     │  │                  │  │
│  │  Ad Soyad *         │  │  Ürün 1    ₺450  │  │
│  │  Email *            │  │  Ürün 2    ₺280  │  │
│  │  Telefon            │  │  ─────────────── │  │
│  │  Adres *            │  │  Toplam    ₺730  │  │
│  │  İlçe *             │  │                  │  │
│  │  Şehir *            │  │  [SİPARİŞİ       │  │
│  │  Posta Kodu         │  │   TAMAMLA]       │  │
│  │                     │  │                  │  │
│  │  Ödeme Yöntemi:     │  └──────────────────┘  │
│  │  ○ Kapıda Ödeme     │                        │
│  │  ○ Havale/EFT       │                        │
│  └─────────────────────┘                        │
└──────────────────────────────────────────────────┘
```

### Mobil Layout
- Sipariş özeti üstte (accordion ile açılır/kapanır)
- Form altta
- "Siparişi Tamamla" butonu sayfanın en altında sticky

---

## Form Alanları

| Alan | Zorunlu | Validasyon |
|---|---|---|
| Ad Soyad | ✅ | Min 3 karakter |
| Email | ✅ | Geçerli email formatı |
| Telefon | ❌ | Türk telefon formatı (opsiyonel) |
| Teslimat Adresi | ✅ | Min 10 karakter |
| İlçe | ✅ | Min 2 karakter |
| Şehir | ✅ | Min 2 karakter |
| Posta Kodu | ❌ | 5 haneli sayı |
| Ödeme Yöntemi | ✅ | Seçim zorunlu |

### Validasyon Kuralları

```typescript
// Client-side validasyon (submit öncesi)
const errors: Record<string, string> = {};

if (!formData.customerName || formData.customerName.length < 3) {
  errors.customerName = 'Ad soyad en az 3 karakter olmalı';
}

if (!formData.email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(formData.email)) {
  errors.email = 'Geçerli bir email adresi girin';
}

if (!formData.address || formData.address.length < 10) {
  errors.address = 'Lütfen tam adresinizi girin';
}
```

---

## Sipariş Oluşturma Mantığı

### Adım 1 — Stok Kontrolü
```typescript
// Checkout submit edildiğinde önce stok kontrol et
for (const item of cartItems) {
  const { data: product } = await supabase
    .from('products')
    .select('stock_quantity, title')
    .eq('id', item.productId)
    .single();

  if (!product || product.stock_quantity < item.quantity) {
    // Hata: "X ürünü için yeterli stok yok"
    return;
  }
}
```

### Adım 2 — Sipariş Numarası Üret
```typescript
function generateOrderNumber(): string {
  const timestamp = Date.now().toString(36).toUpperCase();
  const random = Math.random().toString(36).substring(2, 5).toUpperCase();
  return `MTN-${timestamp}-${random}`;
  // Örnek: MTN-LX4K2A-B7F
}
```

### Adım 3 — Veritabanına Kaydet
```typescript
// Transaction benzeri sıralı işlem (Supabase transaction desteklemiyor, sıralı yap)

// 1. orders tablosuna ekle
const { data: order, error: orderError } = await supabase
  .from('orders')
  .insert({
    order_number: generateOrderNumber(),
    customer_name: formData.customerName,
    customer_email: formData.email,
    customer_phone: formData.phone || null,
    shipping_address: `${formData.address}, ${formData.district}, ${formData.city} ${formData.postalCode}`,
    total_amount: totalPrice,
    status: 'pending',
  })
  .select()
  .single();

// 2. order_items tablosuna ekle
const orderItems = cartItems.map(item => ({
  order_id: order.id,
  product_id: item.productId,
  quantity: item.quantity,
  unit_price: item.price,
  total_price: item.price * item.quantity,
}));

await supabase.from('order_items').insert(orderItems);

// 3. Stok düşür
for (const item of cartItems) {
  await supabase.rpc('decrement_stock', {
    product_id: item.productId,
    amount: item.quantity,
  });
  // veya:
  // .update({ stock_quantity: currentStock - item.quantity })
}
```

### Adım 4 — Sepeti Temizle ve Yönlendir
```typescript
clearCart(); // CartContext'ten
router.push(`/checkout/success?order=${order.order_number}`);
```

---

## Başarı Sayfası (`/checkout/success`)

```
┌─────────────────────────────────┐
│                                 │
│         ✓                       │
│   Siparişiniz Alındı!           │
│                                 │
│   Sipariş No: MTN-LX4K2A-B7F   │
│                                 │
│   Siparişiniz en kısa sürede    │
│   hazırlanacak ve kargoya       │
│   verilecektir.                 │
│                                 │
│   [Alışverişe Devam Et]         │
│                                 │
└─────────────────────────────────┘
```

- Sipariş numarası URL'den alınır (`?order=MTN-...`)
- "Alışverişe Devam Et" → ana sayfaya yönlendirir
- Bu sayfaya direkt girilirse (order param yoksa) → ana sayfaya yönlendir

---

## Hata Senaryoları

| Hata | Kullanıcıya Gösterilen |
|---|---|
| Stok yetersiz | "X ürünü için yeterli stok kalmadı. Sepetinizi güncelleyin." |
| Veritabanı hatası | "Sipariş oluşturulurken bir hata oluştu. Lütfen tekrar deneyin." |
| Sepet boş | Checkout sayfasına erişilirse → sepet sayfasına yönlendir |
| Form validasyon hatası | İlgili alanın altında kırmızı hata mesajı |

---

## Dosya Listesi (Oluşturulacak)

```
YENİ:
src/app/(shop)/checkout/page.tsx           — Checkout formu
src/app/(shop)/checkout/success/page.tsx   — Başarı sayfası

SUPABASE (SQL):
supabase-decrement-stock.sql               — Stok düşürme fonksiyonu (RPC)
```

---

## Supabase RLS Notu

`orders` ve `order_items` tablolarında INSERT politikası zaten var:
```sql
CREATE POLICY "Ziyaretçiler sipariş oluşturabilir" ON orders FOR INSERT WITH CHECK (true);
CREATE POLICY "Ziyaretçiler sipariş detayı ekleyebilir" ON order_items FOR INSERT WITH CHECK (true);
```
Stok güncelleme için authenticated policy gerekebilir — kontrol et.

---

## Test Senaryoları

1. Sepete ürün ekle → "Ödemeye Geç" tıkla → checkout sayfasına git
2. Formu boş gönder → validasyon hatalarını gör
3. Geçersiz email gir → hata mesajı gör
4. Formu doğru doldur → "Siparişi Tamamla" tıkla
5. Başarı sayfasında sipariş numarasını gör
6. Supabase'de `orders` tablosunda kaydı doğrula
7. `stock_quantity`'nin düştüğünü doğrula
8. Sepet boşaldığını doğrula
9. Stokta olmayan ürünle checkout dene → hata mesajı gör

# Sepet Sistemi — Spec

**Faza:** 2.1
**Öncelik:** KRİTİK
**Bağımlılık:** Ürün detay sayfası (✅ tamamlandı)
**Sonraki:** `checkout.spec.md`

---

## Genel Bakış

Müşteri, ürün detay sayfasından beden ve adet seçerek ürünü sepete ekler.
Sepet localStorage'da tutulur — sayfa yenilemede kaybolmaz.
Giriş yapmak gerekmez (misafir sepeti).

---

## Veri Modeli

```typescript
// src/lib/cart.ts

interface CartItem {
  productId: string;
  slug: string;
  title: string;
  price: number;
  imageUrl: string;
  size: string;        // 'XS' | 'S' | 'M' | 'L' | 'XL'
  quantity: number;
  stockQuantity: number; // stok kontrolü için
}

interface CartState {
  items: CartItem[];
  totalItems: number;   // toplam ürün adedi (badge için)
  totalPrice: number;   // toplam fiyat
}
```

---

## Fonksiyonlar

### `addToCart(item: CartItem): void`
- Aynı ürün + aynı beden varsa quantity'yi artır
- Stok sınırını aşma — `quantity > stockQuantity` ise ekleme
- localStorage'a kaydet

### `removeFromCart(productId: string, size: string): void`
- Belirtilen ürün + beden kombinasyonunu sepetten çıkar
- localStorage'ı güncelle

### `updateQuantity(productId: string, size: string, quantity: number): void`
- Adet güncelle
- `quantity === 0` ise ürünü sepetten çıkar
- Stok sınırını aşma

### `clearCart(): void`
- Sepeti tamamen boşalt
- localStorage'ı temizle
- Sipariş tamamlandıktan sonra çağrılır

### `getCartFromStorage(): CartItem[]`
- localStorage'dan sepeti oku
- Parse hatası olursa boş array döndür

---

## React Context

```typescript
// src/context/CartContext.tsx

interface CartContextType {
  items: CartItem[];
  totalItems: number;
  totalPrice: number;
  addToCart: (item: CartItem) => void;
  removeFromCart: (productId: string, size: string) => void;
  updateQuantity: (productId: string, size: string, quantity: number) => void;
  clearCart: () => void;
}
```

`CartProvider` root layout'a (`src/app/layout.tsx`) eklenir.

---

## UI Bileşenleri

### 1. Sepet Badge (Header)
- Sepet ikonunun üstünde kırmızı daire
- İçinde `totalItems` sayısı
- `totalItems === 0` ise badge gizlenir
- Animasyon: ürün eklenince kısa scale animasyonu

```tsx
// Header.tsx içinde
{totalItems > 0 && (
  <span className="absolute -top-1 -right-1 bg-red-800 text-white 
                   text-xs w-4 h-4 rounded-full flex items-center justify-center">
    {totalItems > 9 ? '9+' : totalItems}
  </span>
)}
```

### 2. Sepete Ekle Butonu (Ürün Detay)
- Beden seçilmeden tıklanırsa: beden seçim alanını vurgula, ekleme
- Stok yoksa: disabled, "Stokta Yok" metni
- Başarılı ekleme: buton kısa süre "✓ Eklendi" gösterir, sonra normale döner

```tsx
// Buton state'leri
type AddButtonState = 'idle' | 'added' | 'no-size' | 'out-of-stock';
```

### 3. Sepet Sayfası veya Drawer

**Seçenek A — Drawer (Önerilen)**
- Sağdan açılan panel (sheet)
- Sepet ikonu tıklanınca açılır
- Arka plan karartılır, dışarı tıklayınca kapanır

**Seçenek B — Sayfa**
- `/cart` URL'i
- Ayrı sayfa

**Karar:** Drawer tercih edilir (UX daha akıcı, sayfadan çıkmadan sepet görülür).

#### Drawer İçeriği
```
┌─────────────────────────────┐
│ Sepetim (3 ürün)        [X] │
├─────────────────────────────┤
│ [Görsel] Ürün Adı           │
│          Beden: M           │
│          [-] 2 [+]    ₺450  │
│          [Çıkar]            │
├─────────────────────────────┤
│ [Görsel] Ürün Adı 2         │
│          Beden: S           │
│          [-] 1 [+]    ₺280  │
├─────────────────────────────┤
│ Ara Toplam:          ₺730   │
│                             │
│ [ÖDEMEYE GEÇ]               │
│ [Alışverişe Devam Et]       │
└─────────────────────────────┘
```

---

## Edge Case'ler

| Durum | Davranış |
|---|---|
| Stok 0 olan ürün | Sepete eklenemez, buton disabled |
| Sepetteki ürünün stoğu azaldı | Checkout'ta kontrol edilir |
| Aynı ürün farklı beden | Ayrı satır olarak eklenir |
| Aynı ürün aynı beden | Quantity artırılır |
| Quantity stok limitini aşıyor | Stok kadar izin verilir |
| localStorage dolu | Hata yakalanır, kullanıcıya bilgi verilir |
| Sepet boş | "Sepetiniz boş" mesajı + "Alışverişe Başla" butonu |

---

## Dosya Listesi (Oluşturulacak/Değiştirilecek)

```
YENİ:
src/lib/cart.ts                    — Tip tanımları + localStorage utils
src/context/CartContext.tsx        — Global cart state
src/components/CartDrawer.tsx      — Sepet drawer bileşeni

DEĞİŞECEK:
src/app/layout.tsx                 — CartProvider ekle
src/components/Header.tsx          — Badge + drawer trigger
src/components/HeaderProduct.tsx   — Badge + drawer trigger
src/app/(shop)/product/[slug]/page.tsx — Sepete ekle butonu çalışır hale
```

---

## Test Senaryoları

1. Ürün detay sayfasına git → beden seç → adet seç → "Sepete Ekle" tıkla
2. Header'da badge sayısının arttığını doğrula
3. Sepet drawer'ını aç → ürünün listelendiğini gör
4. Adet artır/azalt → fiyatın güncellendiğini gör
5. Ürünü çıkar → sepetten kalktığını gör
6. Sayfayı yenile → sepetin korunduğunu gör (localStorage)
7. Beden seçmeden "Sepete Ekle" tıkla → uyarı göster
8. Stokta olmayan ürün → buton disabled

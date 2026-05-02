# UI Tasarım Kuralları

> Tüm ekranların görsel tutarlılığını korumak için bu kurallar uygulanır.
> Yeni component tasarlarken bu dosyayı referans al.

---

## Marka Kimliği

**Mutenaa** = Zamansız, özgün, premium kadın giyimi.

Tasarım dili: **Minimal lüks** — fazla element yok, her şey kasıtlı.
Referans: Yüksek moda editöryal fotoğrafçılık, temiz beyaz stüdyo estetiği.

---

## Renk Sistemi

### Ana Renkler

| Rol | Tailwind Class | Hex | Kullanım |
|---|---|---|---|
| Birincil metin | `text-gray-900` | `#111827` | Başlıklar, önemli metin |
| İkincil metin | `text-gray-600` | `#4B5563` | Açıklamalar, alt bilgi |
| Soluk metin | `text-gray-400` | `#9CA3AF` | Placeholder, devre dışı |
| Arka plan | `bg-white` | `#FFFFFF` | Sayfa arka planı |
| Açık arka plan | `bg-gray-50` | `#F9FAFB` | Kartlar, admin panel |
| Bölüm arka planı | `bg-[#f5f1ed]` | `#F5F1ED` | Video section, özel bölümler |
| **Accent (CTA)** | `bg-red-800` | `#991B1B` | Sepete ekle, ana buton |
| Accent hover | `bg-red-900` | `#7F1D1D` | Buton hover state |
| Sınır | `border-gray-200` | `#E5E7EB` | Kartlar, input'lar |

### Renk Kullanım Kuralları

```
✅ Sepete Ekle butonu → bg-red-800 text-white
✅ Koleksiyon linki → text-red-600 (hover efekti)
✅ Aktif durum badge → bg-green-100 text-green-800
✅ Pasif/hata badge → bg-red-100 text-red-800
✅ Admin butonları → bg-blue-600 (admin paneline özgü, müşteri tarafında kullanma)
❌ Müşteri sayfalarında mavi buton kullanma
❌ Gradient arka plan kullanma (marka diline aykırı)
```

---

## Tipografi

### Font Ailesi

```css
font-sans     → Inter (body text, açıklamalar, fiyatlar)
font-heading  → Archivo Black (başlıklar, logo, CTA butonları)
```

### Başlık Hiyerarşisi

```
H1 — text-4xl md:text-5xl font-heading uppercase tracking-wider
     Kullanım: Sayfa başlıkları, hero text

H2 — text-3xl md:text-4xl font-heading uppercase
     Kullanım: Bölüm başlıkları

H3 — text-xl font-semibold
     Kullanım: Kart başlıkları, ürün adları

Body — text-base font-sans text-gray-700 leading-relaxed
       Kullanım: Açıklamalar, paragraflar

Small — text-sm text-gray-500
        Kullanım: Meta bilgi, slug, tarih
```

### Tipografi Kuralları

```
✅ Başlıklar büyük harf (uppercase) — marka standardı
✅ Geniş letter-spacing (tracking-wider) — premium his
✅ leading-relaxed — okunabilirlik için
❌ font-bold yerine font-heading kullan başlıklarda
❌ text-black yerine text-gray-900 kullan (daha yumuşak)
```

---

## Spacing (Boşluk) Sistemi

### Sayfa Kenar Boşlukları

```
Müşteri sayfaları:  px-6 md:px-12  (max-w-[1400px] mx-auto)
Admin panel:        p-8 (main content)
Header:             px-[3vw] (viewport-relative)
```

### Bölüm Boşlukları

```
Büyük bölüm arası:  py-16 veya py-24
Orta bölüm arası:   py-12
Küçük bölüm arası:  py-8
Kart içi padding:   p-4 veya p-6
```

### Grid Boşlukları

```
Ürün grid (ana sayfa):  gap-[2px] bg-gray-200  (sıkışık, editöryal)
Ürün grid (koleksiyon): gap-6
Koleksiyon grid:        gap-1.54rem (CSS custom)
Admin kart grid:        gap-6
```

---

## Buton Stilleri

### Birincil Buton (CTA)
```tsx
// Sepete ekle, satın al
className="w-full bg-red-800 text-white py-4 hover:bg-red-900 
           transition-colors font-semibold uppercase tracking-wider
           disabled:bg-gray-400 disabled:cursor-not-allowed"
```

### İkincil Buton (Outline)
```tsx
// İptal, geri dön
className="px-6 py-3 border border-gray-300 rounded-lg 
           hover:bg-gray-50 transition text-gray-700"
```

### Admin Birincil Buton
```tsx
// Admin paneline özgü — müşteri tarafında kullanma
className="bg-blue-600 text-white px-6 py-2 rounded-lg 
           hover:bg-blue-700 transition"
```

### Link Buton
```tsx
className="text-red-600 hover:text-red-800 transition-colors text-sm"
```

---

## Kart Stilleri

### Ürün Kartı (Ana Sayfa Grid)
```
- Görsel: aspect-[4/5], object-cover object-top
- Hover: 2. görsele geçiş (otomatik)
- Başlık: text-lg font-medium
- Fiyat: text-gray-600 font-semibold
- Çerçeve yok, sadece gap-[2px] ile ayrılır
```

### Ürün Kartı (Koleksiyon Sayfası)
```
- border border-gray-200 rounded-lg overflow-hidden
- Hover: shadow-lg transition
- Görsel: aspect-square, hover scale-105
- Fiyat: ₺ formatında, text-xl font-bold
```

### Koleksiyon Kartı
```
- Blog-post tarzı layout (CSS Grid, custom col-span)
- İlk kart: horizontal (görsel sol, metin sağ)
- Diğer kartlar: dikey (görsel üst, metin alt)
- Hover: görsel scale(1.05)
```

---

## Header Davranışı

### Ana Sayfa Header (`Header.tsx`)
```
- Pozisyon: absolute (hero görselin üstünde)
- Başlangıç: şeffaf, beyaz metin
- Hover: beyaz arka plan animasyonu, siyah metin
- Mega menu: "Mağaza" hover'ında açılır
- Geçiş süresi: 150ms ease-out
```

### Ürün/Koleksiyon Header (`HeaderProduct.tsx`)
```
- Pozisyon: sticky veya fixed
- Arka plan: her zaman beyaz
- Metin: her zaman siyah
```

---

## Form Elemanları

```tsx
// Input
className="w-full px-4 py-2 border border-gray-300 rounded-lg 
           focus:ring-2 focus:ring-blue-500 focus:border-transparent"

// Textarea
className="w-full px-4 py-2 border border-gray-300 rounded-lg 
           focus:ring-2 focus:ring-blue-500 focus:border-transparent"

// Label
className="block text-sm font-medium text-gray-700 mb-2"

// Error mesajı
className="text-red-600 text-sm mt-1"

// Helper text
className="text-gray-500 text-xs mt-1"
```

---

## Loading States

```tsx
// Sayfa yükleme spinner
<div className="flex justify-center py-12">
  <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-gray-900" />
</div>

// Buton loading
<button disabled={loading}>
  {loading ? 'Kaydediliyor...' : 'Kaydet'}
</button>

// Skeleton (henüz implement edilmedi — yapılacak)
```

---

## Responsive Breakpoint'ler

```
sm:  640px  — Küçük tablet
md:  768px  — Tablet
lg:  1024px — Laptop
xl:  1280px — Desktop
2xl: 1536px — Geniş ekran
```

### Kritik Responsive Kurallar

```
Ürün grid:     grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4
Ana sayfa grid: grid-cols-3 (sabit — editöryal tasarım gereği)
Koleksiyon:    mobile'da tek sütun, desktop'ta CSS Grid
Header:        mobile'da hamburger menu
```

---

## Görsel Kuralları

```
Ürün görseli oranı:    4:5 (dikey — moda standardı)
Koleksiyon görseli:    3:2 (yatay) veya 16:9
Hero görseli:          tam genişlik, 69vh yükseklik
Video thumbnail:       16:9

object-fit:   cover (her zaman)
object-position: top (ürün görselleri için — yüz/üst kısım görünsün)
```

---

## Animasyonlar

```css
/* Mega menu açılış */
.animate-slideDown {
  animation: slideDown 0.15s ease-out forwards;
}

/* Görsel hover zoom */
transition-transform duration-300 group-hover:scale-105

/* Buton hover */
transition-colors (150ms default)

/* Genel geçiş */
transition (all properties, 150ms)
```

**Kural:** Animasyonlar hızlı ve ince olmalı. 300ms üzeri animasyon premium hissi değil, yavaşlık hissi verir.

---

## Erişilebilirlik (a11y)

```tsx
// Her buton ve ikonun aria-label'ı olmalı
<button aria-label="Sepete ekle">...</button>

// Görsellerin anlamlı alt metni olmalı
<Image alt={product.title} ... />

// Form elemanları label ile ilişkilendirilmeli
<label htmlFor="email">Email</label>
<input id="email" ... />

// Ana içerik alanı role="main" ile işaretlenmeli
<main role="main">...</main>
```

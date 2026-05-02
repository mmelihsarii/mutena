# Mutenaa — Proje Genel Bakış

> Bu dosya, AI asistanların her oturumda projeyi hızlıca kavraması için tasarlanmıştır.
> Kod yazmadan önce bu dosyayı oku.

---

## Ürün Nedir?

**Mutenaa**, Türkiye pazarına yönelik premium kadın giyim e-ticaret platformudur.
Seri üretimin karşısında konumlanan, "zamansız ve özgün" kadın giyimini öne çıkaran bir butik marka.

Hedef: Shopify benzeri bir deneyimi, kendi altyapısında, tam kontrol ile sunmak.

---

## Hedef Kitle

- **Müşteri (Alıcı):** 25–45 yaş arası, kaliteli ve özgün giyime değer veren Türk kadın
- **Admin (Satıcı):** Dükkan sahibi — ürün/koleksiyon yönetimi, sipariş takibi

---

## Teknoloji Yığını

| Katman | Teknoloji |
|---|---|
| Framework | Next.js 16 (App Router) |
| Dil | TypeScript |
| Stil | Tailwind CSS v3 |
| Veritabanı | Supabase (PostgreSQL) |
| Auth | Supabase Auth |
| Dosya Depolama | Supabase Storage |
| Fontlar | Inter (body), Archivo Black (heading) |
| Deploy | Vercel (hedef) |

**Harici bağımlılık yok:** Stripe, Redux, Prisma, shadcn/ui gibi kütüphaneler **kullanılmıyor**.
State yönetimi için React `useState`/`useEffect` yeterli görülüyor.

---

## Uygulama Bölümleri

### 1. Müşteri Vitrini `(shop)`
- URL prefix yok — `/`, `/collections`, `/product/[slug]`
- Header: şeffaf → hover'da beyaz geçiş, mega menu
- Ürün grid'i, hero section, video section, footer

### 2. Admin Paneli `(admin)`
- URL: `/dashboard`, `/dashboard/products`, `/dashboard/collections`, `/dashboard/orders`
- Sidebar navigasyon, Supabase Auth korumalı
- CRUD: ürün, koleksiyon, sipariş yönetimi

---

## Veritabanı Tabloları (Özet)

```
products          — ürün bilgileri (title, slug, price, stock, is_active)
categories        — koleksiyonlar (name, slug, description, image_url)
product_images    — ürün görselleri (product_id, image_url, display_order)
category_products — many-to-many ilişki (category_id, product_id)
orders            — siparişler (customer_*, total_amount, status)
order_items       — sipariş kalemleri (order_id, product_id, quantity, price)
```

RLS tüm tablolarda aktif. Public: sadece SELECT. Authenticated: tam yetki.

---

## Marka Kimliği

- **Ton:** Premium, minimal, zamansız
- **Renk:** Siyah & beyaz dominant, kırmızı accent (`bg-red-800`)
- **Tipografi:** Archivo Black — başlıklar büyük harf, geniş tracking
- **Görsel dil:** Büyük ürün görselleri, az metin, bol boşluk

---

## Ürün Kategorileri (Planlanan)

```
Giyim:     Yeni Gelenler, Elbise, Korse, Takım
Aksesuar:  Takı, Eldiven, Çiçek
Koleksiyon: Krep Koleksiyonu, Saten Koleksiyonu
```

---

## İş Hedefleri

1. Müşteri ürünleri keşfedip sipariş verebilmeli (sepet → checkout → ödeme)
2. Admin ürün/koleksiyon ekleyip siparişleri takip edebilmeli
3. Site hızlı, SEO dostu ve mobil uyumlu olmalı
4. Vercel'e deploy edilebilir, environment variable ile yapılandırılabilir olmalı

---

## Mevcut Durum (30 Nisan 2026)

- ✅ Veritabanı şeması tamamlandı
- ✅ Admin CRUD (ürün + koleksiyon) çalışıyor
- ✅ Müşteri vitrin sayfaları (ana sayfa, koleksiyonlar, ürün detayı) çalışıyor
- ❌ Sepet sistemi yok (UI var, backend yok)
- ❌ Checkout / ödeme yok
- ❌ Sipariş yönetim sayfası yok (`/dashboard/orders`)
- ❌ `/shop` ve `/about` sayfaları yok
- ❌ Arama fonksiyonu çalışmıyor
- ❌ Header mega menu hardcoded (dinamik olmalı)

Detay için → `docs/feature-roadmap.md` ve `docs/tech-debt.md`

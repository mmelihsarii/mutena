# Mutenaa — Proje Durum Raporu
> Oluşturulma: 30 Nisan 2026 | Next.js 16 + Supabase + Tailwind CSS

---

## 📌 Projeye Genel Bakış

**Mutenaa**, zamansız ve özgün kadın giyimine odaklanan bir butik e-ticaret platformudur. Next.js App Router mimarisi üzerine inşa edilmiş olup Supabase'i hem veritabanı hem de dosya depolama (Storage) için kullanmaktadır. Proje iki ana bölümden oluşur: müşteri vitrini `(shop)` ve yönetim paneli `(admin)`.

**Teknoloji Yığını:**
- **Framework:** Next.js 16.2.4 (App Router)
- **UI Kütüphanesi:** React 19.2.5
- **Stil:** Tailwind CSS 3.4.1
- **Veritabanı & Auth:** Supabase (PostgreSQL + RLS)
- **Depolama:** Supabase Storage
- **Dil:** TypeScript 5
- **Fontlar:** Inter (body), Archivo Black (başlıklar)

---

## ✅ Tamamlanan Özellikler

### 1. Veritabanı Mimarisi
- `products` — Ürün bilgileri (başlık, slug, fiyat, stok, görsel, aktiflik)
- `categories` — Koleksiyonlar (ad, slug, açıklama, görsel)
- `product_images` — Ürün görselleri (çoklu, sıralı)
- `category_products` — Ürün-koleksiyon many-to-many ilişkisi
- `orders` — Sipariş başlıkları (müşteri bilgileri, toplam tutar, durum)
- `order_items` — Sipariş kalemleri (ürün, adet, birim fiyat)
- RLS politikaları tüm tablolarda aktif
- Supabase Storage entegrasyonu (görsel yükleme)

### 2. Müşteri Vitrini (shop)

| Sayfa | Durum | Notlar |
|---|---|---|
| Ana Sayfa `/` | ✅ Tamamlandı | Hero + ProductGrid + VideoSection + Footer |
| Koleksiyonlar `/collections` | ✅ Tamamlandı | Dinamik masonry grid layout |
| Koleksiyon Detayı `/collections/[slug]` | ✅ Tamamlandı | Many-to-many üzerinden ürün listesi |
| Ürün Detayı `/product/[slug]` | ✅ Büyük ölçüde tamamlandı | Görsel galeri, beden/adet seçimi, sepete ekle UI |

### 3. Admin Paneli (admin)

| Sayfa | Durum | Notlar |
|---|---|---|
| Giriş `/login` | ✅ Tamamlandı | Supabase Auth ile email/şifre girişi |
| Dashboard `/dashboard` | ✅ Tamamlandı | Ürün, sipariş, gelir istatistikleri |
| Ürün Listesi `/dashboard/products` | ✅ Tamamlandı | Tablo görünümü, aktif/pasif toggle, silme |
| Yeni Ürün `/dashboard/products/new` | ✅ Tamamlandı | Çoklu görsel yükleme, slug otomatik üretimi |
| Ürün Düzenleme `/dashboard/products/[id]` | ✅ Tamamlandı | Mevcut verileri düzenleme |
| Koleksiyon Yönetimi `/dashboard/collections` | ✅ Tamamlandı | CRUD, görsel yükleme |
| Koleksiyon Ürünleri `/dashboard/collections/[id]/products` | ✅ Tamamlandı | Ürün ekleme/çıkarma |

### 4. Bileşenler

| Bileşen | Durum | Açıklama |
|---|---|---|
| `Header.tsx` | ✅ Tamamlandı | Hover mega menu, mobil hamburger menü |
| `HeaderProduct.tsx` | ✅ Tamamlandı | Ürün/koleksiyon sayfaları için header |
| `HeroSection.tsx` | ✅ Tamamlandı | Tam ekran hero, smooth scroll |
| `ProductGrid.tsx` | ✅ Tamamlandı | 3 sütun grid, hover görsel geçişi, carousel |
| `VideoSection.tsx` | ⚠️ Kısmen | UI tamamlandı, video ID placeholder |
| `Footer.tsx` | ⚠️ Kısmen | UI tamamlandı, linkler placeholder |
| `ImageUpload.tsx` | ✅ Tamamlandı | Tek görsel yükleme (Supabase Storage) |
| `MultiImageUpload.tsx` | ✅ Tamamlandı | Çoklu görsel, sürükle-bırak sıralama |
| `CategoryImageUpload.tsx` | ✅ Tamamlandı | Koleksiyon görseli yükleme |

### 5. API Routes

| Route | Metod | Durum |
|---|---|---|
| `/api/products` | GET | ✅ Tüm aktif ürünleri döner |
| `/api/products/[slug]` | GET | ✅ Slug'a göre ürün detayı |
| `/api/test-supabase` | GET | ✅ Bağlantı testi |

---

## ❌ Eksik Sayfalar ve Özellikler

### Kritik Eksikler (Öncelikli)

#### 1. Sepet Sistemi — Hiç Yok
Ürün sayfasında "Sepete Ekle" ve "Şimdi Al" butonları görsel olarak mevcut ancak hiçbir işlev bağlı değil. Sepet state yönetimi, sepet sayfası ve sepet drawer/modal bileşeni tamamen eksik.

**Yapılması gerekenler:**
- Global sepet state'i (React Context veya Zustand)
- Sepet drawer/sidebar bileşeni
- Sepet sayfası `/cart`
- Sepete ekleme, çıkarma, adet güncelleme işlemleri
- Sepet ikonunda ürün sayısı badge'i

#### 2. Ödeme / Checkout Sistemi — Hiç Yok
Sipariş tabloları veritabanında tanımlı ama hiçbir checkout akışı yok. Ödeme entegrasyonu (iyzico, Stripe, PayTR vb.) yapılmamış.

**Yapılması gerekenler:**
- Checkout sayfası `/checkout`
- Müşteri bilgileri formu (ad, e-posta, telefon, adres)
- Ödeme entegrasyonu (iyzico önerilir — Türkiye için)
- Sipariş oluşturma API'si (`POST /api/orders`)
- Sipariş onay sayfası `/order/[id]/confirmation`
- Stok düşme işlemi (sipariş sonrası `stock_quantity` güncelleme)

#### 3. Sipariş Yönetimi — Admin Panelinde Eksik
Admin sidebar'da "Siparişler" linki var (`/dashboard/orders`) ama sayfa oluşturulmamış. Tıklandığında 404 verir.

**Yapılması gerekenler:**
- `/dashboard/orders` — Sipariş listesi sayfası
- `/dashboard/orders/[id]` — Sipariş detay sayfası
- Sipariş durumu güncelleme (pending → paid → shipped → cancelled)
- Sipariş filtreleme ve arama

#### 4. Kullanıcı Hesabı — Eksik
Header'da kullanıcı ikonu var ama hiçbir işlev bağlı değil. Müşteri kaydı ve giriş sistemi yok.

**Yapılması gerekenler:**
- Müşteri kayıt sayfası `/register`
- Müşteri giriş sayfası `/account/login`
- Hesap sayfası `/account` (profil, sipariş geçmişi)
- Sipariş geçmişi `/account/orders`
- Şifre sıfırlama akışı

#### 5. Arama Fonksiyonu — Eksik
Header'da arama ikonu var ama tıklandığında hiçbir şey olmuyor.

**Yapılması gerekenler:**
- Arama modal/overlay bileşeni
- Supabase full-text search veya `ilike` sorgusu
- Arama sonuçları sayfası `/search?q=...`
- Anlık arama önerileri (debounce ile)

---

### Orta Öncelikli Eksikler

#### 6. Eksik Sayfalar
Aşağıdaki sayfalar Header veya Footer'da linkleniyor ama mevcut değil:

| Sayfa | Nerede Linkleniyor | Öncelik |
|---|---|---|
| `/about` | Header nav, Footer | Orta |
| `/shop` | Header nav, mobil menü | Yüksek |
| `/contact` | Footer "Bizimle iletişime geçin" | Orta |
| `/faq` | Footer "Sık sorulanlar" | Düşük |
| `/shipping` | Footer "Kargo süreci" | Orta |
| `/returns` | Footer "İade süreci" | Orta |

#### 7. Header Mega Menu — Hardcoded
Mega menüdeki kategoriler (Barbecue, Dipping, Gifts, Merch) sabit kodlanmış. Veritabanından dinamik olarak çekilmeli. Ayrıca bu kategoriler projenin gerçek ürün kategorileriyle (Elbise, Korse, Takım, Takı, Eldiven, Çiçek) uyuşmuyor.

**Yapılması gerekenler:**
- Mega menü kategorilerini Supabase'den çek
- Kategori görselleri mega menüde göster
- Hardcoded "Barbecue/Dipping/Gifts/Merch" linklerini kaldır

#### 8. VideoSection — Placeholder Video
`VideoSection.tsx` içinde YouTube video ID'si `dQw4w9WgXcQ` (Rick Roll) olarak hardcoded. Gerçek marka videosu eklenmeli.

#### 9. Footer Linkleri — Tümü `#` Placeholder
Footer'daki tüm linkler `href="#"` ile bırakılmış. Gerçek sayfalara yönlendirilmeli.

#### 10. Ürün Sayfası Görsel Galerisi — Eksik
`/product/[slug]` sayfasında ana görselin altında 4 adet placeholder görsel var. Bunlar `product_images` tablosundan gerçek görseller çekecek şekilde güncellenmeli. Şu an ana görsel 4 kez tekrar ediyor.

**Yapılması gerekenler:**
- `product_images` tablosundan görselleri çek
- Thumbnail tıklandığında ana görseli değiştir
- Görsel zoom özelliği (opsiyonel)

#### 11. Fiyat Para Birimi Tutarsızlığı
Bazı yerlerde `$` (dolar), bazı yerlerde `₺` (Türk lirası) kullanılıyor. Proje Türkiye pazarına yönelik olduğu için `₺` ile standardize edilmeli.

---

### Düşük Öncelikli Eksikler

#### 12. Ürün Filtreleme ve Sıralama
Koleksiyon detay sayfasında filtreleme yok. Müşteri fiyata, yeniliğe veya stok durumuna göre sıralayamıyor.

#### 13. Favoriler / Wishlist
Ürün favorileme sistemi yok. Müşteriler beğendikleri ürünleri kaydedemez.

#### 14. Ürün Yorumları ve Puanlama
Ürün sayfasında yorum/rating sistemi yok. Veritabanında bu tablolar da tanımlı değil.

#### 15. SEO Optimizasyonu
- Ürün ve koleksiyon sayfalarında dinamik `metadata` (title, description, og:image) yok
- `sitemap.xml` ve `robots.txt` yok
- Structured data (JSON-LD) yok

#### 16. E-posta Bildirimleri
- Sipariş onay e-postası yok
- Kargo bildirimi yok
- Newsletter aboneliği Footer'da var ama backend yok

#### 17. Admin Güvenliği — Middleware Eksik
`/dashboard` rotaları giriş yapmamış kullanıcılara açık olabilir. Supabase middleware ile oturum kontrolü yapılmalı.

#### 18. Stok Takibi
Ürün sayfasında stok gösteriliyor ama sipariş oluşturulduğunda stok otomatik düşmüyor. Manuel güncelleme gerekiyor.

#### 19. Ürün Varyantları
Beden seçimi UI'da var (XS, S, M, L, XL) ama veritabanında varyant tablosu yok. Her beden için ayrı stok takibi yapılamıyor.

#### 20. Boş Dizin
`mutenaa/src/app/(shop)/product/[id]/` dizini boş. Silinmeli veya kullanılmalı.

---

## 🗂️ Dosya Yapısı — Mevcut Durum

```
mutenaa/
├── src/
│   ├── app/
│   │   ├── (shop)/
│   │   │   ├── layout.tsx              ✅
│   │   │   ├── page.tsx                ✅ Ana sayfa
│   │   │   ├── collections/
│   │   │   │   ├── page.tsx            ✅ Koleksiyon listesi
│   │   │   │   └── [slug]/page.tsx     ✅ Koleksiyon detayı
│   │   │   └── product/
│   │   │       ├── [id]/               ⚠️ BOŞ DİZİN — silinmeli
│   │   │       └── [slug]/page.tsx     ✅ Ürün detayı
│   │   ├── (admin)/
│   │   │   ├── layout.tsx              ✅ Sidebar
│   │   │   └── dashboard/
│   │   │       ├── page.tsx            ✅ Dashboard
│   │   │       ├── products/
│   │   │       │   ├── page.tsx        ✅ Ürün listesi
│   │   │       │   ├── new/page.tsx    ✅ Yeni ürün
│   │   │       │   └── [id]/page.tsx   ✅ Ürün düzenleme
│   │   │       ├── collections/
│   │   │       │   ├── page.tsx        ✅ Koleksiyon yönetimi
│   │   │       │   └── [id]/products/page.tsx ✅
│   │   │       └── orders/             ❌ SAYFA YOK — 404 veriyor
│   │   ├── login/page.tsx              ✅
│   │   ├── layout.tsx                  ✅
│   │   ├── globals.css                 ✅
│   │   └── api/
│   │       ├── products/route.ts       ✅
│   │       ├── products/[slug]/route.ts ✅
│   │       └── test-supabase/route.ts  ✅
│   ├── components/
│   │   ├── Header.tsx                  ✅ (mega menu hardcoded)
│   │   ├── HeaderProduct.tsx           ✅
│   │   ├── HeroSection.tsx             ✅
│   │   ├── ProductGrid.tsx             ✅
│   │   ├── VideoSection.tsx            ⚠️ (video ID placeholder)
│   │   ├── Footer.tsx                  ⚠️ (linkler placeholder)
│   │   ├── ImageUpload.tsx             ✅
│   │   ├── MultiImageUpload.tsx        ✅
│   │   └── CategoryImageUpload.tsx     ✅
│   ├── lib/
│   │   └── supabase/
│   │       ├── client.ts               ✅
│   │       ├── server.ts               ✅
│   │       ├── middleware.ts           ✅
│   │       └── types.ts                ✅ (6 tablo tanımlı)
│   └── assets/images/                  ✅ (yerel görseller)
├── public/images/                      ✅ (ürün görselleri)
├── next.config.ts                      ✅
├── tailwind.config.ts                  ✅
└── package.json                        ✅
```

---

## 🗄️ Veritabanı Şeması — Mevcut Durum

```
categories          ✅ Kullanımda
  id, name, slug, description, image_url, created_at

products            ✅ Kullanımda
  id, category_id, title, slug, description,
  price, stock_quantity, image_url, is_active, created_at

product_images      ✅ Kullanımda
  id, product_id, image_url, display_order, created_at

category_products   ✅ Kullanımda (many-to-many)
  id, category_id, product_id, created_at

orders              ⚠️ Tanımlı ama kullanılmıyor
  id, order_number, customer_name, customer_email,
  customer_phone, shipping_address, total_amount, status, created_at

order_items         ⚠️ Tanımlı ama kullanılmıyor
  id, order_id, product_id, quantity, unit_price, total_price
```

**Eksik Tablolar:**
- `product_variants` — Beden/renk varyantları ve stok takibi
- `cart_items` — Kalıcı sepet (oturum açmış kullanıcılar için)
- `wishlists` — Favoriler
- `reviews` — Ürün yorumları
- `newsletter_subscribers` — E-posta aboneleri

---

## 🎨 Tasarım Durumu

### Tamamlanan
- Responsive layout (mobil, tablet, masaüstü)
- Hero section (tam ekran görsel, smooth scroll)
- Ürün grid (3 sütun, hover görsel geçişi)
- Koleksiyon masonry grid
- Mega menu animasyonu
- Mobil hamburger menü

### Eksikler
- Renk paleti `tailwind.config.ts`'e değişken olarak eklenmemiş (hardcoded hex kullanımı var)
- `colorpalette.txt` dosyası boş — marka renkleri belirlenmemiş
- Ürün sayfası görsel galerisi (thumbnail tıklama)
- Loading skeleton bileşenleri yok (spinner var ama skeleton daha iyi UX sağlar)
- Toast/notification sistemi yok (işlem başarı/hata bildirimleri)
- Boş durum (empty state) tasarımları eksik

---

## 🔐 Güvenlik Durumu

| Konu | Durum | Açıklama |
|---|---|---|
| RLS Politikaları | ✅ Aktif | Tüm tablolarda |
| Admin Route Koruması | ⚠️ Eksik | Middleware ile oturum kontrolü yok |
| Supabase Storage Güvenliği | ✅ Var | Storage policy dosyaları mevcut |
| Environment Variables | ✅ Var | `.env.example` mevcut |
| Input Validasyonu | ⚠️ Kısmi | Sadece HTML5 `required` kullanılıyor |
| CSRF Koruması | ⚠️ Kontrol edilmeli | Next.js varsayılan koruması var |

**Kritik Güvenlik Notu:** `/dashboard` rotaları şu an middleware ile korunmuyor olabilir. `src/middleware.ts` dosyasının varlığı kontrol edilmeli ve tüm `/dashboard/*` rotaları için oturum doğrulaması yapılmalı.

---

## 📦 Bağımlılıklar

```json
Üretim:
  next: ^16.2.4
  react: ^19.2.5
  react-dom: ^19.2.5
  @supabase/ssr: ^0.10.2
  @supabase/supabase-js: ^2.105.1

Geliştirme:
  tailwindcss: ^3.4.1
  typescript: ^5
  tsx: ^4.21.0
  dotenv: ^17.4.2
```

**Eksik Bağımlılıklar (ihtiyaç duyulacak):**
- `zustand` veya `jotai` — Sepet state yönetimi
- `react-hot-toast` veya `sonner` — Bildirim sistemi
- `zod` — Form validasyonu
- `@tanstack/react-query` — Veri fetching optimizasyonu (opsiyonel)
- Ödeme kütüphanesi (iyzico SDK veya Stripe)

---

## 📊 Tamamlanma Oranı

| Alan | Tamamlanma | Notlar |
|---|---|---|
| Veritabanı Şeması | %75 | Varyant, wishlist, review tabloları eksik |
| Müşteri Vitrini UI | %80 | Sepet, checkout, hesap sayfaları eksik |
| Admin Paneli | %70 | Sipariş yönetimi eksik |
| API Routes | %40 | Sipariş, sepet, arama API'leri eksik |
| Ödeme Sistemi | %0 | Hiç başlanmadı |
| Kullanıcı Hesabı | %10 | Sadece admin girişi var |
| SEO | %20 | Temel metadata var, dinamik değil |
| **Genel** | **~60%** | |

---

## 🗺️ Önerilen Geliştirme Sırası

### Aşama 1 — Temel Alışveriş Deneyimi (Öncelikli)
1. Header mega menüsünü veritabanından dinamik hale getir
2. Ürün sayfası görsel galerisini `product_images` tablosuna bağla
3. Fiyat para birimini `₺` olarak standardize et
4. Sepet sistemi (Context + drawer + sayfa)
5. `/shop` sayfasını oluştur (tüm ürünler, filtreleme)

### Aşama 2 — Satış Altyapısı
6. Checkout sayfası ve müşteri bilgileri formu
7. Ödeme entegrasyonu (iyzico veya PayTR)
8. Sipariş oluşturma API'si
9. Sipariş onay sayfası
10. Admin sipariş yönetimi sayfası

### Aşama 3 — Müşteri Deneyimi
11. Müşteri hesabı (kayıt, giriş, profil)
12. Sipariş geçmişi
13. Arama fonksiyonu
14. Ürün filtreleme ve sıralama

### Aşama 4 — İçerik ve SEO
15. `/about`, `/contact`, `/faq`, `/shipping`, `/returns` sayfaları
16. Dinamik metadata (title, description, og:image)
17. Sitemap ve robots.txt
18. Footer linklerini gerçek sayfalara bağla

### Aşama 5 — Gelişmiş Özellikler
19. Favoriler sistemi
20. Ürün yorumları
21. E-posta bildirimleri
22. Ürün varyantları (beden/renk bazlı stok)
23. Newsletter backend entegrasyonu

---

## ⚠️ Bilinen Sorunlar ve Teknik Borçlar

1. **Hardcoded mega menu kategorileri** — "Barbecue, Dipping, Gifts, Merch" gerçek ürün kategorileriyle uyuşmuyor
2. **Rick Roll video** — `VideoSection.tsx` içinde `dQw4w9WgXcQ` ID'li placeholder video
3. **Boş dizin** — `src/app/(shop)/product/[id]/` dizini boş, silinmeli
4. **Para birimi tutarsızlığı** — `$` ve `₺` karışık kullanılıyor
5. **`FormEvent` deprecation uyarısı** — `Footer.tsx` içinde
6. **Admin middleware eksikliği** — Dashboard rotaları korumasız olabilir
7. **Benzer ürünler bölümü** — Ürün sayfasında "Benzer Ürünler" tüm ürünleri gösteriyor, kategori bazlı filtreleme yok
8. **`any` type kullanımı** — Admin sayfalarında `(supabase.from('categories') as any)` gibi type bypass'lar var
9. **`colorpalette.txt` boş** — Marka renk paleti belirlenmemiş, Tailwind config'e eklenmemiş
10. **`README.md` varsayılan** — Next.js default README, proje dokümantasyonu yok

# Mutenaa — Yapılacaklar Listesi
> Son Güncelleme: 2 Mayıs 2026

---

## 🎯 KRİTİK ÖNCELİKLER (Hemen Yapılmalı)

### ✅ Tamamlanan Fazlar:
- ✅ **FAZA 1:** Temel Altyapı (Ürün/Koleksiyon CRUD, Çoklu Görsel, Admin Panel)
- ✅ **FAZA 1.5:** Ürün Varyantları (Beden Sistemi)
- ✅ **FAZA 2:** Sepet Sistemi
- ✅ **FAZA 2.1:** Checkout ve IBAN Ödeme
- ✅ **FAZA 2.2:** Stok Yönetimi (Atomic Operations)
- ✅ **FAZA 3:** Admin Sipariş Yönetimi
- ✅ **FAZA 4:** E-posta Bildirimleri (Resend)
- ✅ **FAZA 5:** Kullanıcı Hesap Sistemi
- ✅ **BONUS:** Para Birimi Standardizasyonu (₺), updated_at Sistemi

---

## 📊 ÖNCELİK MATRİSİ

| # | Özellik | Öncelik | Etki | Süre | Durum |
|---|---------|---------|------|------|-------|
| 1 | E-posta Bildirimleri | 🔴 Kritik | Müşteri Deneyimi | 2-3h | ✅ TAMAMLANDI |
| 2 | Kullanıcı Hesap Sistemi | 🔴 Kritik | Sipariş Takibi | 3-4h | ✅ TAMAMLANDI |
| 3 | Sepet ve Checkout | 🔴 Kritik | Satış | 4-5h | ✅ TAMAMLANDI |
| 4 | Admin Sipariş Yönetimi | 🔴 Kritik | Operasyon | 2-3h | ✅ TAMAMLANDI |
| 5 | Ürün Varyantları | 🔴 Kritik | Stok Yönetimi | 3-4h | ✅ TAMAMLANDI |
| 6 | SEO Optimizasyonu | 🟡 Yüksek | Trafik/Satış | 2-3h | ⏳ Sırada |
| 7 | İçerik Sayfaları | 🟢 Orta | Güven/Bilgi | 2-3h | ⏳ Bekliyor |
| 8 | Kod Refactoring | 🟢 Orta | Kod Kalitesi | 2h | ⏳ Bekliyor |
| 9 | Performans İyileştirme | 🔵 Düşük | Hız | 1-2h | ⏳ Bekliyor |
| 10 | Favoriler/Yorumlar | 🔵 Düşük | Ekstra Özellik | 3-4h | ⏳ Bekliyor |

---

## 💡 ÖNERİLEN ÇALIŞMA PLANI

### **✅ Gün 1: Temel E-ticaret Altyapısı (8-10 saat) - TAMAMLANDI**
1. ✅ Ürün varyantları sistemi (beden/stok) (3-4h) - TAMAMLANDI
2. ✅ Sepet sistemi (Context + localStorage) (2-3h) - TAMAMLANDI
3. ✅ Checkout ve IBAN ödeme (2-3h) - TAMAMLANDI
4. ✅ Stok yönetimi (atomic operations) (1h) - TAMAMLANDI

### **✅ Gün 2: Admin ve E-posta (5-6 saat) - TAMAMLANDI**
1. ✅ Admin sipariş yönetimi (2-3h) - TAMAMLANDI
2. ✅ Resend entegrasyonu ve e-posta şablonları (2-3h) - TAMAMLANDI
3. ✅ E-posta tetikleyicileri (sipariş, ödeme, kargo) (1h) - TAMAMLANDI

### **✅ Gün 3: Kullanıcı Sistemi (3-4 saat) - TAMAMLANDI**
1. ✅ Kullanıcı kayıt/giriş sayfaları (1h) - TAMAMLANDI
2. ✅ Profil yönetimi (1h) - TAMAMLANDI
3. ✅ Sipariş geçmişi sayfası (1-2h) - TAMAMLANDI
4. ✅ RLS politikaları ve güvenlik (30dk) - TAMAMLANDI

### **Gün 4: SEO + İçerik (5-6 saat)**
1. 🔍 Server Components'e geçiş (2h)
2. 📄 Metadata ve sitemap (1h)
3. 📝 Hakkımızda, İletişim, Kargo sayfaları (2-3h)

### **Gün 5: Refactoring + Polish (3-4 saat)**
1. 🧹 Kod temizliği (2h)
2. 🎨 UI/UX iyileştirmeleri (1h)
3. 🐛 Test ve bug fix (1h)

**Toplam:** ~20 saat tamamlandı, 8-10 saat kaldı! 🚀

---

## 📧 1. E-POSTA BİLDİRİMLERİ ✅ TAMAMLANDI

### ✅ Tamamlanan Özellikler:

#### Resend Entegrasyonu
- ✅ Resend API kurulumu
- ✅ Email gönderme fonksiyonu (`src/lib/email.ts`)
- ✅ React Email şablonları
- ✅ Environment variables (RESEND_API_KEY)

#### E-posta Şablonları
- ✅ `OrderConfirmation.tsx` — Sipariş onay (IBAN + referans kodu)
- ✅ `PaymentConfirmed.tsx` — Ödeme onay
- ✅ `OrderShipped.tsx` — Kargo bildirimi

#### E-posta Tetikleyicileri
- ✅ Sipariş oluşturulduğunda e-posta gönder (POST /api/orders)
- ✅ Ödeme onaylandığında e-posta gönder (PATCH /api/orders/[id]/status)
- ✅ Kargoya verildiğinde e-posta gönder (PATCH /api/orders/[id]/status)

**Durum**: ✅ TAMAMLANDI
**Tarih**: 1 Mayıs 2026
**Süre**: ~2-3 saat

**Not:** Resend API key'i `.env.local` dosyasına eklenmeli ve production'da gerçek domain kullanılmalı.

---

## 👤 2. KULLANICI HESAP SİSTEMİ ✅ TAMAMLANDI

### ✅ Tamamlanan Özellikler:

#### Kayıt ve Giriş
- ✅ `/register` — Müşteri kayıt sayfası (Supabase Auth)
- ✅ `/login` — Giriş sayfası
- ✅ Şifre sıfırlama akışı (`/forgot-password`, `/reset-password`)
- ✅ Header'daki kullanıcı menüsü (UserMenu component)
- ✅ Auth callback route (`/auth/callback`)

#### Hesap Sayfaları
- ✅ `/account` — Profil bilgileri ve hesap özeti
- ✅ `/account/orders` — Sipariş geçmişi
- ✅ `/account/orders/[id]` — Sipariş detay
- ✅ `/account/profile` — Profil düzenleme
- ✅ `/account/addresses` — Adres yönetimi
- ✅ **Ödeme bekleyen siparişler için IBAN bilgilerini tekrar göster**

#### Veritabanı
- ✅ `user_profiles` tablosu oluşturuldu
- ✅ `orders` tablosuna `user_id` kolonu eklendi
- ✅ RLS politikaları: Kullanıcılar sadece kendi siparişlerini görebilir
- ✅ Database trigger: Yeni kullanıcı kaydında otomatik profil oluşturma

#### Middleware ve Güvenlik
- ✅ `/account/*` rotaları korumalı (giriş gerekli)
- ✅ `/dashboard/*` rotaları korumalı (admin)
- ✅ Giriş yapmış kullanıcılar login/register'a erişemez
- ✅ Redirect parametresi ile geri dönüş

#### Sipariş Entegrasyonu
- ✅ Giriş yapmış kullanıcıların siparişleri otomatik bağlanır
- ✅ Misafir kullanıcılar da sipariş verebilir (guest checkout)
- ✅ Sipariş API'si user_id desteği eklenmiş

**Durum**: ✅ TAMAMLANDI
**Tarih**: 1 Mayıs 2026
**Süre**: ~3 saat

---

## 🔍 3. SEO OPTİMİZASYONU (YÜKSEK ÖNCELİK)

### Neden Kritik?
- ❌ Google'da görünmüyorsanız organik trafik yok
- ❌ Ürün sayfaları Client Component olduğu için SEO zayıf
- ❌ Sosyal medyada paylaşıldığında önizleme görseli yok

### Yapılacaklar:
- [ ] **Server Components'e Geçiş**
  - `/product/[slug]/page.tsx` → Server Component
  - `/collections/[slug]/page.tsx` → Server Component
  - Sadece interaktif kısımları Client Component yap

- [ ] **Dinamik Metadata**
  - Ürün sayfası: title, description, og:image
  - Koleksiyon sayfası metadata
  - Ana sayfa metadata

- [ ] **Sitemap ve Robots**
  - `app/sitemap.ts` oluştur (ürünler, koleksiyonlar)
  - `app/robots.ts` oluştur

- [ ] **Structured Data (JSON-LD)**
  - Ürün sayfasında Product schema
  - Ana sayfada Organization schema

**Tahmini Süre:** 2-3 saat | **Etki:** 🔥 Yüksek

---

## 🧹 4. KOD KALİTESİ VE REFACTORING (ORTA ÖNCELİK)

### Yapılacaklar:
- [ ] Header component birleştirme (`Header.tsx` + `HeaderProduct.tsx`)
- [ ] Upload hook oluşturma (`useImageUpload.ts`)
- [ ] Type definitions düzenleme (`error: any` → `error instanceof Error`)
- [ ] Boş dizin temizliği (`src/app/(shop)/product/[id]/`)

**Tahmini Süre:** 2 saat | **Etki:** 🟢 Orta

---

## � 5. İÇERİK SAYFALARI (ORTA ÖNCELİK)

### Yapılacaklar:
- [ ] `/about` — Hakkımızda (marka hikayesi, misyon)
- [ ] `/contact` — İletişim (form, telefon, e-posta, adres)
- [ ] `/shipping` — Kargo süreci (süreler, ücretler)
- [ ] `/returns` — İade süreci (koşullar, 14 gün)
- [ ] `/faq` — Sık sorulan sorular
- [ ] Footer linklerini gerçek sayfalara yönlendir

**Tahmini Süre:** 2-3 saat | **Etki:** 🟢 Orta

---

## 🚀 6. PERFORMANS İYİLEŞTİRMELERİ (DÜŞÜK ÖNCELİK)

### Yapılacaklar:
- [ ] N+1 sorgu problemini çöz (join kullan)
- [ ] `unoptimized` prop kullanımını kaldır
- [ ] Skeleton UI bileşenleri oluştur
- [ ] Responsive iyileştirmeler

**Tahmini Süre:** 1-2 saat | **Etki:** 🔵 Düşük

---

## 🌟 7. GELİŞMİŞ ÖZELLİKLER (DÜŞÜK ÖNCELİK)

### Yapılacaklar:
- [ ] Favoriler sistemi (`wishlists` tablosu)
- [ ] Ürün yorumları (`reviews` tablosu)
- [ ] Newsletter entegrasyonu
- [ ] Google Analytics
- [ ] Arama fonksiyonu (Header'daki arama ikonu çalışır hale getir)
- [ ] Ürün filtreleme ve sıralama (koleksiyon sayfalarında)
- [ ] Kargo entegrasyonu (takip numarası)
- [ ] Fatura sistemi (PDF oluşturma)

**Tahmini Süre:** 4-5 saat | **Etki:** 🔵 Düşük

---

## ✅ TAMAMLANAN ÖZELLİKLER

### Faz 1: Temel Altyapı (30 Nisan 2026)
- ✅ Veritabanı şeması (7 tablo, RLS aktif)
- ✅ Next.js App Router kurulumu ((shop) + (admin) + (auth) route groups)
- ✅ Supabase Auth (admin + kullanıcı girişi)
- ✅ Admin CRUD işlemleri (ürün, koleksiyon)
- ✅ Çoklu görsel yükleme sistemi (Supabase Storage)
- ✅ Ana sayfa (Hero + ProductGrid + VideoSection)
- ✅ Koleksiyonlar sayfası (masonry grid)
- ✅ Koleksiyon detay sayfası (many-to-many ilişki)
- ✅ Ürün detay sayfası (görsel galeri, beden seçimi)
- ✅ Middleware route koruması
- ✅ Para birimi standardizasyonu (₺ - formatPrice utility)
- ✅ updated_at sistemi (trigger'lar, recent activities view)

### Faz 1.5: Ürün Varyantları Sistemi (30 Nisan 2026)
- ✅ **product_variants Tablosu**
  - Beden bazlı stok takibi (XS, S, M, L, XL, ONE_SIZE)
  - SKU desteği
  - RLS politikaları
  - Unique constraint (product_id, size)

- ✅ **Stok Yönetimi Fonksiyonları**
  - decrement_variant_stock() - Atomic stok düşürme
  - increment_variant_stock() - Stok geri ekleme (iptal için)
  - get_product_total_stock() - Toplam stok hesaplama
  - get_available_sizes() - Stokta olan bedenleri listele

- ✅ **Frontend Entegrasyonu**
  - ProductInteractive component (beden seçimi)
  - VariantManager component (admin beden/stok yönetimi)
  - Stok durumu gösterimi ("Stokta 15 adet", "Son 3 adet!")
  - Stok kontrolü (yetersiz stokta buton disabled)

### Faz 2: Sepet Sistemi (30 Nisan 2026)
- ✅ **Cart Context**
  - Global sepet state (React Context API)
  - localStorage ile kalıcılık
  - Sepete ekleme/çıkarma/güncelleme
  - Varyant bazlı sepet (beden bilgisi ile)

- ✅ **Sepet UI**
  - Sepet drawer/sidebar
  - Sepet sayfası (/cart)
  - Header'da sepet ikonu + badge (ürün sayısı)
  - Adet değiştirme
  - Ürün çıkarma
  - Ara toplam ve toplam hesaplama

### Faz 2.1: Checkout ve IBAN Ödeme (30 Nisan 2026)
- ✅ **Checkout Sayfası** (/checkout)
  - Müşteri bilgileri formu (ad, e-posta, telefon, adres)
  - Form validasyonu (client-side)
  - Sepet özeti gösterimi
  - Boş sepet kontrolü

- ✅ **Sipariş Oluşturma**
  - POST /api/orders endpoint
  - Benzersiz sipariş numarası (MUT-YYYY-NNNN)
  - orders + order_items tablolarına kayıt
  - Stok kontrolü ve validasyon
  - user_id desteği (giriş yapmış kullanıcılar için)
  - Guest checkout desteği

- ✅ **IBAN Ödeme Sayfası** (/order/[orderNumber]/payment)
  - IBAN bilgisi gösterimi (env'den)
  - Toplam tutar
  - Referans kodu (sipariş numarası)
  - Kopyala butonları (IBAN, tutar, referans)
  - Ödeme talimatları
  - Sipariş detayları

### Faz 2.2: Stok Yönetimi (30 Nisan 2026)
- ✅ Atomic stok düşürme (race condition koruması)
- ✅ Sipariş oluşturulduğunda otomatik stok düşürme
- ✅ Sipariş iptalinde otomatik stok geri ekleme
- ✅ Stok fonksiyonları (RPC)
- ✅ Stok trigger'ları

### Faz 3: Admin Sipariş Yönetimi (30 Nisan 2026)
- ✅ **Sipariş Listesi** (/dashboard/orders)
  - Tablo görünümü
  - Durum filtreleri (Tümü, Bekleyen, Ödendi, Kargoda)
  - Arama (sipariş no, müşteri adı, e-posta)
  - Durum badge'leri (renkli)
  - Sipariş sayıları

- ✅ **Sipariş Detay** (/dashboard/orders/[id])
  - Sipariş bilgileri (numara, tarih, durum)
  - Sipariş kalemleri (ürün, beden, adet, fiyat)
  - Müşteri bilgileri
  - Teslimat adresi
  - Durum güncelleme butonları
  - İptal butonu (stok geri ekleme ile)

- ✅ **Sipariş Akışı**
  - pending_payment → paid → shipped → delivered
  - Her aşamada iptal edilebilir
  - Stok otomatik yönetimi

- ✅ **RLS Politikaları**
  - Orders: INSERT (herkes), SELECT/UPDATE (authenticated)
  - Order items: INSERT (herkes), SELECT (authenticated)

### Faz 4: E-posta Bildirimleri (1 Mayıs 2026)
- ✅ **Resend Entegrasyonu**
  - Resend API kurulumu
  - Email gönderme fonksiyonu (src/lib/email.ts)
  - React Email şablonları

- ✅ **E-posta Şablonları**
  - OrderConfirmation.tsx - Sipariş onay (IBAN bilgileri)
  - PaymentConfirmed.tsx - Ödeme onay
  - OrderShipped.tsx - Kargo bildirimi

- ✅ **E-posta Tetikleyicileri**
  - Sipariş oluşturulduğunda (POST /api/orders)
  - Ödeme onaylandığında (PATCH /api/orders/[id]/status)
  - Kargoya verildiğinde (PATCH /api/orders/[id]/status)

### Faz 5: Kullanıcı Hesap Sistemi (1 Mayıs 2026)
- ✅ **Authentication**
  - Kayıt sayfası (/register)
  - Giriş sayfası (/login)
  - Şifre sıfırlama (/forgot-password, /reset-password)
  - Auth callback route (/auth/callback)
  - Email doğrulama
  - Otomatik profil oluşturma (database trigger)

- ✅ **Kullanıcı Sayfaları**
  - Hesap özeti (/account)
  - Profil düzenleme (/account/profile)
  - Sipariş geçmişi (/account/orders)
  - Sipariş detay (/account/orders/[id])
  - Adres yönetimi (/account/addresses)

- ✅ **Özellikler**
  - UserMenu component (Header'da dropdown)
  - Ödeme bekleyen siparişlerde IBAN gösterimi
  - Guest checkout desteği
  - Giriş yapmış kullanıcıların siparişleri otomatik bağlanır

- ✅ **Database**
  - user_profiles tablosu
  - orders.user_id kolonu
  - RLS politikaları (kullanıcılar sadece kendi verilerini görebilir)
  - Triggers (auto profile creation, updated_at)

- ✅ **Güvenlik**
  - Route koruması (/account/*, /dashboard/*)
  - Middleware ile session kontrolü
  - Redirect parametresi (giriş sonrası geri dönüş)
  - RLS ile database-level güvenlik

---

## 📌 ÖZEL NOTLAR

### IBAN Ödeme Sistemi Özeti:
```
Müşteri Akışı:
Sepet → Checkout → Sipariş Oluştur → IBAN Sayfası → Havale Yap → Bekle

Admin Akışı:
Dashboard → Siparişler → Banka Kontrol → Ödeme Onayla → Kargoya Ver
```

### Sipariş Durumları:
- `pending_payment` — Ödeme bekleniyor (sarı)
- `paid` — Ödeme onaylandı (yeşil)
- `shipped` — Kargoya verildi (mavi)
- `delivered` — Teslim edildi (gri)
- `cancelled` — İptal edildi (kırmızı, stok geri eklenir)

### Environment Variables:
```env
NEXT_PUBLIC_BANK_IBAN=TR00 0000 0000 0000 0000 0000 00
NEXT_PUBLIC_BANK_ACCOUNT_NAME=Mutenaa Tekstil Ltd. Şti.
NEXT_PUBLIC_BANK_NAME=Ziraat Bankası
RESEND_API_KEY=re_xxx
```

---

**🎉 Harika iş çıkardık! Temel e-ticaret özellikleri tamamlandı!**

**✅ Tamamlanan:** Sepet, Checkout, IBAN Ödeme, Admin Sipariş Yönetimi, E-posta Bildirimleri, Kullanıcı Hesap Sistemi, Ürün Varyantları, Stok Yönetimi

**⏳ Sırada:** SEO Optimizasyonu, İçerik Sayfaları, Kod Refactoring

**📊 İlerleme:** ~70% tamamlandı - Site satış yapmaya hazır! 🚀

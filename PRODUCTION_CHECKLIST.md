# 🚀 PRODUCTION CHECKLIST

**Proje:** Mutenaa E-Commerce  
**Tarih:** 11 Mayıs 2026  
**Durum:** ✅ Hazır

---

## ✅ 1. DATABASE (Supabase)

### RLS Policies
- ✅ Tüm tablolar için RLS aktif
- ✅ Public SELECT policies (aktif ürünler için)
- ✅ Admin full access policies
- ✅ User kendi verisini görebilir

### Functions
- ✅ `is_admin(UUID)` - Admin kontrolü (parametreli)
- ✅ `is_admin()` - Admin kontrolü (parametresiz)
- ✅ `sync_product_stock()` - Stok senkronizasyonu
- ✅ `update_updated_at_column()` - Timestamp güncelleme

### Storage
- ✅ `product-images` bucket oluşturuldu
- ✅ Public read policy
- ✅ Admin upload/delete policy

### Indexes
- ✅ `products.slug` - Unique index
- ✅ `categories.slug` - Unique index
- ✅ `orders.order_number` - Unique index
- ✅ `orders.user_id` - Index
- ✅ `order_items.order_id` - Index

---

## ✅ 2. ENVIRONMENT VARIABLES

### Gerekli Variables (Production)
```env
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# Site
NEXT_PUBLIC_SITE_URL=https://mutenaa.com

# Email (Resend)
RESEND_API_KEY=re_your_api_key
CONTACT_EMAIL=info@mutenaa.com

# Banka Bilgileri (Opsiyonel - Database'den de okunabilir)
NEXT_PUBLIC_BANK_NAME=Ziraat Bankası
NEXT_PUBLIC_BANK_ACCOUNT_NAME=Nurşin Esen
NEXT_PUBLIC_BANK_IBAN=TR36 0001 0006 2583 7311 9150 02

# Redis (Opsiyonel - Rate limiting için)
UPSTASH_REDIS_REST_URL=https://your-redis.upstash.io
UPSTASH_REDIS_REST_TOKEN=your-token
```

### Kontrol Edilecekler
- ✅ `.env.local` dosyası var
- ✅ `.env.example` güncel
- ⚠️ Production'da `NEXT_PUBLIC_SITE_URL` güncelle
- ⚠️ Production'da banka bilgilerini güncelle

---

## ✅ 3. AUTHENTICATION & AUTHORIZATION

### Middleware
- ✅ `/dashboard/*` - Admin only
- ✅ `/account/*` - Authenticated users only
- ✅ `/login`, `/register` - Redirect if logged in
- ✅ Admin API routes protected

### Admin User
- ✅ Admin kullanıcı oluşturuldu (`admin@gmail.com`)
- ✅ `user_profiles` tablosunda `role='admin'`
- ✅ `is_admin()` fonksiyonu çalışıyor

---

## ✅ 4. EMAIL SYSTEM

### Resend Configuration
- ✅ Resend API key ayarlandı
- ✅ Email templates oluşturuldu:
  - `OrderConfirmation.tsx` - Sipariş onay emaili
- ✅ Retry mechanism (3 deneme)
- ✅ Error handling

### Test Edilecekler
- ✅ Sipariş onay emaili gönderimi
- ⚠️ Production domain verification (Resend'de)
- ⚠️ SPF/DKIM records (Email deliverability için)

---

## ✅ 5. PAYMENT SYSTEM

### Banka Transferi
- ✅ Payment settings tablosu
- ✅ Admin panelinde düzenlenebilir
- ✅ Checkout sayfasında gösteriliyor
- ✅ Email'de banka bilgileri

### Kontrol Edilecekler
- ⚠️ Production banka bilgilerini güncelle
- ⚠️ IBAN doğrulama ekle (opsiyonel)

---

## ✅ 6. FEATURES

### Ürün Yönetimi
- ✅ Ürün ekleme/düzenleme/silme
- ✅ Çoklu görsel yükleme
- ✅ Varyant sistemi (bedenler)
- ✅ Stok yönetimi
- ✅ Kategori atama

### Sipariş Yönetimi
- ✅ Sipariş oluşturma
- ✅ Sipariş listeleme (admin + user)
- ✅ Sipariş detayı
- ✅ Durum güncelleme (pending → paid → shipped → delivered)
- ✅ İptal işlemi (stok iadesi)

### Kategori Yönetimi
- ✅ Kategori ekleme/düzenleme
- ✅ Kategori-ürün ilişkilendirme
- ✅ Kategori sayfaları

### Kullanıcı Hesabı
- ✅ Kayıt/Giriş/Çıkış
- ✅ Şifre sıfırlama
- ✅ Sipariş geçmişi
- ✅ Adres yönetimi

---

## ⚠️ 7. PRODUCTION DEPLOYMENT

### Vercel Deployment
```bash
# 1. Vercel'e deploy et
vercel --prod

# 2. Environment variables ekle (Vercel Dashboard)
# - Tüm .env.local değişkenlerini ekle
# - NEXT_PUBLIC_SITE_URL'i production URL ile değiştir

# 3. Domain bağla
# - Vercel Dashboard → Settings → Domains
# - mutenaa.com ekle
# - DNS kayıtlarını güncelle
```

### Supabase Production
- ⚠️ Production database backup al
- ⚠️ RLS policies test et
- ⚠️ Storage policies test et
- ⚠️ Rate limiting ayarla (opsiyonel)

### DNS Configuration
```
# A Record
@ → Vercel IP

# CNAME Record
www → cname.vercel-dns.com

# Email (Resend)
# SPF, DKIM records ekle
```

---

## ✅ 8. TESTING

### Functional Tests
- ✅ Admin login
- ✅ Ürün ekleme (görseller + varyantlar)
- ✅ Kategori ekleme
- ✅ Sipariş verme
- ✅ Email gönderimi
- ✅ Sipariş yönetimi
- ✅ Ödeme ayarları

### Security Tests
- ✅ RLS policies çalışıyor
- ✅ Admin routes korumalı
- ✅ API routes korumalı
- ✅ File upload güvenli

### Performance Tests
- ⚠️ Lighthouse score (>90)
- ⚠️ Image optimization
- ⚠️ Bundle size (<500KB)

---

## 📋 9. POST-LAUNCH TODO

### Monitoring
- [ ] Sentry/LogRocket entegrasyonu (error tracking)
- [ ] Google Analytics
- [ ] Uptime monitoring (UptimeRobot)

### SEO
- [ ] Sitemap.xml
- [ ] Robots.txt
- [ ] Meta tags (her sayfa için)
- [ ] Open Graph images
- [ ] Schema.org markup

### Performance
- [ ] Image CDN (Cloudinary/Imgix)
- [ ] Redis caching (Upstash)
- [ ] Database query optimization

### Features
- [ ] Ürün arama
- [ ] Ürün filtreleme (fiyat, beden, kategori)
- [ ] Wishlist
- [ ] Ürün yorumları
- [ ] Stok bildirimi

---

## 🎯 LAUNCH READY?

**Minimum Requirements:**
- ✅ Database hazır
- ✅ Admin paneli çalışıyor
- ✅ Sipariş sistemi çalışıyor
- ✅ Email gönderimi çalışıyor
- ⚠️ Production environment variables ayarlandı mı?
- ⚠️ Domain bağlandı mı?
- ⚠️ Email domain verified mı?

**Status:** 🟡 STAGING READY - Production deployment için environment variables ve domain gerekli


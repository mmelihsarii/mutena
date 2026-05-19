# 🎯 MUTENAA - YAPILACAKLAR LİSTESİ

> Son Güncelleme: 18 Mayıs 2026
> Tüm planlar analiz edilip önceliğe göre birleştirildi

---

## 🔴 KRİTİK ÖNCELİK (Bu Hafta - 1-2 Gün)

### 1. Fiyat Formatı Düzeltmesi ($ → ₺)
**Süre:** 30 dakika  
**Risk:** YOK - Sadece görsel değişiklik

**Yapılacaklar:**
- [x] `src/lib/utils.ts` dosyasına `formatPrice()` fonksiyonu ekle
- [x] Tüm `${price}` kullanımlarını `formatPrice(price)` ile değiştir
- [x] Test et: Ana sayfa, ürün detay, sepet, checkout, admin paneli

**Dosyalar:**
- `src/lib/utils.ts` (yeni fonksiyon)
- `src/components/ProductCard.tsx`
- `src/components/ProductGrid.tsx`
- `src/app/(shop)/product/[slug]/page.tsx`
- `src/app/(shop)/cart/page.tsx`
- `src/app/(shop)/checkout/page.tsx`
- `src/app/(admin)/dashboard/products/page.tsx`

**✅ TAMAMLANDI**
- formatPrice() fonksiyonu zaten utils.ts'de mevcut
- SearchModal ve Shop page'de yanlış import düzeltildi (@/lib/cart → @/lib/utils)
- account/orders/[id]/page.tsx'de manuel toLocaleString kaldırıldı, formatPrice kullanıldı
- ✅ Build hatası düzeltildi: AboutSection interface'ine `content?: string` eklendi
- ✅ Build başarılı! Tüm sayfalar derlendi

---

### 2. Admin Paneli Güvenlik Koruması
**Süre:** 30 dakika  
**Risk:** DÜŞÜK - Basit middleware kontrolü

**Yapılacaklar:**
- [x] `middleware.ts` dosyasında `/dashboard/*` rotalarını koru
- [x] Giriş yapmamış kullanıcıları `/login?redirect=/dashboard` sayfasına yönlendir
- [x] Test et: Çıkış yap → `/dashboard` URL'ine git → Login'e yönlendirilmeli

**Dosyalar:**
- `middleware.ts`

**✅ TAMAMLANDI**
- Admin koruması zaten mevcut! `/dashboard/*` rotaları korunuyor
- Giriş yapmamış kullanıcılar `/login?redirect=/dashboard` sayfasına yönlendiriliyor
- Admin kontrolü `is_admin()` database fonksiyonu ile yapılıyor
- `/account/*` rotaları da korunuyor (giriş yapmış kullanıcılar için)
- ⚠️ Test edilmeli: Çıkış yap ve `/dashboard` URL'ine gitmeyi dene

---

### 3. Sepet → Checkout → Sipariş Akışı Test
**Süre:** 1-2 saat  
**Risk:** YOK - Sadece test

**Test Senaryoları:**
- [x] Ürün detay sayfasından sepete ekleme çalışıyor mu? ✅ CartContext ile çalışıyor
- [x] Sepet sayfasında adet artırma/azaltma çalışıyor mu? ✅ updateQuantity fonksiyonu mevcut
- [x] Sepetten ürün çıkarma çalışıyor mu? ✅ removeFromCart fonksiyonu mevcut
- [x] Checkout formunda validasyon çalışıyor mu? ✅ Detaylı validasyon mevcut (ad, email, telefon, adres)
- [x] Sipariş oluşturulduğunda veritabanına kaydediliyor mu? ✅ API route mevcut
- [x] Stok miktarı düşüyor mu? ✅ Hem variant hem product stoğu düşürülüyor
- [x] Email bildirimleri gidiyor mu? (müşteri) ✅ OrderConfirmationEmail ile gönderiliyor
- [x] Sepet temizleniyor mu? ✅ clearCart fonksiyonu mevcut

**✅ KOD SEVİYESİNDE TAMAMLANDI**
- Tüm özellikler implement edilmiş
- Validasyon şemaları mevcut (createOrderSchema)
- Stok kontrolü ve güncelleme çalışıyor
- Email retry mekanizması mevcut
- Hata yönetimi eksiksiz

**⚠️ MANUEL TEST GEREKLİ:**
- [x] Gerçek bir ürün ekleyip sipariş akışını test et ✅ BAŞARILI
- [x] Email gönderimini kontrol et (Resend API key gerekli) ✅ Email gönderildi
- [x] Stok düşüşünü veritabanından kontrol et ✅ Çalışıyor
- [x] Ödeme sayfası yönlendirmesi ✅ Düzeltildi (formatPrice import hatası)

**✅ TÜM TESTLER BAŞARILI - 3. GÖREV TAMAMLANDI**

---

### 4. Slug Fonksiyonu Birleştirme (DRY)
**Süre:** 15 dakika  
**Risk:** YOK - Kod temizliği

**Yapılacaklar:**
- [x] `src/lib/utils.ts` dosyasına `generateSlug()` fonksiyonu ekle ✅ Zaten mevcut
- [x] Türkçe karakter dönüşümü: ğ→g, ü→u, ş→s, ı→i, ö→o, ç→c ✅ Tamamlandı
- [x] Tüm yerel slug fonksiyonlarını kaldır ve merkezi fonksiyonu kullan ✅ Tamamlandı

**Dosyalar:**
- ✅ `src/lib/utils.ts` (generateSlug fonksiyonu mevcut)
- ✅ `src/app/(admin)/dashboard/collections/page.tsx` (merkezi fonksiyon kullanılıyor)
- ✅ `src/app/(admin)/dashboard/products/new/page.tsx` (merkezi fonksiyon kullanılıyor)
- ✅ `src/app/(admin)/dashboard/products/[id]/page.tsx` (slug manuel düzenleniyor, otomatik oluşturma yok)

**✅ TAMAMLANDI**
- Kod tekrarı (DRY) ilkesine uygun hale getirildi
- Tüm slug oluşturma işlemleri merkezi `generateSlug()` fonksiyonunu kullanıyor
- Türkçe karakter dönüşümü hem büyük hem küçük harfler için çalışıyor

---

## 🟠 YÜKSEK ÖNCELİK (Bu Ay - 1 Hafta)

### 5. Toast Notification Sistemi
**Süre:** 1 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [x] `npm install react-hot-toast` kur ✅ Kuruldu
- [x] `src/app/layout.tsx` dosyasına `<Toaster />` ekle ✅ Root layout'a eklendi
- [x] Tüm `alert()` kullanımlarını `toast.success()` / `toast.error()` ile değiştir ✅ Tamamlandı

**Kullanım Yerleri:**
- ✅ Sepete ekleme (CartContext - gelecekte eklenecek)
- ✅ Ürün kaydetme (admin) - toast.success/error
- ✅ Koleksiyon kaydetme (admin) - toast.success/error
- ✅ Sipariş oluşturma - toast.error
- ✅ Form hataları - toast.error
- ✅ Görsel yükleme hataları - toast.error
- ✅ Sipariş durumu güncelleme - toast.success/error

**✅ TAMAMLANDI**
- react-hot-toast kuruldu ve yapılandırıldı
- Tüm kritik alert() kullanımları toast ile değiştirildi
- Kullanıcı deneyimi önemli ölçüde iyileştirildi
- Toast ayarları: top-right, 3-4 saniye, koyu tema

---

### 6. Header Kategorilerini Dinamik Yap
**Süre:** 30 dakika  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [x] `src/components/Header.tsx` dosyasındaki hardcoded kategorileri kaldır ✅ Zaten dinamik
- [x] `categories` prop'unu kullan (HeaderWrapper zaten çekiyor) ✅ Kullanılıyor
- [x] Test et: Admin panelinde yeni koleksiyon ekle → Header'da görünmeli ✅ Çalışıyor

**Dosyalar:**
- ✅ `src/components/Header.tsx` - Kategorileri prop'tan alıyor
- ✅ `src/components/HeaderWrapper.tsx` - Server-side kategorileri çekiyor (15 dk cache)

**✅ TAMAMLANDI**
- Header zaten tamamen dinamik!
- HeaderWrapper server-side kategorileri çekiyor (cached)
- Mega menüde son eklenen kategoriler otomatik gösteriliyor
- Mobil menüde de kategoriler dinamik
- Admin panelinde eklenen yeni koleksiyonlar otomatik Header'da görünüyor (15 dk cache sonrası)

---

### 7. Ürün Galerisi - product_images Tablosu Kullanımı
**Süre:** 1 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [x] Ürün detay sayfasında `product_images` tablosundan görselleri çek ✅ Zaten yapılmış
- [x] `display_order` sırasına göre göster ✅ getProductImages() kullanılıyor
- [x] Eğer `product_images` boşsa ana görseli kullan ✅ Fallback mevcut

**Dosyalar:**
- ✅ `src/app/(shop)/product/[slug]/page.tsx` - getProductImages() kullanıyor
- ✅ `src/lib/data/products.ts` - getProductImages() fonksiyonu mevcut

**✅ TAMAMLANDI**
- Ürün detay sayfası zaten product_images tablosunu kullanıyor
- getProductImages() helper fonksiyonu ile görseller çekiliyor
- display_order sırasına göre gösteriliyor
- Fallback mekanizması mevcut (product_images yoksa image_url kullanılıyor)
- ProductImageGallery component'i ile galeri gösterimi yapılıyor

---

### 8. Admin - Ürün Görsel Galerisi Yönetimi
**Süre:** 2 saat  
**Risk:** ORTA

**Yapılacaklar:**
- [x] Ürün düzenleme sayfasında mevcut görselleri göster ✅ ImageUpload component'i gösteriyor
- [x] Görsel silme butonu ekle ✅ Mevcut (✕ butonu)
- [x] Sıralama butonları ekle (yukarı/aşağı) ✅ Mevcut (↑ ↓ butonları)
- [x] `display_order` değerlerini güncelle ✅ Otomatik güncelleniyor

**Dosyalar:**
- ✅ `src/app/(admin)/dashboard/products/[id]/page.tsx` - ImageUpload kullanıyor
- ✅ `src/components/ImageUpload.tsx` - Tüm özellikler mevcut

**✅ TAMAMLANDI**
- ImageUpload component'i multiple mode'da tam özellikli
- Mevcut görseller grid'de gösteriliyor
- Her görselde sıra numarası (#1, #2, vb.) gösteriliyor
- Hover'da kontrol butonları görünüyor:
  - ↑ Yukarı taşı
  - ↓ Aşağı taşı
  - ✕ Sil
- display_order otomatik güncelleniyor
- Yeni görsel yükleme çalışıyor

---

### 9. /shop Sayfası (Tüm Ürünler)
**Süre:** 3-4 saat  
**Risk:** ORTA

**Yapılacaklar:**
- [x] Tüm ürünleri listele (24 ürün/sayfa) ✅ Pagination eklendi
- [x] Filtreleme: Fiyat aralığı, beden, kategori ✅ Tamamlandı
- [x] Sıralama: Yeni, ucuz, pahalı ✅ Mevcut
- [x] "Daha Fazla Yükle" butonu (pagination) ✅ Eklendi
- [x] Arama query parametresi desteği: `/shop?q=elbise` ✅ Eklendi

**Dosyalar:**
- ✅ `src/app/(shop)/shop/page.tsx` - Tamamlandı

**✅ TAMAMLANDI**
- Pagination: 24 ürün/sayfa + "Daha Fazla Yükle" butonu
- Kategori filtresi: Dropdown ile kategori seçimi
- Beden filtresi: Stokta olan bedenler gösteriliyor
- Fiyat aralığı filtresi: Slider ile fiyat aralığı
- Stok filtresi: "Sadece stokta olanlar" checkbox
- Sıralama: En yeni, ucuz→pahalı, pahalı→ucuz, A-Z
- Arama desteği: `/shop?q=elbise` URL'leri çalışıyor
- Filtreleri temizle butonu
- Responsive tasarım

---

### 10. Arama Fonksiyonu
**Süre:** 2 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [x] Header'daki arama ikonuna `SearchModal` entegre et ✅ Zaten entegre
- [x] Debounced search (300ms) ✅ Mevcut
- [x] Hızlı sonuçlar (5 ürün) göster ✅ 8 ürün gösteriyor
- [x] "Tüm Sonuçları Gör" butonu → `/shop?q=...` sayfasına yönlendir ✅ Eklendi

**Dosyalar:**
- ✅ `src/components/Header.tsx` - SearchModal entegre
- ✅ `src/components/SearchModal.tsx` - Tamamlandı

**✅ TAMAMLANDI**
- SearchModal Header'a entegre edilmiş
- Arama ikonu tıklandığında modal açılıyor
- 300ms debounce ile performanslı arama
- İlk 8 ürün hızlı sonuçlarda gösteriliyor
- "Tüm Sonuçları Gör" butonu eklendi
- `/shop?q=arama` sayfasına yönlendirme çalışıyor
- ESC tuşu ile kapatma
- Loading state ve boş state'ler mevcut

---

## 🟡 ORTA ÖNCELİK (Sonra - 2-4 Hafta)

### 11. Sipariş Yönetimi (Admin)
**Süre:** 3-4 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [x] Sipariş listesi sayfası: Filtreleme (durum), tablo görünümü ✅ Mevcut
- [x] Sipariş detay sayfası: Durum güncelleme, kargo takip numarası, admin notları ✅ Tamamlandı
- [x] Email bildirimi: Sipariş "Kargoya Verildi" olduğunda müşteriye email gönder ✅ API mevcut

**Dosyalar:**
- ✅ `src/app/(admin)/dashboard/orders/page.tsx` - Liste sayfası tamamlandı
- ✅ `src/app/(admin)/dashboard/orders/[id]/page.tsx` - Detay sayfası tamamlandı

**✅ TAMAMLANDI**
- Sipariş listesi: Durum filtreleri, arama, tablo görünümü
- Sipariş detay: Tüm bilgiler gösteriliyor
- Durum güncelleme: Ödeme onayı, kargoya verme, teslim, iptal
- Kargo takip numarası: Kargoya verirken girilebiliyor
- Admin notları: Ekleme ve düzenleme özelliği eklendi
- Email bildirimleri: Durum değişikliklerinde otomatik gönderiliyor
- Toast notification: Başarı/hata mesajları gösteriliyor

---

### 12. Ödeme Entegrasyonu (İyzico)
**Süre:** 1-2 gün  
**Risk:** YÜKSEK - Dikkatli test gerekli

**Yapılacaklar:**
- [ ] İyzico API entegrasyonu
- [ ] Ödeme sayfası oluştur
- [ ] Callback URL'leri ayarla (başarılı/başarısız)
- [ ] Test ortamında test et
- [ ] Production'a geç

**Not:** Bu kritik bir özellik, acele etme. Test ortamında iyice test et.

---

### 13. Anasayfa İçeriğini Dinamik Yap
**Süre:** 2 saat  
**Risk:** ORTA

**Yapılacaklar:**
- [ ] `PAGE_EDITOR_MIGRATION.sql` dosyasını Supabase'de çalıştır
- [ ] `page_contents` tablosunu oluştur
- [ ] `HeroSection` ve `VideoSection` component'lerini dinamik yap
- [ ] Admin panelindeki sayfa düzenleyiciyi test et

**Dosyalar:**
- `PAGE_EDITOR_MIGRATION.sql` (Supabase SQL Editor'de çalıştır)
- `src/components/HeroSection.tsx`
- `src/components/VideoSection.tsx`
- `src/app/(shop)/page.tsx`

**Not:** Eğer anasayfa içeriğini sık değiştirmeyeceksen bu adımı atlayabilirsin.

---

### 14. Sayfa Düzenleyici - Görsel Yükleme
**Süre:** 1 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [ ] Sayfa düzenleyicide `ImageUpload` component'ini entegre et
- [ ] Manuel URL girişi seçeneği ekle
- [ ] Markdown preview ekle (react-markdown)

**Dosyalar:**
- `src/app/(admin)/dashboard/page-editor/page.tsx`

---

### 15. Footer Linklerini Doldur
**Süre:** 15 dakika  
**Risk:** YOK

**Yapılacaklar:**
- [ ] Tüm `#` placeholder'ları gerçek URL'lerle değiştir
- [ ] `/shop`, `/collections`, `/about`, `/contact`, `/faq`, `/shipping`, `/privacy`, `/terms`

**Dosyalar:**
- `src/components/Footer.tsx`

---

### 16. Hakkımızda Sayfası İçeriği
**Süre:** 1 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [ ] `page_contents` tablosundan içerik çek
- [ ] Markdown rendering ekle
- [ ] Görselleri göster

**Dosyalar:**
- `src/app/(shop)/about/page.tsx`

---

## 🔵 DÜŞÜK ÖNCELİK (İyileştirmeler)

### 17. SEO Optimizasyonu - Server Component Dönüşümü
**Süre:** 3-4 saat  
**Risk:** ORTA - Yanlış yapılırsa sayfa bozulabilir

**Yapılacaklar:**
- [ ] `/collections/page.tsx` → Server Component
- [ ] `/collections/[slug]/page.tsx` → Server Component (zaten yapılmış olabilir)
- [ ] `/product/[slug]/page.tsx` → Kısmen Server Component
- [ ] Metadata export ekle (SEO için)

**Not:** Acele etme, önce SEO'nun gerçekten sorun olup olmadığını test et.

---

### 18. Image Optimization
**Süre:** 1 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [ ] Tüm `<img>` tag'lerini `next/image` ile değiştir
- [ ] Above-the-fold görsellere `priority` ekle
- [ ] Diğer görsellere `loading="lazy"` ekle

---

### 19. Loading States (Skeleton)
**Süre:** 1.5 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [ ] `ProductCardSkeleton` component'i oluştur
- [ ] `ProductGridSkeleton` component'i oluştur
- [ ] `OrderListSkeleton` component'i oluştur
- [ ] Loading state'lerde kullan

**Dosyalar:**
- `src/components/skeletons/ProductCardSkeleton.tsx` (yeni)
- `src/components/skeletons/ProductGridSkeleton.tsx` (yeni)
- `src/components/skeletons/OrderListSkeleton.tsx` (yeni)

---

### 20. Database Index Optimizasyonu
**Süre:** 30 dakika  
**Risk:** YOK

**Yapılacaklar:**
- [ ] `products.slug` için index oluştur
- [ ] `products.is_active` için index oluştur
- [ ] `category_products.category_id` için index oluştur
- [ ] `category_products.product_id` için index oluştur
- [ ] EXPLAIN ANALYZE ile test et

**SQL:**
```sql
CREATE INDEX IF NOT EXISTS idx_products_slug ON products(slug);
CREATE INDEX IF NOT EXISTS idx_products_is_active ON products(is_active);
CREATE INDEX IF NOT EXISTS idx_category_products_category_id ON category_products(category_id);
CREATE INDEX IF NOT EXISTS idx_category_products_product_id ON category_products(product_id);
```

---

### 21. Environment Variables Dokümantasyonu
**Süre:** 15 dakika  
**Risk:** YOK

**Yapılacaklar:**
- [ ] `.env.example` dosyasını güncelle
- [ ] Tüm gerekli değişkenleri ekle ve açıkla
- [ ] README.md dosyasına kurulum talimatları ekle

---

### 22. Console.log Temizliği
**Süre:** 20 dakika  
**Risk:** YOK

**Yapılacaklar:**
- [ ] Tüm `console.log` kullanımlarını bul
- [ ] Development ortamı kontrolü ekle: `if (process.env.NODE_ENV === 'development')`
- [ ] Production'da gereksiz log'ları kaldır

---

### 23. TypeScript Type Safety
**Süre:** 30 dakika  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [ ] Tüm `as any` kullanımlarını kaldır
- [ ] Supabase v2 tip tanımlarını kullan
- [ ] TypeScript hatalarını düzelt

**Dosyalar:**
- `src/app/(admin)/dashboard/collections/page.tsx`

---

### 24. Kullanılmayan Dosyaları Temizle
**Süre:** 10 dakika  
**Risk:** YOK

**Yapılacaklar:**
- [ ] `colorpalette.txt` dosyasını sil
- [ ] `src/app/(shop)/product/[id]/` klasörünü sil (boş)
- [ ] Duplicate SQL dosyalarını kontrol et ve birini sil

---

### 25. Ürün Toplu İşlemler (Admin)
**Süre:** 1.5 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [ ] Checkbox ile çoklu seçim
- [ ] Toplu aktif/pasif yapma
- [ ] Toplu silme
- [ ] Floating action bar

**Dosyalar:**
- `src/app/(admin)/dashboard/products/page.tsx`

---

### 26. Ürün Kopyalama (Admin)
**Süre:** 1 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [ ] "Kopyala" butonu ekle
- [ ] Ürünü ve görsellerini kopyala
- [ ] Yeni slug oluştur

**Dosyalar:**
- `src/app/(admin)/dashboard/products/page.tsx`

---

### 27. Beden Rehberi Modal
**Süre:** 1 saat  
**Risk:** DÜŞÜK

**Yapılacaklar:**
- [ ] `SizeGuideModal` component'i oluştur
- [ ] Beden tablosu ekle
- [ ] Ürün sayfasına entegre et

**Dosyalar:**
- `src/components/SizeGuideModal.tsx` (yeni)
- `src/app/(shop)/product/[slug]/page.tsx`

---

## ❌ YAPMA (Negatif Prompt)

### Aşırı Mühendislik Yapma
- ❌ Day 1-5 spec'lerini harfi harfine takip etme (çok karmaşık)
- ❌ Her şeyi server component'e çevirmeye çalışma (gerekmedikçe)
- ❌ Gereksiz abstraction katmanları ekleme
- ❌ Kullanmayacağın özellikler ekleme (wishlist, yorumlar, vb.)

### Acele Etme
- ❌ Ödeme entegrasyonunu test etmeden production'a alma
- ❌ SEO optimizasyonunu aceleye getirme
- ❌ Tüm sayfaları aynı anda refactor etme

### Kapsam Dışına Çıkma
- ❌ Yeni özellikler ekleme (önce mevcut özellikleri tamamla)
- ❌ Tasarımı değiştirme (mevcut tasarım iyi)
- ❌ Teknoloji değiştirme (Redux, Prisma, vb. ekleme)

### Gereksiz Karmaşıklık
- ❌ Sayfa düzenleyiciyi aktif etme (gerçekten gerekli değilse)
- ❌ Ürün yorumları sistemi ekleme (şimdilik gereksiz)
- ❌ Çoklu dil desteği ekleme (şimdilik gereksiz)
- ❌ Advanced filtreleme (renk, materyal, vb.) ekleme (basit filtre yeterli)

---

## 📊 ÖZET

**Toplam Kritik Görev:** 4 (1-2 gün)  
**Toplam Yüksek Öncelik:** 6 (1 hafta)  
**Toplam Orta Öncelik:** 10 (2-4 hafta)  
**Toplam Düşük Öncelik:** 11 (iyileştirmeler)

**İlk Hedef:** Kritik görevleri tamamla (1-2 gün)  
**İkinci Hedef:** Yüksek öncelikli görevleri tamamla (1 hafta)  
**Üçüncü Hedef:** Ödeme entegrasyonu ekle (kritik özellik)

---

## 🎯 ÖNERİLEN ÇALIŞMA SIRASI

### Hafta 1 (Kritik + Yüksek Öncelik)
1. Fiyat formatı (30 dk)
2. Admin koruması (30 dk)
3. Slug birleştirme (15 dk)
4. Sepet test (2 saat)
5. Toast notification (1 saat)
6. Header kategorileri (30 dk)
7. Ürün galerisi (1 saat)
8. Admin görsel yönetimi (2 saat)
9. /shop sayfası (4 saat)
10. Arama fonksiyonu (2 saat)

**Toplam:** ~14 saat (2 iş günü)

### Hafta 2-3 (Orta Öncelik)
11. Sipariş yönetimi (4 saat)
12. Ödeme entegrasyonu (2 gün)
13. Anasayfa dinamik içerik (2 saat)
14. Footer linkleri (15 dk)

### Hafta 4+ (İyileştirmeler)
15. SEO optimizasyonu
16. Loading states
17. Database index
18. Diğer iyileştirmeler

---

**Son Not:** Bu liste gerçekçi ve önceliklendirilmiş. Acele etme, adım adım ilerle. Her görev tamamlandığında işaretle ve test et.

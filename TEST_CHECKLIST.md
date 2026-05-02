# 🧪 Test Checklist — Refactoring 2.4 & 2.5

**Tarih:** 30 Nisan 2026  
**Test Edilecek:** Header ve Upload Component Refactoring

---

## ✅ Otomatik Testler (Tamamlandı)

- [x] TypeScript hataları yok (getDiagnostics ile kontrol edildi)
- [x] Tüm import'lar doğru
- [x] Tüm prop'lar doğru tip tanımlı
- [x] Hook doğru export ediliyor

---

## 📋 Manuel Test Checklist

### 1. Header — Ana Sayfa (Transparent Variant)

**URL:** `/`

- [ ] **Başlangıç Durumu**
  - [ ] Header şeffaf (arka plan yok)
  - [ ] Logo beyaz renkte
  - [ ] Menü linkleri beyaz renkte
  - [ ] İkonlar beyaz renkte

- [ ] **Hover Durumu (herhangi bir menü öğesine hover)**
  - [ ] Header arka planı beyaz oluyor (150ms animasyon)
  - [ ] Logo gri/siyah oluyor
  - [ ] Menü linkleri gri/siyah oluyor
  - [ ] İkonlar gri/siyah oluyor

- [ ] **Mega Menu (Mağaza hover)**
  - [ ] Mega menu açılıyor
  - [ ] Kategoriler görünüyor (Barbecue, Dipping, Gifts, Merch)
  - [ ] Sağda featured image kartları görünüyor
  - [ ] Hover çıkınca mega menu kapanıyor

- [ ] **Mobil Menu (< 768px)**
  - [ ] Hamburger ikonu görünüyor
  - [ ] Tıklayınca sağdan menu açılıyor
  - [ ] Menü linkleri çalışıyor
  - [ ] X butonu ile kapanıyor
  - [ ] Overlay tıklayınca kapanıyor

---

### 2. Header — Ürün Sayfası (Solid Variant)

**URL:** `/product/[herhangi-bir-slug]`

- [ ] **Başlangıç Durumu**
  - [ ] Header beyaz arka planlı
  - [ ] Logo gri/siyah renkte
  - [ ] Menü linkleri gri renkte
  - [ ] İkonlar gri renkte
  - [ ] Shadow var (shadow-sm)

- [ ] **Hover Durumu**
  - [ ] Hover edilen link siyah oluyor
  - [ ] Diğer linkler gri kalıyor

- [ ] **Mega Menu**
  - [ ] Mağaza hover'ında açılıyor
  - [ ] Kategoriler görünüyor
  - [ ] Featured image kartları görünüyor

- [ ] **Mobil Menu**
  - [ ] Hamburger ikonu çalışıyor
  - [ ] Menu açılıyor/kapanıyor

---

### 3. Header — Koleksiyon Sayfası (Solid Variant)

**URL:** `/collections` ve `/collections/[slug]`

- [ ] **collections/page.tsx**
  - [ ] Header beyaz arka planlı
  - [ ] Tüm elementler doğru renkte
  - [ ] Mega menu çalışıyor

- [ ] **collections/[slug]/page.tsx**
  - [ ] Header beyaz arka planlı
  - [ ] Tüm elementler doğru renkte
  - [ ] Mega menu çalışıyor

---

### 4. Upload — Ürün Görseli (ImageUpload)

**URL:** `/dashboard/products/new` veya `/dashboard/products/[id]`

- [ ] **Başlangıç Durumu**
  - [ ] Upload alanı görünüyor
  - [ ] "Tıklayın veya sürükleyin" metni var
  - [ ] SVG upload ikonu görünüyor

- [ ] **Dosya Seçme**
  - [ ] Dosya seçme dialogu açılıyor
  - [ ] Sadece image/* dosyaları seçilebiliyor

- [ ] **Validasyon — Dosya Tipi**
  - [ ] PDF seçince hata: "Lütfen bir görsel dosyası seçin"
  - [ ] JPG seçince çalışıyor
  - [ ] PNG seçince çalışıyor
  - [ ] JPEG seçince çalışıyor

- [ ] **Validasyon — Dosya Boyutu**
  - [ ] 6MB dosya seçince hata: "Dosya boyutu 5MB'dan küçük olmalıdır"
  - [ ] 3MB dosya seçince çalışıyor

- [ ] **Upload Süreci**
  - [ ] Loading spinner görünüyor
  - [ ] "Yükleniyor..." metni görünüyor
  - [ ] Upload tamamlanınca preview görünüyor
  - [ ] Public URL doğru dönüyor

- [ ] **Hata Durumu**
  - [ ] Network hatası olunca alert gösteriliyor
  - [ ] Hata mesajı anlamlı

---

### 5. Upload — Kategori Görseli (CategoryImageUpload)

**URL:** `/dashboard/collections` (kategori ekleme/düzenleme)

- [ ] **Başlangıç Durumu**
  - [ ] Upload alanı görünüyor
  - [ ] UI ImageUpload ile aynı

- [ ] **Dosya Seçme**
  - [ ] Dosya seçme çalışıyor

- [ ] **Validasyon**
  - [ ] Dosya tipi kontrolü çalışıyor
  - [ ] Dosya boyutu kontrolü çalışıyor

- [ ] **Upload Süreci**
  - [ ] Loading spinner görünüyor
  - [ ] Upload tamamlanınca preview görünüyor
  - [ ] Dosya `categories/` klasörüne yükleniyor (Supabase'de kontrol et)

---

### 6. Upload — Çoklu Görsel (MultiImageUpload)

**URL:** `/dashboard/products/new` veya `/dashboard/products/[id]`

- [ ] **Başlangıç Durumu**
  - [ ] Upload alanı görünüyor
  - [ ] "Birden fazla görsel seçebilirsiniz" metni var

- [ ] **Çoklu Dosya Seçme**
  - [ ] Multiple file selection çalışıyor
  - [ ] 3 dosya seçince 3'ü de yükleniyor

- [ ] **Validasyon**
  - [ ] 1 geçersiz + 2 geçerli dosya seçince:
    - [ ] Geçersiz için alert gösteriliyor
    - [ ] Geçerli olanlar yükleniyor

- [ ] **Upload Süreci**
  - [ ] Loading spinner görünüyor
  - [ ] Tüm dosyalar sırayla yükleniyor
  - [ ] Upload tamamlanınca grid'de görünüyor

- [ ] **Görsel Grid**
  - [ ] Görseller 2 sütun grid'de görünüyor
  - [ ] Her görselde order badge var (#1, #2, #3)
  - [ ] Hover'da kontrol butonları görünüyor

- [ ] **Sıralama**
  - [ ] ↑ butonu ile yukarı taşıma çalışıyor
  - [ ] ↓ butonu ile aşağı taşıma çalışıyor
  - [ ] İlk görselde ↑ butonu yok
  - [ ] Son görselde ↓ butonu yok
  - [ ] Order numaraları güncelleniyor

- [ ] **Silme**
  - [ ] ✕ butonu ile silme çalışıyor
  - [ ] Silince order numaraları yeniden düzenleniyor

---

## 🔍 Regresyon Testleri

### Diğer Sayfalar Etkilendi mi?

- [ ] **Ana sayfa (`/`)**
  - [ ] Hero section görünüyor
  - [ ] Product grid görünüyor
  - [ ] Video section görünüyor
  - [ ] Footer görünüyor

- [ ] **Admin Dashboard (`/dashboard`)**
  - [ ] Dashboard açılıyor
  - [ ] Logout butonu çalışıyor

- [ ] **Login (`/login`)**
  - [ ] Login formu görünüyor
  - [ ] Login çalışıyor

---

## 🌐 Tarayıcı Uyumluluğu

- [ ] **Chrome** (son versiyon)
  - [ ] Header çalışıyor
  - [ ] Upload çalışıyor

- [ ] **Firefox** (son versiyon)
  - [ ] Header çalışıyor
  - [ ] Upload çalışıyor

- [ ] **Safari** (son versiyon)
  - [ ] Header çalışıyor
  - [ ] Upload çalışıyor

- [ ] **Edge** (son versiyon)
  - [ ] Header çalışıyor
  - [ ] Upload çalışıyor

---

## 📱 Responsive Testleri

- [ ] **Mobile (< 640px)**
  - [ ] Header mobil menu çalışıyor
  - [ ] Upload UI responsive
  - [ ] Multi image grid 1 sütun

- [ ] **Tablet (640px - 1024px)**
  - [ ] Header desktop menu görünüyor
  - [ ] Upload UI düzgün
  - [ ] Multi image grid 2 sütun

- [ ] **Desktop (> 1024px)**
  - [ ] Header tam genişlik
  - [ ] Mega menu düzgün hizalı
  - [ ] Upload UI optimal

---

## ⚡ Performans Testleri

- [ ] **Header**
  - [ ] Transparent → white geçişi smooth (150ms)
  - [ ] Mega menu açılışı smooth
  - [ ] Hover efektleri gecikme yok

- [ ] **Upload**
  - [ ] 1MB dosya yükleme < 3 saniye
  - [ ] 5MB dosya yükleme < 10 saniye
  - [ ] Loading state anında görünüyor

---

## 🐛 Bilinen Sorunlar

### Refactoring Dışı Sorunlar (Önceden Var)

- [ ] `dashboard/collections/[id]/products/page.tsx` — TypeScript hatası (TD-001)
- [ ] Fiyatlar dolar ($) gösteriliyor, TL (₺) olmalı (TD-003)
- [ ] Header kategorileri hardcoded (TD-004)

**Not:** Bu sorunlar refactoring ile ilgili değil, önceden vardı.

---

## ✅ Test Sonuçları

### Başarılı Testler
- [ ] Tüm Header testleri geçti
- [ ] Tüm Upload testleri geçti
- [ ] Regresyon testleri geçti
- [ ] Tarayıcı uyumluluğu OK
- [ ] Responsive testler OK
- [ ] Performans testleri OK

### Bulunan Buglar
- [ ] Bug 1: [açıklama]
- [ ] Bug 2: [açıklama]

---

## 📝 Test Notları

**Test Eden:** [İsim]  
**Tarih:** [Tarih]  
**Tarayıcı:** [Chrome/Firefox/Safari/Edge]  
**Ekran Boyutu:** [Desktop/Tablet/Mobile]

**Genel Notlar:**
- 
- 
- 

**Öneriler:**
- 
- 
- 

---

## ✅ Onay

- [ ] Tüm testler tamamlandı
- [ ] Kritik bug yok
- [ ] UI/UX değişmedi
- [ ] Performans korundu
- [ ] Refactoring başarılı

**Onaylayan:** [İsim]  
**Tarih:** [Tarih]

---

**Hazırlayan:** Kiro AI  
**Versiyon:** 1.0  
**Son Güncelleme:** 30 Nisan 2026

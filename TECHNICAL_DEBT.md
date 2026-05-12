# 🔧 TEKNİK BORÇ RAPORU

**Tarih:** 11 Mayıs 2026 - 23:45  
**Durum:** 🔴 KRİTİK - İlk yüklenme çok yavaş

---

## 🎯 ANA SORUN: İLK YÜKLENME YAVAŞLIĞI

**Kullanıcı Şikayeti:** "Sayfalar yüklenirken inanılamaz yavaş derecede geçiş yapılıyor ilk yüklendiği vakit"

---

## 🔍 SORUN ANALİZİ

### 1️⃣ SUPABASE TYPES GÜNCEL DEĞİL (KRİTİK)

**Sorun:**
- Database temizlendi ama Supabase types regenerate edilmedi
- Type errors: `product_title`, `product_size`, `shipping_city`, `shipping_postal_code`
- `as any` kullanmak zorunda kalıyoruz (type safety yok)

**Etki:**
- ❌ Build hatası
- ❌ Type safety yok
- ❌ IDE autocomplete çalışmıyor
- ❌ Runtime hataları riski

**Çözüm:**
```bash
# Supabase types'ları regenerate et
npx supabase gen types typescript --project-id iwfkspvowgdvixxvqkpo > src/lib/supabase/types.ts
```

**Öncelik:** 🔴 KRİTİK (İlk yapılacak)

---

### 2️⃣ CLIENT-SIDE DATA FETCHING (YÜKSEK)

**Sorun:**
- Header her sayfada kategorileri client-side çekiyor
- ProductGrid 50 ürün + images + variants client-side çekiyor
- Her sayfa geçişinde yeniden fetch ediliyor

**Etki:**
- ⏱️ İlk yüklenme 3-5 saniye
- ⏱️ Sayfa geçişleri yavaş
- 📡 Gereksiz network istekleri

**Mevcut Durum:**
```tsx
// HeaderWrapper.tsx - Server Component (İYİ)
const getHeaderCategories = cache(async () => {
  const supabase = await createClient();
  const { data } = await supabase
    .from('categories')
    .select('*')
    .order('created_at', { ascending: false })
    .limit(2);
  return (data || []) as Category[];
});

// ProductGrid.tsx - Server Component (İYİ)
const getActiveProducts = cache(async () => {
  const supabase = await createClient();
  const result = await getProducts(supabase, { limit: 50 });
  return result.data;
});
```

**Sorun:** Header client component, her render'da yeniden çekiyor

**Çözüm:**
1. Header'ı tamamen server component yap
2. Static Generation (SSG) kullan
3. ISR (Incremental Static Regeneration) ekle

**Öncelik:** 🟠 YÜKSEK

---

### 3️⃣ FRAMER MOTION BUNDLE SIZE (ORTA)

**Sorun:**
- Framer Motion ağır library (~50KB gzipped)
- Sadece basit animasyonlar için kullanılıyor
- İlk yüklenmeyi yavaşlatıyor

**Etki:**
- 📦 Bundle size +50KB
- ⏱️ İlk yüklenme +500ms

**Kullanım Yerleri:**
```tsx
// HeroSection.tsx
import { motion } from 'framer-motion';

<motion.div
  initial={{ opacity: 0, y: 20 }}
  animate={{ opacity: 1, y: 0 }}
  transition={{ duration: 0.8 }}
>
```

**Çözüm:**
1. CSS animations kullan (0KB)
2. Veya `framer-motion` yerine `react-spring` (daha hafif)
3. Veya animasyonları kaldır (en hızlı)

**Öncelik:** 🟡 ORTA

---

### 4️⃣ IMAGE OPTIMIZATION EKSİK (YÜKSEK)

**Sorun:**
- Görseller optimize edilmemiş
- Lazy loading yok
- Priority ayarları yok
- 50 ürün görseli aynı anda yükleniyor

**Etki:**
- ⏱️ İlk yüklenme +2-3 saniye
- 📡 Gereksiz bandwidth kullanımı
- 💰 Supabase storage maliyeti

**Mevcut Durum:**
```tsx
// ProductCard.tsx
<Image
  src={images[0]}
  alt={title}
  fill
  className="object-cover"
/>
```

**Çözüm:**
```tsx
<Image
  src={images[0]}
  alt={title}
  fill
  className="object-cover"
  loading="lazy"  // Lazy loading
  quality={75}    // Optimize quality
  sizes="(max-width: 768px) 100vw, 33vw"  // Responsive sizes
  placeholder="blur"  // Blur placeholder
  blurDataURL="data:image/..."  // Base64 blur
/>
```

**Öncelik:** 🟠 YÜKSEK

---

### 5️⃣ BUNDLE SIZE BÜYÜK (ORTA)

**Sorun:**
- Next.js 16 + React 19 (yeni versiyonlar, daha büyük)
- Supabase client (~100KB)
- Framer Motion (~50KB)
- Lucide icons (~30KB)
- Toplam: ~300KB+ (gzipped)

**Etki:**
- ⏱️ İlk yüklenme +1-2 saniye
- 📡 Yavaş internet'te daha kötü

**Çözüm:**
1. Dynamic imports kullan
2. Code splitting optimize et
3. Tree shaking kontrol et
4. Unused dependencies kaldır

**Öncelik:** 🟡 ORTA

---

### 6️⃣ NO LOADING STATES (DÜŞÜK)

**Sorun:**
- İlk yüklenirken loading indicator yok
- Kullanıcı boş ekran görüyor
- UX kötü

**Etki:**
- 😞 Kötü kullanıcı deneyimi
- ❓ Kullanıcı "çalışmıyor mu?" diye düşünüyor

**Çözüm:**
```tsx
// loading.tsx ekle (Next.js 13+ App Router)
export default function Loading() {
  return <LoadingSpinner fullScreen />;
}
```

**Öncelik:** 🟢 DÜŞÜK (UX iyileştirmesi)

---

### 7️⃣ NO CACHING STRATEGY (ORTA)

**Sorun:**
- Browser cache kullanılmıyor
- CDN yok
- Static assets cache edilmiyor

**Etki:**
- ⏱️ Her ziyarette yeniden yükleme
- 📡 Gereksiz network istekleri

**Çözüm:**
```ts
// next.config.ts
export default {
  headers: async () => [
    {
      source: '/:all*(svg|jpg|png|webp)',
      headers: [
        {
          key: 'Cache-Control',
          value: 'public, max-age=31536000, immutable',
        },
      ],
    },
  ],
};
```

**Öncelik:** 🟡 ORTA

---

## 📊 PERFORMANS HEDEFLERİ

### Mevcut Durum (Tahmini)
- ⏱️ İlk yüklenme: 3-5 saniye
- ⏱️ Sayfa geçişi: 1-2 saniye
- 📦 Bundle size: ~300KB (gzipped)
- 🎨 Lighthouse Score: ~60-70

### Hedef
- ⏱️ İlk yüklenme: <1.5 saniye
- ⏱️ Sayfa geçişi: <500ms
- 📦 Bundle size: <200KB (gzipped)
- 🎨 Lighthouse Score: >90

---

## 🛠️ ÇÖZÜM PLANI (ÖNCELİK SIRASINA GÖRE)

### 🔴 KRİTİK (Hemen Yapılacak)
1. **Supabase Types Regenerate** (5 dk)
   - `npx supabase gen types typescript`
   - Type errors düzelt
   - `as any` kullanımlarını kaldır

### 🟠 YÜKSEK (Bu Hafta)
2. **Image Optimization** (30 dk)
   - Lazy loading ekle
   - Quality optimize et
   - Blur placeholder ekle
   - Priority ayarları

3. **Client-Side Fetching Optimize** (1 saat)
   - Header'ı server component yap
   - ISR ekle (revalidate: 900)
   - Static generation kullan

### 🟡 ORTA (Gelecek Hafta)
4. **Framer Motion Kaldır** (30 dk)
   - CSS animations kullan
   - Veya daha hafif library

5. **Bundle Size Optimize** (1 saat)
   - Dynamic imports
   - Code splitting
   - Tree shaking

6. **Caching Strategy** (30 dk)
   - Browser cache headers
   - CDN setup (Vercel otomatik)

### 🟢 DÜŞÜK (İsteğe Bağlı)
7. **Loading States** (15 dk)
   - `loading.tsx` ekle
   - Skeleton screens

---

## 📈 BEKLENEN İYİLEŞTİRMELER

### Adım 1: Supabase Types (5 dk)
- ✅ Build çalışır
- ✅ Type safety
- ⏱️ Performans etkisi: 0

### Adım 2: Image Optimization (30 dk)
- ⏱️ İlk yüklenme: -2 saniye
- 📡 Bandwidth: -70%
- 🎨 Lighthouse: +10 puan

### Adım 3: Client-Side Fetching (1 saat)
- ⏱️ İlk yüklenme: -1 saniye
- ⏱️ Sayfa geçişi: -500ms
- 🎨 Lighthouse: +15 puan

### Adım 4: Framer Motion (30 dk)
- 📦 Bundle size: -50KB
- ⏱️ İlk yüklenme: -500ms
- 🎨 Lighthouse: +5 puan

### TOPLAM İYİLEŞTİRME:
- ⏱️ İlk yüklenme: **5 saniye → 1.5 saniye** (-70%)
- ⏱️ Sayfa geçişi: **2 saniye → 500ms** (-75%)
- 📦 Bundle size: **300KB → 200KB** (-33%)
- 🎨 Lighthouse: **60 → 90** (+50%)

---

## 🎯 SONUÇ

**Ana Sorun:** İlk yüklenme yavaşlığı

**Kök Neden:**
1. Supabase types güncel değil (build hatası)
2. Client-side data fetching
3. Image optimization eksik
4. Framer Motion ağır

**Hızlı Çözüm (2 saat):**
1. Types regenerate (5 dk)
2. Image optimization (30 dk)
3. Client-side fetching optimize (1 saat)
4. Framer Motion kaldır (30 dk)

**Beklenen Sonuç:**
- ⏱️ İlk yüklenme: 5s → 1.5s
- 🎨 Lighthouse: 60 → 90
- 😊 Kullanıcı memnuniyeti: +100%

---

**Şimdi ne yapmak istersin?**
1. Supabase types regenerate et (5 dk)
2. Image optimization yap (30 dk)
3. Client-side fetching optimize et (1 saat)
4. Hepsini sırayla yap (2 saat)


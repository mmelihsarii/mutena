# updated_at Kolonu İmplementasyonu

**Tarih:** 30 Nisan 2026  
**Sorun:** Hiçbir tabloda `updated_at` kolonu yoktu. Admin ürün güncellediğinde ne zaman güncellendiği bilinmiyordu. Dashboard'daki "Son Aktiviteler" bölümü boş kalıyordu.  
**Çözüm:** Tüm tablolara `updated_at` kolonu eklendi, otomatik güncelleme trigger'ları oluşturuldu ve dashboard'a "Son Aktiviteler" bölümü entegre edildi.

---

## Yapılan Değişiklikler

### 1. Migration Dosyası
**Dosya:** `mutenaa/src/lib/supabase/migrations/003_add_updated_at_columns.sql`

#### Eklenen Özellikler:
- ✅ Tüm tablolara `updated_at TIMESTAMPTZ` kolonu eklendi
- ✅ Otomatik güncelleme için trigger fonksiyonu oluşturuldu
- ✅ Her tablo için BEFORE UPDATE trigger'ı tanımlandı
- ✅ Mevcut kayıtlar için `updated_at = created_at` olarak ayarlandı
- ✅ `recent_activities` view'ı oluşturuldu (son 20 aktivite)
- ✅ `get_recent_activities()` RPC fonksiyonu eklendi
- ✅ Performans için index'ler oluşturuldu

#### Etkilenen Tablolar:
1. `products` — ürün güncellemeleri
2. `categories` — koleksiyon güncellemeleri
3. `product_images` — görsel güncellemeleri
4. `product_variants` — beden/stok güncellemeleri
5. `orders` — sipariş durum güncellemeleri
6. `order_items` — sipariş kalemi güncellemeleri
7. `category_products` — ürün-koleksiyon ilişki güncellemeleri

---

### 2. TypeScript Tipleri
**Dosya:** `mutenaa/src/lib/supabase/types.ts`

#### Değişiklikler:
- ✅ Tüm tablo tiplerinde `updated_at: string` alanı eklendi
- ✅ `RecentActivity` interface'i oluşturuldu
- ✅ Insert ve Update tiplerinde `updated_at?: string` opsiyonel alan eklendi

```typescript
export interface RecentActivity {
  activity_type: 'product' | 'product_new' | 'category' | 'category_new' | 'order' | 'order_new';
  activity_label: string;
  entity_id: string;
  entity_name: string;
  activity_time: string;
  link_url: string;
}
```

---

### 3. Dashboard Güncellemesi
**Dosya:** `mutenaa/src/app/(admin)/dashboard/page.tsx`

#### Yeni Özellikler:
- ✅ "Son Aktiviteler" bölümü artık gerçek veri gösteriyor
- ✅ `get_recent_activities()` RPC fonksiyonu çağrılıyor
- ✅ Aktivite tipleri için emoji ikonları eklendi
- ✅ Zaman formatı Türkçe ("2 saat önce", "3 gün önce")
- ✅ Her aktivite tıklanabilir, ilgili sayfaya yönlendiriyor
- ✅ Loading state ve boş durum yönetimi
- ✅ Fiyat formatı Türk Lirası (₺) olarak düzeltildi

#### Aktivite Tipleri:
| Tip | İkon | Açıklama |
|-----|------|----------|
| `product_new` | 📦 | Yeni ürün eklendi |
| `product` | ✏️ | Ürün güncellendi |
| `category_new` | 🏷️ | Yeni koleksiyon eklendi |
| `category` | 📝 | Koleksiyon güncellendi |
| `order_new` | 🛒 | Yeni sipariş alındı |
| `order` | 📋 | Sipariş durumu güncellendi |

---

## Trigger Mekanizması

### Trigger Fonksiyonu
```sql
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
```

### Trigger Tanımı (Örnek)
```sql
CREATE TRIGGER update_products_updated_at
  BEFORE UPDATE ON products
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();
```

**Nasıl Çalışır:**
1. Admin bir ürünü güncellediğinde (UPDATE)
2. Trigger otomatik olarak tetiklenir
3. `updated_at` kolonu `NOW()` ile güncellenir
4. Değişiklik veritabanına kaydedilir

---

## Recent Activities View

### View Yapısı
`recent_activities` view'ı şu verileri birleştirir:
- Yeni eklenen ürünler (son 30 gün)
- Güncellenen ürünler (`updated_at > created_at`)
- Yeni eklenen koleksiyonlar (son 30 gün)
- Güncellenen koleksiyonlar
- Yeni siparişler (son 30 gün)
- Durum değişen siparişler

### RPC Fonksiyonu
```sql
SELECT * FROM get_recent_activities(10);
```

**Parametreler:**
- `limit_count` — kaç aktivite döndürülecek (varsayılan: 10)

**Dönen Veri:**
```typescript
{
  activity_type: 'product_new',
  activity_label: 'Yeni ürün eklendi',
  entity_id: 'uuid',
  entity_name: 'Saten Elbise',
  activity_time: '2026-04-30T14:30:00Z',
  link_url: '/dashboard/products/uuid'
}
```

---

## Performans Optimizasyonları

### Index'ler
```sql
-- updated_at sütunları için (DESC sıralama)
CREATE INDEX idx_products_updated_at ON products(updated_at DESC);
CREATE INDEX idx_categories_updated_at ON categories(updated_at DESC);
CREATE INDEX idx_orders_updated_at ON orders(updated_at DESC);

-- created_at sütunları için (yeni kayıtlar)
CREATE INDEX idx_products_created_at ON products(created_at DESC);
CREATE INDEX idx_categories_created_at ON categories(created_at DESC);
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);
```

**Neden Gerekli:**
- Dashboard her yüklendiğinde son aktiviteler sorgulanır
- Index'ler olmadan büyük tablolarda yavaşlama olur
- DESC sıralama index'i en son kayıtları hızlı bulur

---

## Kullanım Örnekleri

### 1. Ürün Güncelleme
```typescript
// Admin ürün başlığını değiştirdiğinde
const { error } = await supabase
  .from('products')
  .update({ title: 'Yeni Başlık' })
  .eq('id', productId);

// updated_at otomatik olarak güncellenir (trigger sayesinde)
```

### 2. Sipariş Durum Değişikliği
```typescript
// Admin sipariş durumunu değiştirdiğinde
const { error } = await supabase
  .from('orders')
  .update({ status: 'shipped' })
  .eq('id', orderId);

// updated_at otomatik olarak güncellenir
// Dashboard'da "Sipariş durumu güncellendi" aktivitesi görünür
```

### 3. Dashboard'da Aktiviteleri Gösterme
```typescript
// Dashboard component'inde
const { data } = await supabase.rpc('get_recent_activities', { 
  limit_count: 10 
});

// data: RecentActivity[] tipinde
```

---

## Migration Uygulama

### Supabase Dashboard'dan:
1. Supabase Dashboard → SQL Editor
2. `003_add_updated_at_columns.sql` dosyasının içeriğini yapıştır
3. "Run" butonuna tıkla
4. Hataları kontrol et

### Supabase CLI ile:
```bash
# Migration dosyasını uygula
supabase db push

# Veya manuel olarak
psql $DATABASE_URL < mutenaa/src/lib/supabase/migrations/003_add_updated_at_columns.sql
```

---

## Test Senaryoları

### 1. Trigger Testi
```sql
-- Bir ürünü güncelle
UPDATE products 
SET title = 'Test Ürün' 
WHERE id = (SELECT id FROM products LIMIT 1);

-- updated_at'in güncellendiğini kontrol et
SELECT title, created_at, updated_at 
FROM products 
ORDER BY updated_at DESC 
LIMIT 1;

-- Beklenen: updated_at > created_at
```

### 2. Recent Activities Testi
```sql
-- Son aktiviteleri kontrol et
SELECT * FROM recent_activities LIMIT 10;

-- RPC fonksiyonunu test et
SELECT * FROM get_recent_activities(5);
```

### 3. Dashboard Testi
1. `/dashboard` sayfasına git
2. "Son Aktiviteler" bölümünü kontrol et
3. Bir ürünü güncelle
4. Dashboard'ı yenile
5. Güncelleme aktivitesinin göründüğünü doğrula

---

## Güvenlik (RLS)

### View Güvenliği
- `recent_activities` view'ı alttaki tabloların RLS politikalarını kullanır
- Sadece authenticated (admin) kullanıcılar görebilir
- Public kullanıcılar erişemez

### RPC Fonksiyonu
```sql
CREATE FUNCTION get_recent_activities(...)
... SECURITY DEFINER;
```

**SECURITY DEFINER:** Fonksiyon, onu oluşturan kullanıcının (admin) yetkileriyle çalışır. Bu sayede view'a erişim sağlanır.

---

## Sorun Giderme

### Aktiviteler Görünmüyor
**Olası Nedenler:**
1. Migration uygulanmadı → SQL dosyasını çalıştır
2. RPC fonksiyonu yok → Migration'ı kontrol et
3. Henüz güncelleme yapılmadı → Bir ürünü düzenle ve kaydet

### Trigger Çalışmıyor
```sql
-- Trigger'ları kontrol et
SELECT * FROM pg_trigger WHERE tgname LIKE '%updated_at%';

-- Trigger fonksiyonunu kontrol et
SELECT proname FROM pg_proc WHERE proname = 'update_updated_at_column';
```

### Index'ler Eksik
```sql
-- Index'leri kontrol et
SELECT indexname FROM pg_indexes 
WHERE tablename IN ('products', 'categories', 'orders')
AND indexname LIKE '%updated_at%';
```

---

## Gelecek İyileştirmeler

### 1. Aktivite Filtreleme
Dashboard'da aktivite tipine göre filtreleme:
```typescript
// Sadece ürün aktivitelerini göster
const { data } = await supabase
  .from('recent_activities')
  .select('*')
  .like('activity_type', 'product%')
  .limit(10);
```

### 2. Gerçek Zamanlı Güncellemeler
Supabase Realtime ile yeni aktiviteler otomatik görünsün:
```typescript
supabase
  .channel('activities')
  .on('postgres_changes', { 
    event: 'UPDATE', 
    schema: 'public', 
    table: 'products' 
  }, (payload) => {
    // Yeni aktivite geldi, state'i güncelle
  })
  .subscribe();
```

### 3. Aktivite Detayları
Her aktivite için "ne değişti" bilgisi:
```sql
-- Audit log tablosu
CREATE TABLE activity_log (
  id UUID PRIMARY KEY,
  table_name TEXT,
  record_id UUID,
  action TEXT, -- 'INSERT', 'UPDATE', 'DELETE'
  old_values JSONB,
  new_values JSONB,
  changed_by UUID REFERENCES auth.users(id),
  changed_at TIMESTAMPTZ DEFAULT NOW()
);
```

---

## Kapatılan Tech Debt

Bu implementasyon şu teknik borçları kapattı:

- ✅ **TD-021** — `updated_at` kolonu eksikliği
- ✅ **TD-003** (kısmi) — Dashboard'da Türk Lirası formatı kullanıldı
- ✅ Dashboard "Son Aktiviteler" bölümü artık çalışıyor

---

## İlgili Dosyalar

```
mutenaa/
├── src/
│   ├── lib/
│   │   └── supabase/
│   │       ├── migrations/
│   │       │   └── 003_add_updated_at_columns.sql  ← YENİ
│   │       └── types.ts                             ← GÜNCELLENDİ
│   └── app/
│       └── (admin)/
│           └── dashboard/
│               └── page.tsx                         ← GÜNCELLENDİ
└── docs/
    └── UPDATED_AT_IMPLEMENTATION.md                 ← YENİ
```

---

## Özet

✅ **Sorun çözüldü:** Tüm tablolarda `updated_at` kolonu var  
✅ **Otomatik güncelleme:** Trigger'lar her UPDATE'te çalışıyor  
✅ **Dashboard entegrasyonu:** "Son Aktiviteler" gerçek veri gösteriyor  
✅ **Performans:** Index'ler eklendi  
✅ **Tip güvenliği:** TypeScript tipleri güncellendi  
✅ **Estetik:** Emoji ikonları, Türkçe zaman formatı, hover efektleri  

**Sonuç:** Admin artık hangi ürünün/koleksiyonun ne zaman güncellendiğini görebiliyor. Dashboard'daki "Son Aktiviteler" bölümü projenin nabzını tutuyor.

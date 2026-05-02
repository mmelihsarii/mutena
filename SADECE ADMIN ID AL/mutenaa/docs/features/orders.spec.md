# Sipariş Yönetimi — Spec

**Faza:** 3
**Öncelik:** YÜKSEK
**Bağımlılık:** Checkout sistemi (Faza 2.2 — `checkout.spec.md`)
**İlgili tablo:** `orders`, `order_items`

---

## Genel Bakış

İki taraflı sipariş yönetimi:

1. **Müşteri tarafı** — Sipariş oluşturma (checkout'ta yapılır), başarı sayfası
2. **Admin tarafı** — Siparişleri listeleme, detay görme, durum güncelleme

---

## Sipariş Durum Makinesi

```
pending → paid → shipped → delivered
    ↓
cancelled
```

| Durum | Türkçe | Açıklama |
|---|---|---|
| `pending` | Beklemede | Sipariş alındı, ödeme bekleniyor |
| `paid` | Ödendi | Ödeme onaylandı, hazırlanıyor |
| `shipped` | Kargoya Verildi | Kargo firmasına teslim edildi |
| `delivered` | Teslim Edildi | Müşteriye ulaştı |
| `cancelled` | İptal Edildi | Sipariş iptal edildi |

### Geçerli Durum Geçişleri

```typescript
const VALID_TRANSITIONS: Record<string, string[]> = {
  pending:   ['paid', 'cancelled'],
  paid:      ['shipped', 'cancelled'],
  shipped:   ['delivered'],
  delivered: [],           // terminal state
  cancelled: [],           // terminal state
};
```

---

## Admin Sipariş Listesi (`/dashboard/orders`)

### Sayfa Yapısı

```
┌─────────────────────────────────────────────────────────────┐
│ Siparişler                              [Filtre ▼]          │
├─────────────────────────────────────────────────────────────┤
│ Sipariş No  │ Müşteri      │ Tarih    │ Tutar  │ Durum      │
├─────────────────────────────────────────────────────────────┤
│ MTN-001     │ Ayşe Kaya    │ 30 Nis   │ ₺730   │ [Beklemede]│
│ MTN-002     │ Fatma Demir  │ 29 Nis   │ ₺1.250 │ [Ödendi]   │
│ MTN-003     │ Zeynep Çelik │ 28 Nis   │ ₺450   │ [Kargoda]  │
└─────────────────────────────────────────────────────────────┘
```

### Tablo Sütunları

| Sütun | Kaynak | Açıklama |
|---|---|---|
| Sipariş No | `orders.order_number` | Tıklanabilir, detaya gider |
| Müşteri | `orders.customer_name` | Ad soyad |
| Email | `orders.customer_email` | |
| Tarih | `orders.created_at` | `dd MMM yyyy` formatı |
| Tutar | `orders.total_amount` | ₺ formatında |
| Durum | `orders.status` | Renkli badge |
| İşlemler | — | Detay butonu |

### Filtreleme

```
Tüm Siparişler | Beklemede | Ödendi | Kargoda | Teslim Edildi | İptal
```

URL query param ile: `/dashboard/orders?status=pending`

### Sıralama

Varsayılan: `created_at DESC` (en yeni önce)

---

## Admin Sipariş Detayı

Tıklanınca modal veya ayrı sayfa açılır.

**Seçenek A — Modal (Önerilen)**
Listeden çıkmadan detay görülür.

**Seçenek B — Ayrı Sayfa**
`/dashboard/orders/[id]`

### Detay İçeriği

```
┌─────────────────────────────────────────────────────┐
│ Sipariş #MTN-001                    30 Nisan 2026   │
├─────────────────────────────────────────────────────┤
│ MÜŞTERİ BİLGİLERİ                                   │
│ Ad: Ayşe Kaya                                       │
│ Email: ayse@example.com                             │
│ Telefon: 0532 123 45 67                             │
│ Adres: Bağcılar Mah. No:5, Kadıköy, İstanbul 34710 │
├─────────────────────────────────────────────────────┤
│ SİPARİŞ KALEMLERİ                                   │
│ [Görsel] Saten Elbise — Beden M — 1 adet — ₺450    │
│ [Görsel] Krep Bluz — Beden S — 1 adet — ₺280       │
│                                          ─────────  │
│                                  Toplam: ₺730       │
├─────────────────────────────────────────────────────┤
│ DURUM GÜNCELLEMESİ                                  │
│ Mevcut: [Beklemede]                                 │
│ Değiştir: [Ödendi ▼]  [Güncelle]                   │
└─────────────────────────────────────────────────────┘
```

---

## Durum Badge Stilleri

```typescript
const statusStyles: Record<string, string> = {
  pending:   'bg-yellow-100 text-yellow-800',
  paid:      'bg-blue-100 text-blue-800',
  shipped:   'bg-purple-100 text-purple-800',
  delivered: 'bg-green-100 text-green-800',
  cancelled: 'bg-red-100 text-red-800',
};

const statusLabels: Record<string, string> = {
  pending:   'Beklemede',
  paid:      'Ödendi',
  shipped:   'Kargoya Verildi',
  delivered: 'Teslim Edildi',
  cancelled: 'İptal Edildi',
};
```

---

## Veri Çekme

### Sipariş Listesi
```typescript
const { data: orders } = await supabase
  .from('orders')
  .select('*')
  .order('created_at', { ascending: false });

// Filtreyle
const { data: orders } = await supabase
  .from('orders')
  .select('*')
  .eq('status', selectedStatus)
  .order('created_at', { ascending: false });
```

### Sipariş Detayı (Kalemlerle)
```typescript
const { data: order } = await supabase
  .from('orders')
  .select(`
    *,
    order_items (
      *,
      products (
        title,
        image_url,
        slug
      )
    )
  `)
  .eq('id', orderId)
  .single();
```

### Durum Güncelleme
```typescript
const { error } = await supabase
  .from('orders')
  .update({ status: newStatus })
  .eq('id', orderId);
```

---

## Dashboard İstatistikleri Güncellemesi

`/dashboard/page.tsx` şu an gerçek sipariş verisi gösteriyor ama orders tablosu boş.
Checkout tamamlandıktan sonra bu istatistikler gerçek veri gösterecek.

```typescript
// Mevcut kod zaten doğru, sadece veri gelince çalışacak:
const { data: orders } = await supabase
  .from('orders')
  .select('total_amount, status');

const totalRevenue = orders?.reduce((sum, o) => sum + o.total_amount, 0) ?? 0;
const totalOrders = orders?.length ?? 0;
```

---

## RLS Politikaları

Mevcut politikalar:
```sql
-- Herkes sipariş ekleyebilir (checkout için)
CREATE POLICY "Ziyaretçiler sipariş oluşturabilir" ON orders FOR INSERT WITH CHECK (true);
```

Eksik politikalar (eklenecek):
```sql
-- Sadece authenticated (admin) siparişleri okuyabilir
CREATE POLICY "Admin siparişleri görebilir" ON orders
  FOR SELECT TO authenticated USING (true);

-- Sadece authenticated (admin) durum güncelleyebilir
CREATE POLICY "Admin sipariş durumu güncelleyebilir" ON orders
  FOR UPDATE TO authenticated USING (true);

-- order_items için de aynı
CREATE POLICY "Admin sipariş kalemlerini görebilir" ON order_items
  FOR SELECT TO authenticated USING (true);
```

---

## Dosya Listesi (Oluşturulacak/Değiştirilecek)

```
YENİ:
src/app/(admin)/dashboard/orders/page.tsx          — Sipariş listesi
src/app/(admin)/dashboard/orders/[id]/page.tsx     — Sipariş detayı (opsiyonel)
src/components/OrderStatusBadge.tsx                — Durum badge bileşeni

DEĞİŞECEK:
src/app/(admin)/dashboard/page.tsx                 — İstatistikler gerçek veri
mutenaa/supabase-rls-policies.sql                  — Yeni RLS politikaları ekle
```

---

## Test Senaryoları

### Admin Tarafı
1. `/dashboard/orders` sayfasına git → sipariş listesini gör
2. "Beklemede" filtresine tıkla → sadece pending siparişler görünsün
3. Bir siparişe tıkla → detay modal/sayfası açılsın
4. Müşteri bilgilerini ve sipariş kalemlerini gör
5. Durumu "Ödendi" olarak güncelle → badge değişsin
6. "Kargoya Verildi" → "Beklemede"ye geri döndürmeye çalış → engellenmeli (geçersiz geçiş)
7. Siparişi iptal et → "İptal Edildi" durumuna geç

### Müşteri Tarafı (Checkout'tan)
1. Checkout'u tamamla → `orders` tablosunda kayıt oluştu mu?
2. `order_items` tablosunda kalemler var mı?
3. `stock_quantity` düştü mü?
4. Başarı sayfasında sipariş numarası görünüyor mu?

### Dashboard İstatistikleri
1. Sipariş oluştuktan sonra dashboard'daki "Toplam Sipariş" sayısı arttı mı?
2. "Toplam Gelir" doğru hesaplanıyor mu?

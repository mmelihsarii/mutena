# Özellik Yol Haritası

> Hangi özelliğin hangi sırayla geliştirileceğini gösterir.
> AI asistanlar: Öncelik sırasına uymadan ileri atlama.

---

## Mevcut Durum Özeti (30 Nisan 2026)

```
✅ Tamamlandı    ⚠️ Kısmen tamamlandı    ❌ Yapılmadı    🔄 Devam ediyor
```

---

## FAZA 1 — Temel Altyapı ✅ TAMAMLANDI

| # | Özellik | Durum | Notlar |
|---|---|---|---|
| 1.1 | Supabase veritabanı şeması | ✅ | 6 tablo, RLS aktif |
| 1.2 | Next.js App Router kurulumu | ✅ | (shop) + (admin) route groups |
| 1.3 | Supabase Auth (admin login) | ✅ | Email/şifre, /login sayfası |
| 1.4 | Admin — Ürün CRUD | ✅ | Ekle, düzenle, sil, aktif/pasif |
| 1.5 | Admin — Koleksiyon CRUD | ✅ | Görsel yükleme dahil |
| 1.6 | Admin — Koleksiyon-Ürün ilişkisi | ✅ | Many-to-many yönetimi |
| 1.7 | Çoklu görsel yükleme | ✅ | Sıralı, Supabase Storage |
| 1.8 | Ana sayfa (Hero + Grid + Video) | ✅ | Supabase'den dinamik |
| 1.9 | Koleksiyonlar sayfası | ✅ | Blog-post layout |
| 1.10 | Koleksiyon detay sayfası | ✅ | Ürün grid'i |
| 1.11 | Ürün detay sayfası | ✅ | Beden seçimi, adet, butonlar |

---

## FAZA 2 — Sepet ve Checkout ❌ YAPILMADI (Öncelik: KRİTİK)

Bu faz olmadan satış yapılamaz. En yüksek öncelik.

### 2.0 Ürün Varyantları (Beden Sistemi) ✅ TAMAMLANDI
**Dosya:** `docs/features/product-variants.spec.md`

| Görev | Durum | Açıklama |
|---|---|---|
| product_variants tablosu | ✅ | Beden bazlı stok takibi |
| TypeScript tip tanımları | ✅ | ProductVariant, ProductSize |
| ProductInteractive güncelleme | ✅ | Beden seçimi varyant bazlı |
| VariantManager component | ✅ | Admin beden/stok yönetimi |
| Migration SQL | ✅ | 002_add_product_variants.sql |

### 2.1 Sepet Sistemi
**Dosya:** `docs/features/cart.spec.md`

| Görev | Açıklama |
|---|---|
| Cart Context | React Context ile global sepet state |
| localStorage | Sayfa yenilemede sepet korunur |
| Sepete ekle | Ürün detay sayfasından — beden + adet ile |
| Sepet ikonu | Header'da ürün sayısı badge'i |
| Sepet drawer/sayfası | Ürün listesi, adet değiştirme, çıkarma |
| Stok kontrolü | Stokta yoksa buton disabled |
| Fiyat hesaplama | Ara toplam, KDV (opsiyonel), toplam |

### 2.2 Checkout Sayfası
**Dosya:** `docs/features/checkout.spec.md`

| Görev | Açıklama |
|---|---|
| `/checkout` sayfası | Yeni sayfa oluştur |
| Müşteri bilgi formu | Ad, email, telefon, adres |
| Form validasyonu | Zorunlu alanlar, email format |
| Sipariş özeti | Sepetteki ürünler + toplam |
| Sipariş oluşturma | Supabase `orders` + `order_items` tablosuna kayıt |
| Stok düşürme | Sipariş sonrası `stock_quantity` güncelle |
| Başarı sayfası | Sipariş numarası göster |

### 2.3 Ödeme Entegrasyonu (Opsiyonel — Faza 3'e ertelenebilir)
- İyzico veya Stripe entegrasyonu
- Şimdilik "kapıda ödeme" veya "havale" seçeneği yeterli olabilir

---

## FAZA 3 — Admin Sipariş Yönetimi ❌ YAPILMADI (Öncelik: YÜKSEK)

**Dosya:** `docs/features/orders.spec.md`

| Görev | Açıklama |
|---|---|
| `/dashboard/orders` sayfası | Sipariş listesi tablosu |
| Sipariş detay görünümü | Müşteri bilgisi + sipariş kalemleri |
| Durum güncelleme | pending → paid → shipped → cancelled |
| Sipariş filtreleme | Duruma göre filtre |
| Dashboard istatistikleri | Gerçek sipariş verisi (şu an 0 gösteriyor) |

---

## FAZA 4 — Eksik Sayfalar ❌ YAPILMADI (Öncelik: ORTA)

| # | Sayfa | URL | Açıklama |
|---|---|---|---|
| 4.1 | Mağaza sayfası | `/shop` | Tüm ürünler, filtreleme |
| 4.2 | Hakkımızda | `/about` | Marka hikayesi, değerler |
| 4.3 | İletişim | `/contact` | Form veya bilgi |
| 4.4 | SSS | `/faq` | Kargo, iade, beden rehberi |
| 4.5 | Kargo & İade | `/shipping` | Politika sayfası |

---

## FAZA 5 — Arama ve Filtreleme ❌ YAPILMADI (Öncelik: ORTA)

| Görev | Açıklama |
|---|---|
| Arama fonksiyonu | Header'daki arama ikonu çalışır hale getirilmeli |
| Supabase full-text search | `products.title` ve `description` üzerinde |
| Arama sonuçları sayfası | `/search?q=...` |
| Koleksiyon filtreleme | Fiyat aralığı, beden, sıralama |

---

## FAZA 6 — İyileştirmeler ❌ YAPILMADI (Öncelik: DÜŞÜK)

| Görev | Açıklama |
|---|---|
| Header mega menu dinamik | Veritabanından kategorileri çek |
| SEO meta tags | Her sayfa için title, description, og:image |
| Sitemap | `sitemap.xml` otomatik üretimi |
| Favori/Wishlist | Ürün favorileme (localStorage) |
| Ürün yorumları | Rating + yorum sistemi |
| Email bildirimleri | Sipariş onayı emaili |
| Newsletter | Footer email formu backend'i |
| Beden rehberi | Modal veya sayfa |
| Sosyal medya linkleri | Footer'daki # placeholder'ları doldur |

---

## FAZA 7 — Performans ve Deploy ❌ YAPILMADI (Öncelik: DÜŞÜK)

| Görev | Açıklama |
|---|---|
| Server Components | Müşteri sayfalarını SSR'a çevir |
| Image optimization | Tüm görseller next/image ile |
| Loading skeletons | Spinner yerine skeleton UI |
| Error boundaries | Sayfa çökmelerini yakala |
| Vercel deploy | Production ortamı |
| Environment variables | Vercel'de tanımla |
| Custom domain | DNS ayarları |

---

## Öncelik Sırası (Özet)

```
1. 🔴 KRİTİK  — Faza 2: Sepet + Checkout (satış yapılamıyor)
2. 🟠 YÜKSEK  — Faza 3: Sipariş yönetimi (admin göremez)
3. 🟡 ORTA    — Faza 4: Eksik sayfalar (header linkleri kırık)
4. 🟡 ORTA    — Faza 5: Arama/filtreleme (UX iyileştirme)
5. 🟢 DÜŞÜK   — Faza 6: İyileştirmeler
6. 🟢 DÜŞÜK   — Faza 7: Deploy hazırlığı
```

---

## Aktif Görev

Şu an üzerinde çalışılan görev için → `docs/current-task.md`

# Aktif Görev

> Bu dosya her oturumda sadece TEK bir görevi tanımlar.
> AI asistanlar: Sadece bu dosyadaki görevi yap. Kapsam dışına çıkma.
> Görev tamamlandığında bu dosyayı güncelle.

---

## Şu Anki Görev

**Görev:** Sepet Sistemi — Temel Altyapı
**Faza:** 2.1
**Öncelik:** KRİTİK
**Spec:** `docs/features/cart.spec.md`

---

## Görev Tanımı

Müşterinin ürün detay sayfasından sepete ürün ekleyebilmesi için temel sepet altyapısını kur.

### Yapılacaklar (Bu Oturumda)

- [ ] `src/lib/cart.ts` — Sepet tip tanımları ve localStorage yardımcı fonksiyonları
- [ ] `src/context/CartContext.tsx` — Global sepet state (React Context)
- [ ] `src/app/layout.tsx` — CartProvider'ı root layout'a ekle
- [ ] `src/components/Header.tsx` — Sepet ikonuna ürün sayısı badge'i ekle
- [ ] `src/app/(shop)/product/[slug]/page.tsx` — "Sepete Ekle" butonunu çalışır hale getir

### Kapsam Dışı (Bu Oturumda Yapma)

- Checkout sayfası (Faza 2.2)
- Ödeme entegrasyonu (Faza 2.3)
- Sipariş oluşturma

---

## Bağlam

- Sepet detay spec'i için: `docs/features/cart.spec.md`
- Mimari kurallar için: `docs/architecture.md`
- Kodlama kuralları için: `docs/coding-rules.md`
- UI kuralları için: `docs/ui-guidelines.md`

---

## Tamamlandığında

Bu dosyayı şu şekilde güncelle:

```markdown
## Tamamlanan Görev
**Görev:** Sepet Sistemi — Temel Altyapı
**Tamamlanma:** [tarih]
**Notlar:** [varsa önemli kararlar]

## Sonraki Görev
**Görev:** Checkout Sayfası
**Faza:** 2.2
**Spec:** docs/features/checkout.spec.md
```

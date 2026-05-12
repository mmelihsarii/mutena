# 📝 SAYFA DÜZENLEYİCİ KURULUM

## 🎯 ÖZELLİKLER

Tüm sayfalar için düzenlenebilir içerik sistemi:
- 🏠 **Anasayfa** - Hero, kategoriler, yeni ürünler, kalite vaadi, newsletter
- 👥 **Hakkımızda** - Hero, hikaye, değerler, ekip
- 📧 **İletişim** - Hero, iletişim bilgileri, SSS, form
- 📦 **Kargo & İade** - Hero, kargo bilgileri, iade koşulları, değişim, iletişim

## 📋 KURULUM ADIMLARI

### 1️⃣ Migration Çalıştır

Supabase Dashboard'a git:
https://supabase.com/dashboard/project/iwfkspvowgdvixxvqkpo/sql/new

`PAGE_EDITOR_MIGRATION.sql` dosyasını aç, tüm içeriği kopyala ve Supabase SQL Editor'de çalıştır.

**Beklenen Sonuç:**
```
✅ Page Editor System kuruldu!
📄 4 sayfa: home, about, contact, shipping
📝 Toplam 19 satır eklendi
🎨 Admin panelden düzenlenebilir
```

### 2️⃣ Admin Panele Git

http://localhost:3000/dashboard/page-editor

### 3️⃣ Kullanım

1. **Sayfa Seç** (Sol panel)
   - 🏠 Anasayfa
   - 👥 Hakkımızda
   - 📧 İletişim
   - 📦 Kargo & İade

2. **Bölüm Seç** (Orta panel)
   - Her sayfanın kendi bölümleri var
   - Örnek: Anasayfa → Hero, Featured Categories, New Arrivals, vb.

3. **Düzenle** (Sağ panel)
   - ✏️ Başlık, alt başlık, açıklama
   - 📝 Uzun içerik (Markdown destekler)
   - 🖼️ Görsel URL
   - 🔘 Buton metni ve linki
   - 🎨 Arka plan ve metin rengi
   - ✅ Aktif/Pasif durumu

4. **Kaydet**
   - 💾 Değişiklikleri Kaydet butonu
   - 👁️ Önizle butonu (yeni sekmede açar)

## 📊 DATABASE YAPISI

### Tablo: `page_contents`

| Alan | Tip | Açıklama |
|------|-----|----------|
| `id` | UUID | Primary key |
| `page_key` | TEXT | Sayfa: home, about, contact, shipping |
| `section_key` | TEXT | Bölüm: hero, features, cta, vb. |
| `title` | TEXT | Başlık |
| `subtitle` | TEXT | Alt başlık |
| `description` | TEXT | Kısa açıklama |
| `content` | TEXT | Uzun içerik (Markdown) |
| `image_url` | TEXT | Görsel URL |
| `video_url` | TEXT | Video URL |
| `button_text` | TEXT | Buton metni |
| `button_link` | TEXT | Buton linki |
| `link_text` | TEXT | Link metni |
| `link_url` | TEXT | Link URL |
| `background_color` | TEXT | Arka plan rengi (hex) |
| `text_color` | TEXT | Metin rengi (hex) |
| `display_order` | INTEGER | Sıralama |
| `is_active` | BOOLEAN | Aktif/Pasif |
| `created_at` | TIMESTAMPTZ | Oluşturma tarihi |
| `updated_at` | TIMESTAMPTZ | Güncelleme tarihi |

### RLS Policies

- ✅ Public: Aktif içerikleri görebilir
- ✅ Admin: Tüm içerikleri görebilir, düzenleyebilir, silebilir

## 🎨 KULLANIM ÖRNEKLERİ

### Anasayfa Hero Bölümü
```
Başlık: Zarafet ve Şıklığın Adresi
Alt Başlık: Özel tasarım koleksiyonlarımızla tarzınızı yansıtın
Açıklama: Her mevsim için özenle seçilmiş, kaliteli ve şık ürünler...
Buton Metni: Koleksiyonu Keşfet
Buton Linki: /collections
Görsel: /images/grid1.png
```

### Hakkımızda - Hikaye
```
Başlık: Hikayemiz
Alt Başlık: Tutkuyla başlayan bir yolculuk
İçerik: (Uzun metin, Markdown formatında)
Mutenaa, moda ve kalite tutkusuyla 2020 yılında kuruldu...

**Vizyonumuz:** Her kadının gardırobunda...
**Misyonumuz:** Kaliteli ve şık ürünler...
```

### İletişim Bilgileri
```
Başlık: İletişim Bilgileri
İçerik:
📧 **E-posta:** info@mutenaa.com
📞 **Telefon:** +90 555 123 45 67
📱 **WhatsApp:** +90 555 123 45 67
🕐 **Çalışma Saatleri:** Hafta içi 09:00 - 18:00
```

## 🔧 API ENDPOINTS

### GET /api/page-editor/[page]
Bir sayfanın tüm bölümlerini getirir.

**Örnek:**
```bash
GET /api/page-editor/home
```

**Response:**
```json
{
  "sections": [
    {
      "id": "uuid",
      "page_key": "home",
      "section_key": "hero",
      "title": "Zarafet ve Şıklığın Adresi",
      ...
    }
  ]
}
```

### GET /api/page-editor/[page]/[section]
Belirli bir bölümü getirir.

**Örnek:**
```bash
GET /api/page-editor/home/hero
```

### PUT /api/page-editor/[page]/[section]
Bir bölümü günceller (Admin only).

**Örnek:**
```bash
PUT /api/page-editor/home/hero
Content-Type: application/json

{
  "title": "Yeni Başlık",
  "subtitle": "Yeni Alt Başlık",
  ...
}
```

## 📁 DOSYA YAPISI

```
mutenaa/
├── PAGE_EDITOR_MIGRATION.sql (Migration dosyası)
├── mutenaa/
│   ├── src/
│   │   ├── app/
│   │   │   ├── (admin)/
│   │   │   │   └── dashboard/
│   │   │   │       └── page-editor/
│   │   │   │           └── page.tsx (Admin UI)
│   │   │   └── api/
│   │   │       └── page-editor/
│   │   │           ├── [page]/
│   │   │           │   ├── route.ts (GET all sections)
│   │   │           │   └── [section]/
│   │   │           │       └── route.ts (GET/PUT section)
```

## ✅ TEST

1. Migration çalıştırıldı mı?
   ```sql
   SELECT COUNT(*) FROM page_contents;
   -- Sonuç: 19 satır
   ```

2. Admin panele gir:
   http://localhost:3000/dashboard/page-editor

3. Anasayfa → Hero seç

4. Başlığı değiştir ve kaydet

5. Önizle butonuna tıkla

6. Değişiklik görünüyor mu?

## 🚀 SONRAKI ADIMLAR

1. ✅ Migration çalıştır
2. ✅ Admin panelde test et
3. ⏳ Frontend'de kullan (Anasayfa, Hakkımızda, İletişim, Kargo sayfalarında)
4. ⏳ Markdown renderer ekle (opsiyonel)
5. ⏳ Görsel upload sistemi ekle (opsiyonel)

## 💡 İPUÇLARI

- **Markdown Kullanımı:** İçerik alanında Markdown formatı kullanabilirsiniz
  - `**kalın**` → **kalın**
  - `*italik*` → *italik*
  - `[link](url)` → [link](url)
  - `# Başlık` → Başlık

- **Renkler:** Hex formatında (#ffffff) veya color picker ile seçin

- **Görseller:** 
  - Public klasöründen: `/images/grid1.png`
  - Supabase Storage'dan: `https://...supabase.co/storage/...`
  - Harici URL: `https://example.com/image.jpg`

- **Linkler:**
  - İç linkler: `/collections`, `/about`, `/contact`
  - Dış linkler: `https://example.com`

## 🎉 TAMAMLANDI!

Artık tüm sayfalarınızı admin panelden düzenleyebilirsiniz! 🚀

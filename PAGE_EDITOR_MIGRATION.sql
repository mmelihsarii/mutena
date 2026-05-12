-- ============================================
-- PAGE EDITOR SYSTEM - COMPLETE CMS
-- ============================================
-- Tüm sayfalar için düzenlenebilir içerik sistemi
-- Anasayfa, Hakkımızda, İletişim, Kargo

-- Drop existing table
DROP TABLE IF EXISTS public.page_contents CASCADE;

-- Create new comprehensive table
CREATE TABLE public.page_contents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  page_key TEXT NOT NULL, -- 'home', 'about', 'contact', 'shipping'
  section_key TEXT NOT NULL, -- 'hero', 'features', 'cta', etc.
  
  -- Content fields
  title TEXT,
  subtitle TEXT,
  description TEXT,
  content TEXT, -- Long text content
  
  -- Media
  image_url TEXT,
  video_url TEXT,
  
  -- Links & Buttons
  button_text TEXT,
  button_link TEXT,
  link_text TEXT,
  link_url TEXT,
  
  -- Styling
  background_color TEXT DEFAULT '#ffffff',
  text_color TEXT DEFAULT '#000000',
  
  -- Metadata
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  
  -- Timestamps
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  
  -- Unique constraint
  UNIQUE(page_key, section_key)
);

-- Create index for faster queries
CREATE INDEX idx_page_contents_page_key ON public.page_contents(page_key);
CREATE INDEX idx_page_contents_active ON public.page_contents(is_active);

-- Enable RLS
ALTER TABLE public.page_contents ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "page_contents_select_public" ON public.page_contents
  FOR SELECT USING (is_active = true);

CREATE POLICY "page_contents_select_all_admin" ON public.page_contents
  FOR SELECT TO authenticated USING (public.is_admin(auth.uid()));

CREATE POLICY "page_contents_insert_admin" ON public.page_contents
  FOR INSERT TO authenticated WITH CHECK (public.is_admin(auth.uid()));

CREATE POLICY "page_contents_update_admin" ON public.page_contents
  FOR UPDATE TO authenticated USING (public.is_admin(auth.uid()));

CREATE POLICY "page_contents_delete_admin" ON public.page_contents
  FOR DELETE TO authenticated USING (public.is_admin(auth.uid()));

-- Trigger for updated_at
CREATE TRIGGER update_page_contents_updated_at 
  BEFORE UPDATE ON public.page_contents
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- ============================================
-- SEED DATA - DEFAULT CONTENT
-- ============================================

-- HOME PAGE (Anasayfa)
INSERT INTO public.page_contents (page_key, section_key, title, subtitle, description, button_text, button_link, image_url, display_order) VALUES
('home', 'hero', 'Zarafet ve Şıklığın Adresi', 'Özel tasarım koleksiyonlarımızla tarzınızı yansıtın', 'Her mevsim için özenle seçilmiş, kaliteli ve şık ürünler. Gardırobunuza değer katacak parçalar burada.', 'Koleksiyonu Keşfet', '/collections', '/images/grid1.png', 1),
('home', 'featured_categories', 'Öne Çıkan Kategoriler', 'En popüler koleksiyonlarımıza göz atın', NULL, 'Tümünü Gör', '/collections', NULL, 2),
('home', 'new_arrivals', 'Yeni Gelenler', 'Son eklenen ürünlerimizi keşfedin', 'Sezonun en trend parçaları şimdi stoklarımızda. Kaçırmayın!', 'Yeni Ürünleri İncele', '/collections', NULL, 3),
('home', 'quality_promise', 'Kalite Garantisi', 'Her üründe mükemmellik', 'Sadece en kaliteli kumaşlar ve işçilikle üretilmiş ürünler. %100 müşteri memnuniyeti garantisi.', 'Hakkımızda', '/about', '/images/grid2.png', 4),
('home', 'newsletter', 'Kampanyalardan Haberdar Olun', 'E-posta listemize katılın, özel indirimlerden ilk siz haberdar olun', NULL, 'Abone Ol', NULL, NULL, 5);

-- ABOUT PAGE (Hakkımızda)
INSERT INTO public.page_contents (page_key, section_key, title, subtitle, description, content, button_text, button_link, image_url, background_color, display_order) VALUES
('about', 'hero', 'Hakkımızda', 'Moda ve kalite tutkumuz', 'Mutenaa olarak, kadınların kendilerini özel hissetmelerini sağlayan, kaliteli ve şık ürünler sunuyoruz.', NULL, NULL, NULL, '/images/grid3.png', '#f9fafb', 1),
('about', 'story', 'Hikayemiz', 'Tutkuyla başlayan bir yolculuk', NULL, 'Mutenaa, moda ve kalite tutkusuyla 2020 yılında kuruldu. Amacımız, her kadının gardırobunda olması gereken, zamansız ve şık parçalar sunmak. Özenle seçtiğimiz kumaşlar, detaylı işçilik ve modern tasarımlarımızla fark yaratıyoruz.

Her ürünümüz, sizin için özel olarak tasarlanıyor ve üretiliyor. Müşteri memnuniyeti bizim için her şeyden önemli. Bu yüzden, satış sonrası destek ve kalite garantisi sunuyoruz.', 'Koleksiyonu İncele', '/collections', '/images/grid4.png', '#ffffff', 2),
('about', 'values', 'Değerlerimiz', 'Bizi biz yapan prensipler', NULL, '🌟 **Kalite:** Sadece en iyi kumaşlar ve işçilik
👗 **Tasarım:** Modern ve zamansız parçalar
💚 **Sürdürülebilirlik:** Çevreye duyarlı üretim
😊 **Müşteri Memnuniyeti:** %100 memnuniyet garantisi
🚚 **Hızlı Teslimat:** Türkiye geneli kargo', NULL, NULL, NULL, '#f9fafb', 3),
('about', 'team', 'Ekibimiz', 'Tutkulu ve deneyimli kadro', 'Moda, tasarım ve müşteri hizmetleri konusunda uzman ekibimizle, size en iyi hizmeti sunmak için çalışıyoruz.', NULL, 'İletişime Geç', '/contact', '/images/grid6.png', '#ffffff', 4);

-- CONTACT PAGE (İletişim)
INSERT INTO public.page_contents (page_key, section_key, title, subtitle, description, content, display_order) VALUES
('contact', 'hero', 'İletişim', 'Size nasıl yardımcı olabiliriz?', 'Sorularınız, önerileriniz veya siparişlerinizle ilgili her konuda bize ulaşabilirsiniz.', NULL, 1),
('contact', 'info', 'İletişim Bilgileri', NULL, NULL, '📧 **E-posta:** info@mutenaa.com
📞 **Telefon:** +90 555 123 45 67
📱 **WhatsApp:** +90 555 123 45 67
🕐 **Çalışma Saatleri:** Hafta içi 09:00 - 18:00

**Adres:**
Mutenaa Tekstil
Örnek Mahallesi, Moda Caddesi No:123
Kadıköy / İstanbul', 2),
('contact', 'faq', 'Sık Sorulan Sorular', 'Merak ettikleriniz', NULL, '**Kargo ne kadar sürer?**
Siparişiniz onaylandıktan sonra 2-3 iş günü içinde kargoya verilir. Teslimat süresi bölgenize göre 1-3 gün arasında değişir.

**İade politikanız nedir?**
Ürünü teslim aldıktan sonra 14 gün içinde iade edebilirsiniz. Ürün kullanılmamış ve etiketli olmalıdır.

**Ödeme seçenekleri nelerdir?**
Banka havalesi/EFT ile ödeme alıyoruz. Kredi kartı entegrasyonu yakında!

**Ürünler orijinal mi?**
Tüm ürünlerimiz kendi tasarımımız ve üretimimizdir. %100 orijinal ve kalitelidir.', 3),
('contact', 'form', 'Bize Yazın', 'Mesajınızı bırakın, en kısa sürede dönüş yapalım', NULL, NULL, 4);

-- SHIPPING PAGE (Kargo & İade)
INSERT INTO public.page_contents (page_key, section_key, title, subtitle, description, content, display_order) VALUES
('shipping', 'hero', 'Kargo & İade', 'Teslimat ve iade koşulları', 'Siparişlerinizin güvenli ve hızlı bir şekilde elinize ulaşması için özenle çalışıyoruz.', NULL, 1),
('shipping', 'shipping_info', 'Kargo Bilgileri', 'Teslimat süreci', NULL, '📦 **Kargo Firması:** Aras Kargo / Yurtiçi Kargo

🚚 **Kargo Süresi:**
- Siparişiniz onaylandıktan sonra 2-3 iş günü içinde kargoya verilir
- Teslimat süresi: 1-3 iş günü (bölgenize göre değişir)
- Toplam: 3-6 iş günü

💰 **Kargo Ücreti:**
- 500 TL ve üzeri siparişlerde **ÜCRETSİZ KARGO**
- 500 TL altı siparişlerde: 50 TL

📍 **Kargo Takibi:**
- Kargo takip numaranız e-posta ile gönderilir
- Sipariş detaylarından takip edebilirsiniz

🌍 **Teslimat Bölgeleri:**
- Türkiye geneli teslimat yapıyoruz
- Adalar ve uzak bölgelerde +1-2 gün ek süre', 2),
('shipping', 'return_policy', 'İade Koşulları', 'Kolay iade süreci', NULL, '✅ **İade Süresi:** Ürünü teslim aldıktan sonra 14 gün içinde

📋 **İade Koşulları:**
- Ürün kullanılmamış olmalı
- Etiketleri sökülmemiş olmalı
- Orijinal ambalajında olmalı
- Fatura ile birlikte gönderilmeli

🔄 **İade Süreci:**
1. İletişim sayfasından bize ulaşın
2. İade onayı alın
3. Ürünü kargoya verin (kargo ücreti müşteriye aittir)
4. Ürün tarafımıza ulaştıktan sonra 3-5 iş günü içinde iade işlemi yapılır

💳 **İade Ödemesi:**
- Banka hesabınıza iade
- Veya yeni ürün değişimi

❌ **İade Edilemeyen Ürünler:**
- İç giyim ürünleri (hijyen nedeniyle)
- Kullanılmış veya yıkanmış ürünler
- Etiketi sökülmüş ürünler', 3),
('shipping', 'exchange', 'Değişim', 'Beden veya model değişimi', NULL, '🔄 **Değişim Koşulları:**
- Ürün kullanılmamış ve etiketli olmalı
- 14 gün içinde değişim talebi
- Stokta olması durumunda değişim yapılır

📝 **Değişim Süreci:**
1. Bize ulaşın ve değişim talebinde bulunun
2. Ürünü kargoya verin
3. Yeni ürün size gönderilir
4. Değişim kargo ücreti tarafımızdan karşılanır

💡 **Not:** Fiyat farkı olan ürünlerde, fark tutarı ödenir veya iade edilir.', 4),
('shipping', 'contact_shipping', 'Kargo ile İlgili Sorularınız mı Var?', 'Bize ulaşın, yardımcı olalım', NULL, '📧 **E-posta:** kargo@mutenaa.com
📞 **Telefon:** +90 555 123 45 67
🕐 **Çalışma Saatleri:** Hafta içi 09:00 - 18:00', 5);

-- ============================================
-- SUCCESS MESSAGE
-- ============================================
DO $$
BEGIN
  RAISE NOTICE '✅ Page Editor System kuruldu!';
  RAISE NOTICE '📄 4 sayfa: home, about, contact, shipping';
  RAISE NOTICE '📝 Toplam % satır eklendi', (SELECT COUNT(*) FROM public.page_contents);
  RAISE NOTICE '🎨 Admin panelden düzenlenebilir';
END $$;

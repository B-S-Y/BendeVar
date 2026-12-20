# Ek tasarım token'ları

STIL_STANDARTLARI.md'de olmayan, ekranlardan ölçülen değerler (PNG 2x → dp, 4'lük ızgaraya yuvarlandı). Belgeyle çelişmez.

| Değer | Hangi ekrandan | Neden |
|---|---|---|
| Ekran yan kenar boşluğu 16 | 2.01 Ana Sayfa (32 px) | Kart, arama ve segment hizası |
| Boşluk ölçeği 4/8/12/16/20/24/32/48 | 2.01, 3.02, 5.01 | Tüm dikey ritimler 4'ün katı |
| Kart köşesi 12 | 2.01 kart (Bileşenler v6) | Liste kartı |
| Büyük kart köşesi 16 | 3.02 form kartı, 5.01 istatistik/menü kartları | Form ve profil kartları |
| Alt sayfa / panel üst köşesi 24 | 1.01, 1.02, 3.01, 1.15b | Karşılama paneli ve bottom sheet |
| Küçük görsel (kart) 88×88, köşe 12 | 2.01 (176 px) | Kart küçük resmi |
| Detay görsel yüksekliği 188 | 2.14 (380 px) | Detay üst görsel alanı |
| Fotoğraf karosu 80×80 | 3.02 | Fotoğraf ekle karoları |
| Segment yüksekliği 44, iç boşluk 4 | 2.01, 4.01 | Segment kontrolü |
| Kategori çipi min. yükseklik 48 | 3.02 (80 px), doküman 48 dp dokunma alanı | Dokunma alanı kuralı |
| Alt menü hap 60×44, logo butonu 44×44 | Alt menü durumları (ortak) | Hap 120×88 px, logo 88 px |
| Rozet min. 18 | Alt menü durumları | Kırmızı rozet çapı |
| Başarı dairesi 96 | 3.07 | İlan yayınlandı |
| Profil avatarı 96 | 5.01 (144 px) | Profil üst alan |
| Durum etiketi (hap) yatay 12, dikey 6 | 5.07, 3.07 | "Ödünçte", "Yayında" |
| Kart kenarlığı (açık) = pasif zemin #E1E5EC | 2.01 | Belgedeki bir renk yeniden kullanıldı |
| Üst bar içi alan zemini (açık) beyaz %10, kenar beyaz %20 | 2.01 topluluk kutusu | Lacivert üstünde saydam katman |
| Okunmamış satır zemini (açık) #F3F7FE | 4.01, 4.07 | Çok açık mavi satır vurgusu |
| Karşılama başlığı/alt yazı rengi lacivert üstünde #D5DCEB | 1.01 slogan | Beyazın yumuşak hali |
| Scrim (açık) #0B1220 %60 | 3.01, 1.15b | Alt sayfa arka perdesi |
| Tanıtım halkası 168, iç daire 112, ikon 52 | Figma'da yok; 1.01 halkalarından küçültüldü | Onboarding görseli |
| Tanıtım alt paneli 316 (+ alt güvenli alan) | Figma'da yok; başlık 2 + metin 3 satır + nokta + düğme | Onboarding paneli |
| Etkin sayfa noktası 24×8 (pasif 8×8) | Figma'da yok | Onboarding sayfa göstergesi |

## Belgede koyu karşılığı olmayan roller (geçici)
`app_colors.dart` içinde `// TODO(koyu-tema): belgede yok, geçici` ile işaretli: birincil basılı hal, gümüş (pasif ikon), ikincil düğme yazı/kenar/basılı zemin, karşılama zemini, üst bar içi alan zemini/kenarı, scrim, okunmamış satır zemini. Ayrıntı: DEVIATIONS.md.

## 1.01 animasyonu (ANIMASYON_1.01.md)
| Değer | Hangi kaynaktan | Neden |
|---|---|---|
| heroTop #06112B, heroBlue #5B8CFF, heroSilver #A9B2C2, heroDeep #2F5FC4 | ANIMASYON_1.01.md | Gradyan üstü, halka, parçacık |
| Panel yüksekliği 330 → 700, köşe 28, içerik kenarı 20/30/34 | ANIMASYON_1.01.md | Karşılama → giriş büyümesi |
| Logo 104, "Bende Var" 34/-0,4, ad boşluğu 14, slogan boşluğu 8 | ANIMASYON_1.01.md | Karşılama logo grubu |
| Süre/eğri/gecikme sabitleri | ANIMASYON_1.01.md | `auth_motion.dart` |
| envelopeLine / envelopeSurface / envelopeRingInner / envelopeRingOuter | 1.09/1.06 sade zarf amblemi | Çizgi (açık #0B1D45, koyu #8FB0F0), dolgu (açık #FFFFFF, koyu #141D35), iç/dış halka (açık #B8C6DE/#D5DEEE, koyu #3A4A85/#2A3560 geçici); amblem 160 dp (referans 92 birim), yer 184 dp; çizgi kalınlıkları sabit: zarf gövdesi ve kapak 3 dp, halkalar 1,5 dp (`EnvelopeAnimation.lineStroke/ringStroke`) |
| Başlık → alt başlık 6 (`AppSpacing.titleGap`) | 1.08/1.09 mockup (Kayit2_1.09_mockup.html), 1.05, 1.07, 1.10 | Mockup'taki 6 dp; görünüm aynı kalsın diye 4'lük ızgaraya yuvarlanmadı |
| Alan → kural metni 6 (`AppSpacing.hintGap`) | 1.08 mockup, 1.07 | Şifre kuralı alana yakın durur |
| Durum hapı dikey iç boşluk 6, köşe 20 (`AppSpacing.pillPadV`, `AppRadius.pill`) | 1.09 mockup ("Bekleniyor") | Hap biçimi |
| Sıkı satır aralığı 10 (`AppSpacing.compactGap`) | 1.09 mockup alt bağlantılar, 1.06, 1.08 şartlar kutusu | Mockup ölçüsü |
| "Gönderildi" dikey yığını 14 (`AppSpacing.sentGap`) | 1.09 mockup, 1.06 | Zarf, başlık, e-posta, açıklama arası |
| Logo → "Bende Var" 7, adım noktası → etiket 7 (`AppSpacing.brandGap`) | 1.09 mockup (şerit, adım göstergesi) | Mockup ölçüsü |
| Yükleniyor halkası çizgisi 2 (`AppSizes.spinnerStroke`) | Ortak düğmeler | Düğme yüksekliğine oranlı ince halka |
| Hata ikonu dikey kaydırma 1 (`AppSizes.errorIconNudge`) | Ortak alan (hata satırı) | İkonu metnin ilk satırıyla hizalar |
| Bağlantı basılı opaklığı %70 (`kLinkPressedAlpha`) | Ortak metin bağlantısı | Basılı geri bildirimi |
| Zarf animasyonu 1,4 sn (`AppMotion.envelopeSeconds`), halka nefesi 2,8 sn (`AppMotion.envelopeBreath`) | 1.09/1.06 sade zarf amblemi | Süreler tek sabitten; aralıklar `AppMotion.envelope*` |
| Radyo işareti 24, iç nokta 12 (`AppSizes.radio`, `AppSizes.radioDot`) | 1.16d "Kim görebilir?", 1.18 "Ne zaman hatırlatalım?" | Çerçevedeki radyo çapı; seçili halka 2 dp (`focusRing`), seçili değil 1,5 dp (`borderStrong`) |
| Sheet içi bölüm geçişi 220 ms (`AppMotion.sheetContent`), eğri `AppMotion.standard` | 1.16e kurucu işlemleri (davet kodu bölümü, açıklama) | Kısa, sıçramayan boyut/solma geçişi; sayfa geçişinden (280) biraz kısa |
| Segment kontrolü: dış çerçeve 1, iç boşluk 4 (`AppSpacing.xs`), segment yüksekliği 48 (`AppSizes.tapTarget`), iç köşe = dış köşe − iç boşluk, kayma 200 ms (`AppMotion.segment`) | 1.16e "Kim görebilir?" | Tek kaplı segment; seçili dolgu kabın içinde eş merkezli köşeyle durur |
| Profil üst çubuğu 64 (`ProfileSizes.topBar`) | 5.02–5.23 | Durum çubuğu altı başlık çubuğu |
| Süzgeç / koşul çipi 32, köşe 10 (`ProfileSizes.chip`, `AppRadius.buttonSmall`) | 5.07, 5.09, 5.15, 5.17, 5.23 | Görsel yükseklik; dokunma alanı 48 |
| Eşya görseli 56 / 72 / 44 (`ProfileSizes.thumb`, `thumbLarge`, `thumbSmall`), köşe 12 | 5.07, 5.10, 5.14/5.17 | Kart, işlem başlığı, küçük satır |
| Kişi satırı avatarı 40, yorum avatarı 36, başka profil 80, profili düzenle 88 | 5.10, 5.03, 5.04, 5.02 | `ProfileSizes.avatar*` |
| Başarı dairesi 96, içindeki tik 56 | 5.16, 5.20, 5.22 | `ProfileSizes.successCircle`, `successIcon` |
| Zaman çizelgesi noktası 12, satır 44 | 5.10–5.13 | `ProfileSizes.timelineDot`, `timelineRow` |
| Puan dağılımı çubuğu 6, büyük puan 40 | 5.03, 5.06 | `ProfileSizes.ratingBar`, `ratingBig` |
| Yıldız 12 / 14 / 18 / 36 | 5.03 liste, 5.03 özet, 5.13 kart, 5.23 seçim | `ProfileSizes.star*` |
| Kod kutusu 44×56, tuş satırı 56 | 5.19 | `ProfileSizes.codeBox*`, `keypadRow` |
| Kamera alanı 280, QR görseli 240 | 5.18, 5.21 | `ProfileSizes.scanFrame`, `qrImage` |
| Başka profil eşya görseli oranı 184×120 | 5.04 | `ProfileSizes.itemAspect` |

## Ana Sayfa / Favorilerim sıkı düzen (Emine, Figma'da yok)

| Değer | Hangi ekrandan | Neden |
|---|---|---|
| Kart görseli 72 (`AppSizes.listingCardThumb`; eski `thumb` 88), içindeki simge 28 (`listingCardThumbIcon`; eski 32) | 2.01, 2.19 kartı | Ekrana daha çok kart sığsın; oran ~%82 |
| Kart iç boşluğu yatay 12 / dikey 8 (`AppSpacing.md` / `sm`; eski her yön 12), kartlar arası 8 (`sm`; eski 12), meta → sahip satırı 4 (`xs`; eski 8) | 2.01, 2.19 kartı | Aynı oranda sıkılaştırma |
| Kart yazıları: başlık `bodyStrong` 15 (eski `appBar` 16), meta `caption` 12 (eski `bodySmall` 14), kalp 22 (`iconAppBar`; eski 24) | 2.01, 2.19 kartı | Var olan yazı rolleri; sahip satırıyla aynı boy, okunur |
| Üst çubuk arama/filtre ikonları 22 (`iconAppBar`), dokunma 48; arama noktası 8 (`dot`), filtre rozeti 18 (`badge`), ikisi de `onAppBar` | 2.01 üst satır | Kalp ikonuyla aynı ölçü; lacivert çubukta görünür |
| "Yukarı çık" düğmesi görünen çap 40 (`AppSizes.backToTop`), dokunma 48, eşik 240 kaydırma (`backToTopThreshold`), kayma 450 ms / belirme 200 ms (`AppMotion.backToTopScroll` / `backToTopFade`), gölge `AppShadows.sm` | 2.01, 2.19 | Küçük, yüzen düğme; listeye alt boşluk `BackToTop.bottomInset` (48 + 12) |

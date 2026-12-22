# FIT — Spor Salonu Yönetim Sistemi

Bu proje, Veritabanı Yönetim Sistemleri dersi için hazırladığım spor salonu yönetim sistemidir. SQL Server üzerinde 10 tablodan oluşan bir veritabanı kurdum. Üye, üyelik planı, eğitmen, ders, üyelik, ödeme, ders kaydı, işlem geçmişi ve mağazada satılan supplement ürünleri ile bu ürünlerin satışlarını burada tutuyorum. Veritabanını koyu temalı bir masaüstü uygulamasıyla yönetiyorum. Ekstra olarak bir de tanıtım sayfası hazırladım.

Windows masaüstü uygulaması · .NET 11 · SQL Server 2025 · 65 hazır komut · 9 rapor görünümü · 6 otomatik işlem · 12 arama yapısı · 105/105 test

---

## İçindekiler

- [Öne Çıkanlar](#öne-çıkanlar)
- [Sürüm ve Commit Aşamaları](#sürüm-ve-commit-aşamaları)
- [Ekran Görüntüleri](#ekran-görüntüleri)
- [Mağaza Modülü](#mağaza-modülü)
- [Veritabanı Tasarımı](#veritabanı-tasarımı)
- [Uygulamanın Yapısı](#uygulamanın-yapısı)
- [Kurulum ve Çalıştırma](#kurulum-ve-çalıştırma)

---

## Öne Çıkanlar

- Spor salonu için üye, üyelik planı, eğitmen, ders, üyelik, ödeme, ders kaydı, işlem geçmişi ve mağaza (supplement ürünleri + satışları) bilgilerini tutan 10 tablolu bir veritabanı hazırladım. Tabloları birbirine bağladım ve kayıtların doğru girilmesi için gerekli kuralları koydum.
- Ekleme, listeleme, görüntüleme, güncelleme ve silme işlemlerinin hepsini veritabanındaki hazır komutlarla yaptım. Uygulama doğrudan sorgu çalıştırmıyor.
- İş kurallarını veritabanına ekledim: aynı telefon numarası iki kez kaydedilemiyor, dolu bir derse yeni kayıt alınmıyor, aynı üye aynı derse iki kez yazılamıyor, pasif plana veya derse kayıt yapılamıyor, tutar sıfır ya da negatif olamıyor. Hatalı işlemlerde kullanıcıya Türkçe uyarılar gösteriliyor.
- Üye bilgileri değiştiğinde işlem geçmişine otomatik kayıt ekleniyor. Bir ödeme girildiğinde bekleyen üyelik kendiliğinden aktif oluyor. Kayıtlı öğrencisi olan bir ders silinmek istendiğinde tamamen silinmiyor, pasif hale getiriliyor.
- **Yeni:** Mağazada supplement ürünleri satılıyor. Satış yapıldığında stok otomatik düşüyor, satış silindiğinde veya adedi azaltıldığında stok geri ekleniyor; stok yetmiyorsa satış veritabanı tarafından reddediliyor. Satılmış bir ürün silinmek istendiğinde kaybolmuyor, pasif hale getiriliyor.
- Raporlar ekranında en çok ödeme yapan üyeler, aylık gelir, eğitmenlerin ders yoğunluğu, popüler dersler, süresi yaklaşan üyelikler, işlem geçmişi, aylık mağaza satış özeti ve en çok satan supplementler gibi 9 farklı rapor bulunuyor.
- Masaüstü uygulamasını koyu tema ve yeşil vurgu rengiyle tasarladım. Genel bakış, 10 kayıt yönetimi sayfası (aralarında mağaza vitrini, mağaza ürünleri ve mağaza satışları), raporlar ve ayarlar ekranlarının hepsini oluşturdum.
- Projeyi denemek için 105 kontrol hazırladım. Testler tek seferde çalışıyor ve sonunda veritabanında kalıcı değişiklik bırakmıyor. Kontrollerin tamamı başarılı.
- Ekstra olarak bir tanıtım sayfası hazırladım. Sayfada dersleri filtreleyebiliyor, fiyatları toplam ve aylık olarak görebiliyor, mağaza ürünlerini inceleyebiliyor, form doldurabiliyor ve mobil menüyü kullanabiliyorsunuz.

---

## Sürüm ve Commit Aşamaları

Projeyi konu konu ayırarak adım adım commit'ledim; böylece her aşamada ne yaptığım git geçmişinden okunabiliyor:

1. `feat(db)` — Veritabanı şeması: tablolar, kısıtlar, index'ler, view'lar, hazır komutlar, trigger'lar, örnek veriler ve testler.
2. `feat(app)` — WinForms masaüstü uygulaması, ekran görüntüleri ve kısayollar.
3. `docs+site` — README, ER diyagramı ve statik tanıtım sayfası.
4. **`feat(store)` (v1.1.0)** — Projenin adı **ARDFIT → FIT** olarak değiştirildi (veritabanı adı dahil: `FitDB`), yeni **Mağaza (supplement satış)** modülü eklendi: 2 yeni tablo, 14 yeni hazır komut, 2 yeni view, 3 yeni trigger, 3 yeni index, 3 yeni uygulama sayfası, 2 yeni rapor, 27 yeni test ve güncel ekran görüntüleri.
5. **`feat(db): tek dosya`** — Bütün SQL kurulumu tek dosyada toplandı: `database/FitDB_TekDosya.sql` (yedi adım tek dosyada) ve onu üreten `scripts/tek-dosya.ps1`; `deploy.ps1 -SingleFile` ile tek dosyadan kurulum.
6. **`release`** — Derlenmiş tek dosya uygulama: `release/Fit.exe` (v1.1.0, .NET gerektirmez), `appsettings.json` ve `OKUBENI.txt`; `v1.1.0` etiketi.

---

## Ekran Görüntüleri

Aşağıda uygulamanın her ekranından birer görüntü var. Hepsini ben hazırladım.

### 01 — Genel Bakış
Genel bakış ekranını hazırladım. Burada üyeler, üyelikler, gelirler ve mağaza geliriyle ilgili özet bilgilerin yanında son 6 ayın gelir grafiği, süresi yaklaşan üyelikler ve son ödemeler yer alıyor.

![Genel Bakış](docs/screenshots/01-genel-bakis.png)

### 02 — Üyeler
Üyeler sayfasında arama yapabiliyor, yeni üye ekleyebiliyor, var olan üyeyi düzenleyebiliyor ve silebiliyorsunuz. Aynı telefon numarasıyla ikinci bir kayıt açılmıyor ve zorunlu alanlar boş bırakılamıyor.

![Üyeler](docs/screenshots/02-uyeler.png)

### 03 — Üyelik Planları
Üyelik planları sayfasında plan adı, süresi ve ücreti üzerinde ekleme, düzenleme ve silme işlemlerini yapabiliyorsunuz.

![Üyelik Planları](docs/screenshots/03-uyelik-planlari.png)

### 04 — Eğitmenler
Eğitmenler sayfasında eğitmenin adı, uzmanlığı ve maaşı gibi bilgileri ekleyip düzenleyebiliyor veya silebiliyorsunuz.

![Eğitmenler](docs/screenshots/04-egitmenler.png)

### 05 — Dersler
Dersler sayfasında haftalık ders programını, dersi veren eğitmeni, kontenjanı ve kayıtlı öğrenci sayısını görebiliyor; yeni ders ekleyip düzenleyebiliyorsunuz.

![Dersler](docs/screenshots/05-dersler.png)

### 06 — Üyelikler
Üyelikler sayfasında bir üyeyi bir plana bağlayabiliyor, başlangıç ve bitiş tarihlerini girip durumunu (aktif, beklemede, iptal veya süresi doldu) takip edebiliyorsunuz.

![Üyelikler](docs/screenshots/06-uyelikler.png)

### 07 — Ödemeler
Ödemeler sayfasında nakit, kredi kartı, havale veya online ödeme kayıtlarını girebiliyorsunuz. Bir ödeme girildiğinde bekleyen üyelik kendiliğinden aktif hale geliyor.

![Ödemeler](docs/screenshots/07-odemeler.png)

### 08 — Ders Kayıtları
Ders kayıtları sayfasında üyeleri derslere kaydedebiliyorsunuz. Dolu bir derse kayıt alınmıyor, aynı üyeyi aynı derse ikinci kez yazamıyorsunuz ve pasif derslere kayıt yapılamıyor.

![Ders Kayıtları](docs/screenshots/08-ders-kayitlari.png)

### 09 — Rapor: En Çok Ödeyen Üyeler
Bu raporda en çok ödeme yapan üyeleri; iletişim bilgileri, ödeme sayıları ve toplam ödeme tutarlarıyla birlikte görebiliyorsunuz.

![En Çok Ödeyen Üyeler](docs/screenshots/09-rapor-en-cok-odeyen.png)

### 10 — Rapor: Denetim Kayıtları
Bu raporda üye, ödeme, ders ve mağaza silme gibi işlemlerde otomatik olarak tutulan işlem geçmişini görebiliyorsunuz.

![Denetim Kaydı](docs/screenshots/10-rapor-denetim.png)

### 11 — Mağaza
Mağaza vitrininde supplement ürünleri kategori rengi, fiyatı ve stok durumuyla kartlar halinde listeleniyor. Kategoriye göre filtreleyip arama yapabiliyor, bir ürün seçip üyeyi ve adedi belirleyerek hızlı satış yapabiliyorsunuz. Satış anında stok düşüyor; sağ altta bu ayın mağaza özeti, alt tarafta son mağaza satışları yer alıyor.

![Mağaza](docs/screenshots/11-magaza.png)

### 12 — Mağaza Ürünleri
Mağaza ürünleri sayfasında ürünün adı, markası, kategorisi, miktarı, fiyatı, stoğu ve aktiflik durumu üzerinde ekleme, düzenleme ve silme işlemleri yapılabiliyor. Aynı ad ve markayla ikinci ürün eklenemiyor; satılmış bir ürün silinmek istendiğinde tamamen silinmiyor, pasif hale getiriliyor.

![Mağaza Ürünleri](docs/screenshots/12-magaza-urunleri.png)

### 13 — Mağaza Satışları
Mağaza satışları sayfasında hangi üyeye hangi üründen kaç adet satıldığı, birim fiyatı, toplam tutarı ve satış tarihi görülüyor. Satış eklenince stok otomatik düşüyor, satış silinince veya adedi değiştirilince stok buna göre güncelleniyor.

![Mağaza Satışları](docs/screenshots/13-magaza-satislari.png)

### 14 — Rapor: En Çok Satan Supplementler
Bu raporda ürün başına satış sayısını, satılan adedi, toplam geliri ve kalan stoğu görebiliyorsunuz. Aynı sayfadaki diğer mağaza raporu da son 12 ayın satış adedi ve gelirini aylık olarak özetliyor.

![Mağaza Raporu](docs/screenshots/14-rapor-magaza.png)

---

## Mağaza Modülü

Salon içindeki mağazada satılan supplement ürünlerini ve satışlarını yöneten bölüm. Kuralların tamamı veritabanında duruyor; uygulama yalnızca hazır komutları çağırıyor.

### Nasıl çalışıyor?

- **Ürün kartları:** Her ürünün kategorisi (Protein, Kreatin, Amino Asit, Vitamin, Pre-Workout, Yağ Yakıcı, Enerji Barı) renkli bir şeritle, fiyatı ve stok durumu (stok azaldıysa "Kritik", bittiyse "Tükendi") kart üzerinde gösteriliyor.
- **Hızlı satış:** Vitrinden ürün seçilir, üye ve adet (1–100) belirlenir; "Satışı Tamamla" denince `sp_SupplementSatis_Ekle` çalışır. Ürün pasifse, stok yetmiyorsa veya adet aralık dışındaysa işlem yapılmaz ve nedeni Türkçe gösterilir.
- **Stok takibi:** Stok değerini uygulama elle değiştirmiyor. `trg_SupplementSatis_Stok` trigger'ı satış eklendiğinde stoğu düşürüyor, satış silindiğinde geri ekliyor, satır güncellendiğinde aradaki farkı uyguluyor. Stok eksiye düşecekse trigger `THROW` ile işlemi geri alıyor. Çok satırlı işlemlerde adetler ürün bazında toplanıyor.
- **Satılmış ürün silinmez:** `trg_Supplementler_Sil` trigger'ı (INSTEAD OF DELETE) ürünün satışı varsa kaydı silmek yerine `Aktif = 0` yapıyor; satış geçmişi ve raporlar bozulmuyor.
- **İşlem geçmişi:** Ürün ekleme, silme, ad/fiyat gibi alanların değişimi `trg_Supplementler_Denetim` ile Denetim Kaydı tablosuna yazılıyor; yalnızca stok değişimi log kalabalığı yapmaması için atlanıyor.
- **Raporlar:** `vw_MagazaSatisOzet` aylık satış adedi ve geliri, `vw_EnCokSatanSupplementler` ürün başına satış sayısı, satılan adet, gelir ve kalan stoğu veriyor. Genel Bakış ekranındaki "Mağaza Geliri" kartı `sp_Magaza_Ozet` komutunu kullanıyor.

### Mağaza veritabanı nesneleri

| Nesne | Ad | Görevi |
|---|---|---|
| Tablo | `Supplementler` | Ürün adı, marka, kategori, miktar, fiyat, stok, aktiflik |
| Tablo | `SupplementSatislari` | Hangi üyeye, hangi üründen, kaç adet, hangi fiyattan satıldığı |
| Komut (6) | `sp_Supplement_Ekle/Listele/Getir/Guncelle/Sil/Kombo` | Ürün CRUD + seçim listesi |
| Komut (5) | `sp_SupplementSatis_Ekle/Listele/Getir/Guncelle/Sil` | Satış CRUD + stok ve fiyat kontrolleri |
| Komut (1) | `sp_Magaza_Ozet` | Bu ayki satış sayısı, gelir, aktif ürün, kritik stok |
| Komut (2) | `sp_Rapor_MagazaSatisOzet`, `sp_Rapor_EnCokSatanSupplementler` | Mağaza raporları |
| View (2) | `vw_MagazaSatisOzet`, `vw_EnCokSatanSupplementler` | Rapor görünümleri |
| Trigger (3) | `trg_SupplementSatis_Stok`, `trg_Supplementler_Sil`, `trg_Supplementler_Denetim` | Stok, pasife alma, işlem geçmişi |
| Index (3) | `IX_Supplementler_AdMarka`, `IX_SupplementSatis_Tarih`, `IX_SupplementSatis_UyeID` | Arama, tarih ve üye bazlı listeleme |

---

## Veritabanı Tasarımı

Veritabanını SQL Server üzerinde kurdum; sunucu adı localhost, veritabanı adı FitDB. Kurulum dosyalarını veritabanı klasörüne sırayla koydum. Kurulum betiğini çalıştırdığımda bu dosyalar sırasıyla işleniyor ve veritabanı hazır hale geliyor. İstediğim zaman betiği tekrar çalıştırıp her şeyi baştan kurabiliyorum.

### Veritabanı Diyagramı

![FIT Veritabanı Diyagramı](database/diagram.svg)

Diyagramı database/diagram.svg dosyasına çizdim. Üzerinde 10 tablo, aralarındaki 8 bağlantı ve hangi alanın anahtar olduğunu gösteren işaretler var.

### Tablolar Arasındaki Bağlantılar

- Üyeler ile Üyelikler birbirine bağlı. Bir üyeyi silince o üyeye ait üyelikler, ödemeler, ders kayıtları ve mağaza satışları da birlikte siliniyor.
- Üyelik planları ile üyelikler bağlı. Üyeliği bulunan bir planı silmek istediğimde sistem izin vermiyor.
- Üyelikler ile ödemeler bağlı. Bir üyeliği silince ona bağlı ödemeler de siliniyor.
- Eğitmenler ile dersler bağlı. Dersi olan bir eğitmeni silemiyorum ama pasif duruma alabiliyorum.
- Üyeler ile ders kayıtları bağlı. Bir üyeyi silince ders kayıtları da gidiyor. Aynı üyeyi aynı derse ikinci kez kaydedemiyorum.
- Dersler ile ders kayıtları bağlı. Kayıtlı öğrencisi olan bir dersi silmek istediğimde ders tamamen silinmiyor, pasif hale getiriliyor.
- Supplementler ile mağaza satışları bağlı. Ürünün satışı varsa silinmek istendiğinde ürün pasif hale getiriliyor; böylece satış geçmişi korunuyor.
- Üyeler ile mağaza satışları bağlı. Bir üye silinince ona ait mağaza satışları da siliniyor ve stok trigger'ı silinen satışların adetini stoğa geri ekliyor.

İşlem geçmişini tutan Denetim Kaydı tablosunu bilerek hiçbir tabloya bağlamadım. Böylece silinen kayıtların numaraları ve açıklamaları kaybolmadan kalıyor.

### Tablolar ve Örnek Veriler

- Üyeler: 14 kayıt. Ad, soyad, telefon, e-posta, doğum tarihi, cinsiyet, kayıt tarihi ve aktiflik bilgileri tutuluyor. Telefon numarası her üyede farklı olmak zorunda.
- Üyelik Planları: 4 kayıt. Aylık 1.200 TL, 3 Aylık 3.200 TL, 6 Aylık 5.800 TL ve Yıllık 9.900 TL planları var.
- Eğitmenler: 4 kayıt. Arda Tunç, Melis Doğan, Kerem Aksoy ve Sinan Bulut'un uzmanlık alanı, telefonu, maaşı, işe giriş tarihi ve aktiflik durumu var.
- Dersler: 8 kayıt. Ders adı, eğitmeni, günü, başlangıç saati, süresi, kontenjanı, yapıldığı salon ve aktiflik bilgisi var.
- Üyelikler: 14 kayıt. Hangi üyenin hangi plana sahip olduğu, başlangıç ve bitiş tarihi, durumu ve oluşturulma tarihi tutuluyor.
- Ödemeler: 19 kayıt. Hangi üyeliğe ait olduğu, tutarı, ödeme tarihi, yöntemi ve açıklaması var.
- Ders Kayıtları: 23 kayıt. Üye, ders ve kayıt tarihi tutuluyor. Aynı üye aynı derse bir kez kaydedilebiliyor.
- Supplementler: 10 kayıt. Whey protein, kreatin, BCAA, pre-workout, L-carnitine, multivitamin, protein bar ve omega 3 ürünleri; marka, kategori, miktar, fiyat ve stok bilgileriyle birlikte duruyor. Toplam stok 202 adet.
- Mağaza Satışları: 14 kayıt. Hangi üyeye hangi ürünün kaç adet ve hangi fiyattan satıldığı, toplam tutar ve satış tarihi tutuluyor. Toplam satış 15.324 TL.
- Denetim Kaydı: 57 kayıt. Hangi tabloda ne işlem yapıldığı, kaydın numarası, açıklaması, işlemi yapan kullanıcı ve tarihi tutuluyor.

Başlangıçta toplam 167 kayıt var; bunun 57 tanesi otomatik işlemlerin yazdığı işlem geçmişi kayıtları. Tarihleri sabit olarak hazırladım; süresi yaklaşan üyelikler, bu ayki gelir ve mağaza özeti gibi hesaplar çalıştığı günün tarihine göre kendini güncelliyor.

### Veritabanındaki Kurallar

- Her tabloda kayıtları benzersiz tutan otomatik artan bir numara var.
- Tablolar arasında 8 bağlantı var. Bunlardan 5 tanesinde üst kayıt silinince alt kayıtlar da birlikte siliniyor (üyelikler, ödemeler, ders kayıtları ve mağaza satışları).
- 4 kural ile tekrar engelleniyor: aynı telefon numarası ikinci kez kaydedilemiyor, aynı plan adı iki kez kullanılamıyor, aynı üye aynı derse ikinci kez kaydedilemiyor ve aynı ad + markayla ikinci bir supplement ürünü eklenemiyor.
- Cinsiyet alanına yalnızca Kadın, Erkek veya Belirtilmedi yazılabiliyor.
- Plan süresi 1 ile 36 ay arasında, plan fiyatı ve eğitmen maaşı sıfır veya daha büyük olmalı.
- Ders kontenjanı 1 ile 100 arasında, ders süresi 15 ile 180 dakika arasında olmalı. Ders günü Pazartesi ile Pazar arasındaki günlerden biri olabilir.
- Üyelik bitiş tarihi başlangıç tarihinden önce olamıyor. Üyelik durumu Aktif, Beklemede, İptal veya Süresi Doldu olabilir.
- Ödeme tutarı sıfırdan büyük olmalı. Ödeme yöntemi Nakit, Kredi Kartı, Havale veya Online olabilir.
- Supplement kategorisi yalnızca Protein, Kreatin, Amino Asit, Vitamin, Pre-Workout, Yağ Yakıcı veya Enerji Barı olabilir. Ürün miktarı ve stoğu negatif olamıyor, fiyatı sıfırdan büyük olmalı.
- Mağaza satışında adet 1 ile 100 arasında, birim fiyat sıfırdan büyük ve toplam tutar birim fiyat ile adedin çarpımına eşit olmalı. Ayrıca hazır komut, satış anındaki stoğun yeterli olup olmadığını ve ürünün aktif olup olmadığını kontrol ediyor.
- Tarih alanlarına değer girilmezse o anki tarih otomatik yazılıyor; yeni kayıtların aktiflik bilgisi açık başlıyor; işlem geçmişine kaydı yapan kullanıcının adı otomatik ekleniyor.

### Aramayı ve Raporları Hızlandıran Yapılar

Veritabanında arama ve raporları hızlandırmak için 12 tane ek yapı kullandım. Bunlar üye adına göre arama yapmayı, aylık gelir raporunu, üyeye göre ödeme listelemeyi, bitiş tarihine göre yaklaşan veya dolmuş üyelikleri bulmayı, bir üyenin üyeliklerini ve ders kayıtlarını listelemeyi, bir dersin kayıtlı öğrencilerini ve doluluğunu görmeyi, eğitmenin derslerini bulmayı, işlem geçmişini en yeniden eskiye sıralamayı, ürün adı + markasına göre arama yapmayı ve mağaza satışlarını tarihe veya üyeye göre listelemeyi hızlandırıyor.

### Hazır Rapor Görünümleri

Raporlar için 9 hazır görünüm hazırladım:

- Üye detayı: üyenin aktif veya en güncel planını ve toplam ödemesini gösteriyor.
- Aylık gelir: son 12 ayın ödeme sayısını ve toplam gelirini gösteriyor.
- En çok ödeyen üyeler: üyeleri ödeme sayısı ve toplam ödeme tutarıyla birlikte sıralıyor.
- En pahalı plan: fiyatı en yüksek planı ve kaç kişinin o planı kullandığını gösteriyor.
- Popüler dersler: dersin adını, eğitmenini, kontenjanını, kayıtlı öğrenci sayısını ve doluluk yüzdesini gösteriyor.
- Süresi yaklaşan üyelikler: önümüzdeki 15 gün içinde bitecek aktif üyelikleri ve kalan gün sayısını gösteriyor.
- Eğitmen ders yükü: her eğitmenin kaç dersi olduğunu ve bu derslere toplam kaç kayıt yapıldığını gösteriyor.
- Mağaza satış özeti: aylık satış sayısını ve toplam geliri gösteriyor.
- En çok satan supplementler: ürün başına satış sayısı, satılan adet, toplam gelir ve kalan stoğu gösteriyor.

### Hazır Komutlar

Veritabanındaki ekleme, listeleme, getirme, güncelleme ve silme işlemlerinin hepsi için hazır komutlar yazdım; toplam 65 tane var:

- Üyeler için 6 komut: ekleme, listeleme, tek kayıt getirme, güncelleme, silme ve seçim listesi.
- Üyelik planları için 6 komut.
- Eğitmenler için 6 komut.
- Dersler için 6 komut.
- Üyelikler için 6 komut.
- Ödemeler için 5 komut.
- Ders kayıtları için 5 komut.
- İşlem geçmişini listelemek için 1 komut.
- Genel bakış ekranı için 3 komut: özet bilgiler, son ödemeler ve veritabanı bağlantısının çalışıp çalışmadığını kontrol etme.
- Raporlar için 9 komut.
- Mağaza ürünleri için 6 komut: ekleme, listeleme, tek kayıt getirme, güncelleme, silme ve seçim listesi.
- Mağaza satışları için 5 komut.
- Mağaza özeti için 1 komut.

Hatalı durumlarda kullanıcıya Türkçe uyarı gösteriliyor. Örneğin ad veya soyad boş bırakılırsa, telefon zaten kayıtlıysa, üyeliği olan bir plan silinmek istenirse, dersi olan bir eğitmen silinmek istenirse, pasif bir plana kayıt yapılmak istenirse, tutar sıfır veya negatif girilirse, dolu bir derse kayıt alınmak istenirse, aynı üye aynı derse tekrar yazılmak istenirse, stok yetmiyorsa veya pasif bir ürün satılmak istenirse sistem işlemi yapmıyor ve nedenini açıkça söylüyor. Komutları istediğim zaman değiştirip kurulum betiğini tekrar çalıştırabiliyorum.

### Otomatik Çalışan İşlemler

Veritabanında kendiliğinden çalışan 6 işlem var:

- Üyeler tablosuna kayıt eklenince, güncellenince veya silinince otomatik olarak işlem geçmişine yeni bir kayıt yazılıyor. İşlemi yapan kullanıcının adı da kayda ekleniyor.
- Ödemeler tablosuna kayıt eklenince ilgili üyelik beklemedeyse kendiliğinden aktif oluyor. Ayrıca her ödeme işlemi işlem geçmişine yazılıyor.
- Bir ders silinmek istendiğinde o derse kayıtlı öğrenci varsa ders tamamen silinmiyor, pasif hale getiriliyor ve işlem geçmişine not düşülüyor. Kayıtlı öğrencisi yoksa ders gerçekten siliniyor.
- Bir mağaza satışı eklendiğinde, güncellendiğinde veya silindiğinde ilgili ürünün stoğu otomatik güncelleniyor. Stok eksiye düşecekse işlem geri alınıyor.
- Satışı bulunan bir supplement ürünü silinmek istendiğinde ürün silinmiyor, pasif hale getiriliyor. Satışı olmayan ürün gerçekten siliniyor.
- Supplement ürünlerinde ekleme, silme ve ad/marka/kategori/fiyat gibi alanların değişimi işlem geçmişine yazılıyor; yalnızca stok değişimi (satış kaynaklı) loglanmıyor.

---

## Uygulamanın Yapısı

Uygulamadaki bütün işlemler veritabanındaki hazır komutlarla yapılıyor; uygulamanın içinden doğrudan sorgu yazmıyorum. Komut adlarında yalnızca harf, rakam ve alt çizgi kullanılabiliyor; boşluk, noktalı virgül, tırnak gibi başka bir karakter gelirse işlem reddediliyor. Kullanıcının girdiği bütün bilgiler ayrı ayrı değerler olarak gönderiliyor, bu yüzden komut adı üzerinden veritabanına zarar verilmesi mümkün değil.

Bir sayfada yaptığım değişiklikten sonra diğer sayfalar da kendini yeniliyor. Örneğin ödeme girdiğimde üyelikler sayfasındaki durum da hemen güncelleniyor; mağazada satış yaptığımda genel bakıştaki mağaza geliri ve stok durumları yenileniyor.

Arayüzü kod yazarak hazırladım. Koyu arka plan, yeşil vurgu rengi, yuvarlak butonlar, istatistik kartları ve gelir grafiği kullandım. Hata olduğunda kullanıcıya İngilizce sistem mesajı yerine Türkçe açıklama gösteriliyor.

Sol menüde sırasıyla şu sayfalar var: Genel Bakış, Üyeler, Üyelik Planları, Eğitmenler, Dersler, Üyelikler, Ödemeler, Ders Kayıtları, Mağaza, Mağaza Ürünleri, Mağaza Satışları ve Raporlar. Alt köşedeki "Bağlantı Ayarları" penceresinden sunucu ve veritabanı bağlantısı değiştirilip test edilebiliyor.

---

## Kurulum ve Çalıştırma

### Gereksinimler

- Windows 10 veya Windows 11
- .NET SDK 11 (ben 11.0.101 sürümüyle geliştirdim)
- SQL Server (ben SQL Server 2025 sürümüyle çalıştım; sunucu adı localhost ve Windows kimlik doğrulaması kullanılıyor)
- sqlcmd komut satırı aracının PATH'te bulunması
- PowerShell 5.1 veya üstü

### Veritabanını kurma

Proje klasöründe PowerShell açıp şunu çalıştırın:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\deploy.ps1
```

Betik `database` klasöründeki dosyaları sırayla çalıştırır: `00_create_database.sql` → `01_tables.sql` → `02_indexes.sql` → `03_views.sql` → `04_procedures.sql` → `05_triggers.sql` → `06_seed.sql`. Sunucu adı farklıysa `-Server ".\SQLEXPRESS"` gibi bir parametre verebilirsiniz; uygulamadaki sunucu adı da "Bağlantı Ayarları" penceresinden değiştirilebilir.

### Tek dosya ile kurulum

Bütün kurulum tek bir SQL dosyasında da duruyor: **`database/FitDB_TekDosya.sql`**. Dosya yedi adımı sırayla içeriyor (veritabanı → tablolar → index'ler → view'lar → komutlar → trigger'lar → örnek veriler); SSMS'te açıp F5'e basmak ya da şu komutu çalıştırmak yeterli:

```powershell
# tek dosyayla kurulum (kurulum betiğinin tek dosya modu)
powershell -ExecutionPolicy Bypass -File scripts\deploy.ps1 -SingleFile

# veya doğrudan sqlcmd ile
sqlcmd -S localhost -E -C -b -f 65001 -i database\FitDB_TekDosya.sql
```

Tek dosya, `database` klasöründeki yedi kaynak dosyadan üretiliyor. Kaynak dosyalarda değişiklik yaptıktan sonra yeniden üretmek için:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\tek-dosya.ps1
```

Veritabanını sıfırdan kurmak isterseniz önce eski `FitDB` veritabanını silin:

```powershell
sqlcmd -S localhost -E -C -Q "IF DB_ID(N'FitDB') IS NOT NULL BEGIN ALTER DATABASE FitDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE FitDB; END"
powershell -ExecutionPolicy Bypass -File scripts\deploy.ps1
```

### Uygulamayı çalıştırma

```powershell
dotnet run --project src\Fit.App
```

İsterseniz çözümü doğrudan derleyip `src\Fit.App\bin\Debug\net11.0-windows\Fit.exe` dosyasını da çalıştırabilirsiniz:

```powershell
dotnet build Fit.slnx
```

### Hazır exe (derlemeden çalıştırma)

Depodaki **`release/Fit.exe`** dosyası uygulamanın derlenmiş hâlidir (sürüm 1.1.0, Mağaza modülü dahil). Tek dosyadır ve **.NET kurulumu gerektirmez**; gerekli her şey exe'nin içinde. Veritabanını kurduktan sonra çift tıklamanız yeterli:

```
release\Fit.exe
release\appsettings.json   (bağlantı ayarı — gerekirse düzenleyin)
release\OKUBENI.txt        (kısa kullanım notu)
```

Bu exe'yi kendiniz yeniden üretmek için:

```powershell
dotnet publish src\Fit.App\Fit.App.csproj -c Release -r win-x64 --self-contained true `
  -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true `
  -p:EnableCompressionInSingleFile=true -p:DebugType=none -o release
```

### Testleri çalıştırma

```powershell
powershell -ExecutionPolicy Bypass -File scripts\test.ps1
```

Betik `scripts\tests.sql` dosyasını çalıştırır. Testler tek bir transaction içinde yapılır ve sonunda geri alınır (ROLLBACK), böylece veritabanında kalıcı değişiklik bırakmaz. Sonuçta `SONUC: 105/105` yazısını görürsünüz. Testler şema sayılarını, CRUD komutlarını, iş kurallarını, hata mesajlarını, trigger'ları, cascade silmeyi, soft delete'i ve raporları kapsıyor.

### Ekran görüntülerini yenileme

```powershell
dotnet run --project src\Fit.App -- --screenshot docs\screenshots
```

Uygulama 14 ekranı sırayla açar ve `docs\screenshots` klasörüne PNG olarak kaydeder.

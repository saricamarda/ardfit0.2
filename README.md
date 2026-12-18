# ARDFIT — Spor Salonu Yönetim Sistemi

Bu proje, Veritabanı Yönetim Sistemleri dersi için hazırladığım spor salonu yönetim sistemidir. SQL Server üzerinde 8 tablodan oluşan bir veritabanı kurdum. Üye, üyelik planı, eğitmen, ders, üyelik, ödeme, ders kaydı ve işlem geçmişi bilgilerini burada tutuyorum. Veritabanını koyu temalı bir masaüstü uygulamasıyla yönetiyorum. Ekstra olarak bir de tanıtım sayfası hazırladım.

Windows masaüstü uygulaması · .NET 11 · SQL Server 2025 · 51 hazır komut · 7 rapor görünümü · 3 otomatik işlem · 9 arama yapısı · 78/78 test

---

## İçindekiler

- [Öne Çıkanlar](#öne-çıkanlar)
- [Ekran Görüntüleri](#ekran-görüntüleri)
- [Veritabanı Tasarımı](#veritabanı-tasarımı)
- [Uygulamanın Yapısı](#uygulamanın-yapısı)
- [Kurulum ve Çalıştırma](#kurulum-ve-çalıştırma)

---

## Öne Çıkanlar

- Spor salonu için üye, üyelik planı, eğitmen, ders, üyelik, ödeme, ders kaydı ve işlem geçmişi bilgilerini tutan 8 tablolu bir veritabanı hazırladım. Tabloları birbirine bağladım ve kayıtların doğru girilmesi için gerekli kuralları koydum.
- Ekleme, listeleme, görüntüleme, güncelleme ve silme işlemlerinin hepsini veritabanındaki hazır komutlarla yaptım. Uygulama doğrudan sorgu çalıştırmıyor.
- İş kurallarını veritabanına ekledim: aynı telefon numarası iki kez kaydedilemiyor, dolu bir derse yeni kayıt alınmıyor, aynı üye aynı derse iki kez yazılamıyor, pasif plana veya derse kayıt yapılamıyor ve tutar sıfır ya da negatif olamıyor. Hatalı işlemlerde kullanıcıya Türkçe uyarılar gösteriliyor.
- Üye bilgileri değiştiğinde işlem geçmişine otomatik kayıt ekleniyor. Bir ödeme girildiğinde bekleyen üyelik kendiliğinden aktif oluyor. Kayıtlı öğrencisi olan bir ders silinmek istendiğinde tamamen silinmiyor, pasif hale getiriliyor.
- Raporlar ekranında en çok ödeme yapan üyeler, aylık gelir, eğitmenlerin ders yoğunluğu, popüler dersler, süresi yaklaşan üyelikler ve işlem geçmişi gibi 8 farklı rapor bulunuyor.
- Masaüstü uygulamasını koyu tema ve yeşil vurgu rengiyle tasarladım. Genel bakış, 7 kayıt yönetimi sayfası, raporlar ve ayarlar ekranlarının hepsini oluşturdum.
- Projeyi denemek için 78 kontrol hazırladım. Testler tek seferde çalışıyor ve sonunda veritabanında kalıcı değişiklik bırakmıyor. Kontrollerin tamamı başarılı.
- Ekstra olarak bir tanıtım sayfası hazırladım. Sayfada dersleri filtreleyebiliyor, fiyatları toplam ve aylık olarak görebiliyor, form doldurabiliyor ve mobil menüyü kullanabiliyorsunuz.

---

## Ekran Görüntüleri

Aşağıda uygulamanın her ekranından birer görüntü var. Hepsini ben hazırladım.

### 01 — Genel Bakış
Genel bakış ekranını hazırladım. Burada üyeler, üyelikler ve gelirlerle ilgili özet bilgilerin yanında son 12 ayın gelir grafiği, süresi yaklaşan üyelikler ve son ödemeler yer alıyor.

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
Bu raporda üye, ödeme ve ders silme gibi işlemlerde otomatik olarak tutulan işlem geçmişini görebiliyorsunuz.

![Denetim Kaydı](docs/screenshots/10-rapor-denetim.png)

---

## Veritabanı Tasarımı

Veritabanını SQL Server üzerinde kurdum; sunucu adı localhost, veritabanı adı ArdFitDB. Kurulum dosyalarını veritabanı klasörüne sırayla koydum. Kurulum betiğini çalıştırdığımda bu dosyalar sırasıyla işleniyor ve veritabanı hazır hale geliyor. İstediğim zaman betiği tekrar çalıştırıp her şeyi baştan kurabiliyorum.

### Veritabanı Diyagramı

![ARDFIT Veritabanı Diyagramı](database/diagram.svg)

Diyagramı database/diagram.svg dosyasına çizdim. Üzerinde 8 tablo, aralarındaki 6 bağlantı ve hangi alanın anahtar olduğunu gösteren işaretler var.

### Tablolar Arasındaki Bağlantılar

- Üyeler ile Üyelikler birbirine bağlı. Bir üyeyi silince o üyeye ait üyelikler, ödemeler ve ders kayıtları da birlikte siliniyor.
- Üyelik planları ile üyelikler bağlı. Üyeliği bulunan bir planı silmek istediğimde sistem izin vermiyor.
- Üyelikler ile ödemeler bağlı. Bir üyeliği silince ona bağlı ödemeler de siliniyor.
- Eğitmenler ile dersler bağlı. Dersi olan bir eğitmeni silemiyorum ama pasif duruma alabiliyorum.
- Üyeler ile ders kayıtları bağlı. Bir üyeyi silince ders kayıtları da gidiyor. Aynı üyeyi aynı derse ikinci kez kaydedemiyorum.
- Dersler ile ders kayıtları bağlı. Kayıtlı öğrencisi olan bir dersi silmek istediğimde ders tamamen silinmiyor, pasif hale getiriliyor.

İşlem geçmişini tutan Denetim Kaydı tablosunu bilerek hiçbir tabloya bağlamadım. Böylece silinen kayıtların numaraları ve açıklamaları kaybolmadan kalıyor.

### Tablolar ve Örnek Veriler

- Üyeler: 14 kayıt. Ad, soyad, telefon, e-posta, doğum tarihi, cinsiyet, kayıt tarihi ve aktiflik bilgileri tutuluyor. Telefon numarası her üyede farklı olmak zorunda.
- Üyelik Planları: 4 kayıt. Aylık 1.200 TL, 3 Aylık 3.200 TL, 6 Aylık 5.800 TL ve Yıllık 9.900 TL planları var.
- Eğitmenler: 4 kayıt. Arda Tunç, Melis Doğan, Kerem Aksoy ve Sinan Bulut'un uzmanlık alanı, telefonu, maaşı, işe giriş tarihi ve aktiflik durumu var.
- Dersler: 8 kayıt. Ders adı, eğitmeni, günü, başlangıç saati, süresi, kontenjanı, yapıldığı salon ve aktiflik bilgisi var.
- Üyelikler: 14 kayıt. Hangi üyenin hangi plana sahip olduğu, başlangıç ve bitiş tarihi, durumu ve oluşturulma tarihi tutuluyor.
- Ödemeler: 19 kayıt. Hangi üyeliğe ait olduğu, tutarı, ödeme tarihi, yöntemi ve açıklaması var.
- Ders Kayıtları: 23 kayıt. Üye, ders ve kayıt tarihi tutuluyor. Aynı üye aynı derse bir kez kaydedilebiliyor.
- Denetim Kaydı: 33 kayıt. Hangi tabloda ne işlem yapıldığı, kaydın numarası, açıklaması, işlemi yapan kullanıcı ve tarihi tutuluyor.

Başlangıçta toplam 119 kayıt var; bunun 33 tanesi otomatik işlemlerin yazdığı işlem geçmişi kayıtları. Tarihleri sabit olarak hazırladım; süresi yaklaşan üyelikler ve bu ayki gelir gibi hesaplar çalıştığı günün tarihine göre kendini güncelliyor.

### Veritabanındaki Kurallar

- Her tabloda kayıtları benzersiz tutan otomatik artan bir numara var.
- Tablolar arasında 6 bağlantı var. Bunlardan 4 tanesinde üst kayıt silinince alt kayıtlar da birlikte siliniyor.
- 3 kural ile tekrar engelleniyor: aynı telefon numarası ikinci kez kaydedilemiyor, aynı plan adı iki kez kullanılamıyor ve aynı üye aynı derse ikinci kez kaydedilemiyor.
- Cinsiyet alanına yalnızca Kadın, Erkek veya Belirtilmedi yazılabiliyor.
- Plan süresi 1 ile 36 ay arasında, plan fiyatı ve eğitmen maaşı sıfır veya daha büyük olmalı.
- Ders kontenjanı 1 ile 100 arasında, ders süresi 15 ile 180 dakika arasında olmalı. Ders günü Pazartesi ile Pazar arasındaki günlerden biri olabilir.
- Üyelik bitiş tarihi başlangıç tarihinden önce olamıyor. Üyelik durumu Aktif, Beklemede, İptal veya Süresi Doldu olabilir.
- Ödeme tutarı sıfırdan büyük olmalı. Ödeme yöntemi Nakit, Kredi Kartı, Havale veya Online olabilir.
- Tarih alanlarına değer girilmezse o anki tarih otomatik yazılıyor; yeni kayıtların aktiflik bilgisi açık başlıyor; işlem geçmişine kaydı yapan kullanıcının adı otomatik ekleniyor.

### Aramayı ve Raporları Hızlandıran Yapılar

Veritabanında arama ve raporları hızlandırmak için 9 tane ek yapı kullandım. Bunlar üye adına göre arama yapmayı, aylık gelir raporunu, üyeye göre ödeme listelemeyi, bitiş tarihine göre yaklaşan veya dolmuş üyelikleri bulmayı, bir üyenin üyeliklerini ve ders kayıtlarını listelemeyi, bir dersin kayıtlı öğrencilerini ve doluluğunu görmeyi, eğitmenin derslerini bulmayı ve işlem geçmişini en yeniden eskiye sıralamayı hızlandırıyor.

### Hazır Rapor Görünümleri

Raporlar için 7 hazır görünüm hazırladım:

- Üye detayı: üyenin aktif veya en güncel planını ve toplam ödemesini gösteriyor.
- Aylık gelir: son 12 ayın ödeme sayısını ve toplam gelirini gösteriyor.
- En çok ödeyen üyeler: üyeleri ödeme sayısı ve toplam ödeme tutarıyla birlikte sıralıyor.
- En pahalı plan: fiyatı en yüksek planı ve kaç kişinin o planı kullandığını gösteriyor.
- Popüler dersler: dersin adını, eğitmenini, kontenjanını, kayıtlı öğrenci sayısını ve doluluk yüzdesini gösteriyor.
- Süresi yaklaşan üyelikler: önümüzdeki 15 gün içinde bitecek aktif üyelikleri ve kalan gün sayısını gösteriyor.
- Eğitmen ders yükü: her eğitmenin kaç dersi olduğunu ve bu derslere toplam kaç kayıt yapıldığını gösteriyor.

### Hazır Komutlar

Veritabanındaki ekleme, listeleme, getirme, güncelleme ve silme işlemlerinin hepsi için hazır komutlar yazdım; toplam 51 tane var:

- Üyeler için 6 komut: ekleme, listeleme, tek kayıt getirme, güncelleme, silme ve seçim listesi.
- Üyelik planları için 6 komut.
- Eğitmenler için 6 komut.
- Dersler için 6 komut.
- Üyelikler için 6 komut.
- Ödemeler için 5 komut.
- Ders kayıtları için 5 komut.
- İşlem geçmişini listelemek için 1 komut.
- Genel bakış ekranı için 3 komut: özet bilgiler, son ödemeler ve veritabanı bağlantısının çalışıp çalışmadığını kontrol etme.
- Raporlar için 7 komut.

Hatalı durumlarda kullanıcıya Türkçe uyarı gösteriliyor. Örneğin ad veya soyad boş bırakılırsa, telefon zaten kayıtlıysa, üyeliği olan bir plan silinmek istenirse, dersi olan bir eğitmen silinmek istenirse, pasif bir plana kayıt yapılmak istenirse, tutar sıfır veya negatif girilirse, dolu bir derse kayıt alınmak istenirse veya aynı üye aynı derse tekrar yazılmak istenirse sistem işlemi yapmıyor ve nedenini açıkça söylüyor. Komutları istediğim zaman değiştirip kurulum betiğini tekrar çalıştırabiliyorum.

### Otomatik Çalışan İşlemler

Veritabanında kendiliğinden çalışan 3 işlem var:

- Üyeler tablosuna kayıt eklenince, güncellenince veya silinince otomatik olarak işlem geçmişine yeni bir kayıt yazılıyor. İşlemi yapan kullanıcının adı da kayda ekleniyor.
- Ödemeler tablosuna kayıt eklenince ilgili üyelik beklemedeyse kendiliğinden aktif oluyor. Ayrıca her ödeme işlemi işlem geçmişine yazılıyor.
- Bir ders silinmek istendiğinde o derse kayıtlı öğrenci varsa ders tamamen silinmiyor, pasif hale getiriliyor ve işlem geçmişine not düşülüyor. Kayıtlı öğrencisi yoksa ders gerçekten siliniyor.

---

## Uygulamanın Yapısı

Uygulamadaki bütün işlemler veritabanındaki hazır komutlarla yapılıyor; uygulamanın içinden doğrudan sorgu yazmıyorum. Komut adlarında yalnızca harf, rakam ve alt çizgi kullanılabiliyor; boşluk, noktalı virgül, tırnak gibi başka bir karakter gelirse işlem reddediliyor. Kullanıcının girdiği bütün bilgiler ayrı ayrı değerler olarak gönderiliyor, bu yüzden komut adı üzerinden veritabanına zarar verilmesi mümkün değil.

Bir sayfada yaptığım değişiklikten sonra diğer sayfalar da kendini yeniliyor. Örneğin ödeme girdiğimde üyelikler sayfasındaki durum da hemen güncelleniyor.

Arayüzü kod yazarak hazırladım. Koyu arka plan, yeşil vurgu rengi, yuvarlak butonlar, istatistik kartları ve gelir grafiği kullandım. Hata olduğunda kullanıcıya İngilizce sistem mesajı yerine Türkçe açıklama gösteriliyor.

---

## Kurulum ve Çalıştırma

### Gereksinimler

- Windows 10 veya Windows 11
- .NET SDK 11 (ben 11.0.101 sürümüyle geliştirdim)
- SQL Server (ben SQL Server 2025 sürümüyle çalıştım; sunucu adı localhost ve Windows kimlik doğrulaması kullanılıyor)
- sqlcmd komut satırı aracının PATH'te bulunması
- PowerShell 5.1 veya üstü

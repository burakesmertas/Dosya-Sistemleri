# Dosya Sistemleri

## 1. Dosya Sistemi Nedir?
**Dosya sistemi (file system)**, bir dosyanın ikincil bellek (örneğin sabit disk) üzerinde nasıl saklandığını ve bilgisayarın dosyaları yönetebilmek için erişimi nasıl sağladığını kontrol eden yapıdır. İkincil belleklerin düzenlenmesi, dosyalara yer ayrılması, boş alanların izlenmesi, yerleşim ve erişimin düzenlenmesi ile güvenlik/erişim haklarının denetlenmesi dosya sisteminin temel görevleridir.

Fiziksel disklerde veriler izlere (track) ve kesimlere (sektör) bölünür; dosya sistemi ise sektörleri tek tek yerine **öbek (cluster)** adı verilen gruplar halinde yönetir. Öbek boyutu küçüldükçe veriler diske daha verimli yerleştirilir ve boş alan kaybı azalır. Dosya sisteminin başlıca görevleri; mantıksal dosya yapılarından fiziksel yapılara geçişi sağlamak, ikincil bellekleri verimli kullanmak ve dosyaların paylaşımı, korunması ve kurtarılmasına yönelik araçlar sunmaktır.

Bu çalışmada, fiziksel bölümleme gerektirmeden kontrollü deneyler yapmak amacıyla **sanal diskler** kullanılmıştır:
* **Ortam:** Windows üzerinde WSL2 (Ubuntu 26.04.1 LTS) (`~/fs_test` çalışma dizini)
* **Sanal Disk Oluşturma:** `dd` komutu ile 5 GB boyutunda `.img` sanal disk imajlarının oluşturulması
* **Biçimlendirme ve Bağlama:** `mkfs` araçlarıyla biçimlendirme ve `mount -o loop` ile sanal blok aygıtı olarak bağlama
* **Test ve Kayıt:** `run_tests.sh` betiği ile testlerin yürütülmesi ve sonuçların `test_sonuclari.log` dosyasına kaydedilmesi

---

## 2. NTFS, ext4 ve FAT32 Özellikleri ve Test Dosyalarıyla Karşılaştırma

### 2.1. Dosya Sistemlerinin Temel Özellikleri
* **FAT32:** FAT16'nın devamı olarak geliştirilmiş, kök dizinde dosya/klasör sayısı kısıtlaması bulunmayan ve büyük bölümleri destekleyen bir dosya sistemidir. Öbek boyutu FAT16'ya göre daha küçüktür ve uyumluluğu yüksektir; ancak klasik FAT yapısında tek bir dosyada **4 GiB** boyut sınırı bulunur ve gelişmiş günlükleme güvenliği yoktur.
* **NTFS:** Dosya konumlarını ana dosya tablosunun yanı sıra öbek yapıları içinde de destekleyen, büyük disk ve dosya boyutlarına uygun, kullanıcı/grup erişim izinleri, denetim (gözetleme) günlükleri, dosya/klasör sıkıştırma ve otomatik veri kurtarma özellikleri sunan dosya sistemidir. Küçük ve büyük dosyalarda güçlüdür; ancak düşük bellekli sistemlerde veya yavaş disklerde ek yükü hissedilebilir.
* **ext4:** Linux ekosisteminde geliştirilen Ext2 ve Ext3 çizgisinin devamıdır. Ext2 büyük disk bölümlerini ve kullanıcı/grup haklarını desteklerken Ext3 ile **günlükleme (journaling)** özelliği eklenerek çökme sonrası kurtarma hızlandırılmış ve performans artırılmıştır; **ext4** ise bu günlük desteğine sahip modern Linux dosya sistemidir.

### 2.2. Uygulama Adımları ve Test Dosyalarıyla Karşılaştırma
Sanal diskler üzerinde **1000 adet 1 KB küçük dosya** ve **4.2 GB boyutunda tek bir büyük dosya** kullanılarak FAT32, NTFS ve ext4 davranışları test edilmiştir.

#### Adım 1: WSL2 ve Ubuntu Ortamının Hazırlanması
WSL2 üzerinde Ubuntu dağıtımının durumu ve sürümü doğrulanarak test ortamı hazırlandı.

![Adım 1 - WSL2 ve Ubuntu Ortamı](örnek1.png)

#### Adım 2: Gerekli Paketlerin Kontrolü
Sanal disklerin biçimlendirilmesi ve süre ölçümleri için `dosfstools`, `ntfs-3g`, `e2fsprogs` ve `bc` paketlerinin kurulu ve güncel olduğu kontrol edildi.

![Adım 2 - Gerekli Paketlerin Kontrolü](örnek2.png)

#### Adım 3: Sanal Disklerin Oluşturulması ve Karşılaştırma Testleri
`run_tests.sh` betiği ile 1000 küçük dosya ve 4.2 GB büyük dosya üretildi; 5 GB'lık sanal disk imajları oluşturularak bağlandı ve üç dosya sistemi üzerinde testler çalıştırıldı.

![Adım 3 - Test Süreci ve Çıktıları](örnek3.png)

* **1000 Küçük Dosya Yazma Süresi:** **ext4** (`0.4166 sn`) en kısa süreyi elde ederken, **FAT32** (`0.6644 sn`) ve **NTFS** (`0.6760 sn`) birbirine yakın değerler verdi.
* **4.2 GB Büyük Dosya Yazma Süresi:** **FAT32**, 4 GiB dosya boyutu sınırı nedeniyle `File too large` hatasıyla **başarısız** oldu. **ext4** (`31.0748 sn`) dosyayı başarıyla yazarken, **NTFS** (`116.4497 sn`) sanal imaj/katman yapısına bağlı olarak daha uzun sürede tamamladı.

#### Adım 4: Testlerin Tamamlanması ve Sonuçların Kaydedilmesi
Test süreci tamamlandı, bağlanan sanal diskler ayrıldı ve tüm ölçüm çıktıları `test_sonuclari.log` dosyasına kaydedildi.

![Adım 4 - Log Dosyasına Kayıt](örnek4.png)

---

## 3. Dosya Sistemi Matrisi

| Kriter / Özellik | FAT32 | NTFS | ext4 |
| :--- | :--- | :--- | :--- |
| **Temel Kullanım Alanı** | Geniş uyumluluk, taşınabilir ortamlar | Windows ortamı, büyük disk ve dosya desteği | Linux sistemleri ve çekirdek tabanlı iş yükleri |
| **Günlükleme / Kurtarma** | Temel düzey; gelişmiş günlükleme yok | Var (otomatik veri kurtarma ve günlükleme) | Var (Ext3/Ext4 günlükleme ve hızlı kurtarma) |
| **Erişim Kontrolü / Güvenlik** | Sınırlı | Kullanıcı/grup izinleri, gözetleme, bellek koruması | UNIX/Linux kullanıcı ve grup izin yapısı |
| **4.2 GB Büyük Dosya Testi** | Başarısız (4 GiB sınırı / `File too large`) | Başarılı (116.4497 sn) | Başarılı (31.0748 sn) |
| **1000 Küçük Dosya (1 KB)** | 0.6644 sn | 0.6760 sn | 0.4166 sn |
| **Genel Değerlendirme** | Uyumluluğu yüksek; büyük dosyada yetersiz | Büyük dosyayı destekler; sanal diskte daha yavaş | Linux sanal disk testinde en hızlı ve kararlı | 

# Market Basket Analysis | Market Sepet Analizi

R ile çevrimiçi alışveriş sepetlerinden ürün birlikteliklerini keşfeden ve çapraz satış önerileri oluşturan veri madenciliği çalışması.

Bilecik Şeyh Edebali Üniversitesi, Yönetim Bilişim Sistemleri — Veri Madenciliği Dersi Projesi

## Veri

`veri/sepet_verisi.csv`, başlık satırı bulunmayan sepet biçiminde 7.501 işlem ve 119 farklı ürün içerir. Boş ürün alanları işleme dahil edilmez; bir sepet içinde yinelenen ürünler bir kez sayılır. Bu veri miktar, fiyat, müşteri kimliği veya işlem tarihi içermez.

| En sık sepette bulunan ürün | Sepet adedi |
| --- | ---: |
| mineral water | 1.788 |
| eggs | 1.348 |
| spaghetti | 1.306 |
| french fries | 1.282 |
| chocolate | 1.229 |

Proje raporunda kaynak Market Basket Optimisation Dataset olarak belirtilmiştir. Orijinal veri ve rapor değiştirilmemiştir.

## Yöntem

- Apriori, minimum destek %0,3, minimum güven %20 ve minimum kural uzunluğu 2.
- Aynı sonuç ürününe sahip, daha kısa bir kuraldan daha yüksek güven sağlamayan kapsayıcı kurallar `arules::is.redundant()` ile elenir.
- Kalan kurallar lift, ardından destek ve kural etiketi ile sıralanır.
- **Destek:** birlikte görülme sıklığının bütün sepetlere oranı.
- **Güven:** öncül ürünleri içeren sepetlerde sonuç ürününün görülme oranı.
- **Lift:** güvenin, sonuç ürününün bütün sepetlerdeki görülme oranına bölümü. Lift > 1, gözlenen pozitif ilişkiyi gösterir.

Birliktelik nedensellik, satın alma sırası veya promosyon etkisi anlamına gelmez. Nadir ürünler yüksek lifte sahip olabileceğinden destek ve sepet sayısı birlikte değerlendirilmelidir. Yerleşim ve çapraz satış önerileri gerçek mağaza verisiyle ayrıca test edilmelidir.

## Doğrulanan bulgular

Belirtilen eşiklerle 1.347 ham kural üretildi. Güven bazlı fazlalık elemesi sonrasında 1.225 kural kaldı. Kaynak veri üzerinden bağımsız hesaplamayla doğrulanan öne çıkan kurallar:

| Öncül → Sonuç | Destek | Güven | Lift | Sepet |
| --- | ---: | ---: | ---: | ---: |
| mineral water, whole wheat pasta → olive oil | %0,39 | %40,28 | 6,12 | 29 |
| frozen vegetables, milk, mineral water → soup | %0,31 | %27,71 | 5,48 | 23 |
| fromage blanc → honey | %0,33 | %24,51 | 5,16 | 25 |

Örneğin tam buğday makarna ve maden suyu içeren sepetlerde zeytinyağı görülme olasılığı, bu veri setindeki genel zeytinyağı oranının yaklaşık 6,12 katıdır. Ancak ilişki yalnızca 29 sepette gözlendiği için mağaza yerleşimi kararından önce daha geniş veride sınanmalıdır.

## Çalıştırma

R 4.5.2 ve aşağıdaki paketlerle doğrulanabilir bir çalışma ortamı kullanın.

```r
install.packages(c("arules", "visNetwork", "htmlwidgets"))
```

Repo kök dizininden terminalde:

```sh
Rscript kod/market_sepet_analizi_v2.R
Rscript tests/test_analysis.R
```

Farklı bir veri dosyası, çıktı konumu veya eşik için:

```sh
Rscript kod/market_sepet_analizi_v2.R veri/sepet_verisi.csv outputs 0.003 0.2
```

RStudio'da repo kök dizini çalışma dizini olarak seçildikten sonra `source("kod/market_sepet_analizi_v2.R"); run_analysis()` kullanılabilir.

## Çıktılar

| Dosya | İçerik |
| --- | --- |
| `outputs/Final_Market_Kurallari.csv` | Sıralı kurallar, destek, güven, lift ve işlem sayısı |
| `outputs/product-frequency.csv` | Ürünlerin sepet sayıları ve oranları |
| `outputs/summary.csv` | Veri boyutları, eşikler, ham ve elenmiş kural sayıları |
| `outputs/top-products.png` | En sık görülen 15 ürün |
| `outputs/rules-scatter.png` | Destek ve güven dağılımı, lift renk ölçeği |
| `outputs/rule-network.html` | En yüksek lift değerine sahip ilk 20 kuralın etkileşimli ağı |
| `outputs/session-info.txt` | Kullanılan R ve paket sürümleri |

HTML dosyasını yanında oluşan bağımlılık klasörüyle birlikte açın. Güncel analiz çıktıları [GitHub Actions](https://github.com/muhammedaliyetimcok/market-basket-analysis/actions) üzerinden indirilebilir. Test scripti her kuralın destek, güven, lift ve sepet sayısını kaynak işlem matrisinden bağımsız olarak yeniden hesaplar; veri temizleme ve dosya çıktıları da kontrol edilir.

## Proje arşivi

- `kod/market_sepet_analizi_v1.R`: orijinal deneysel script (arşiv, güncel çalışma giriş noktası değil).
- `sonuclar/Final_Market_Kurallari.csv`: ilk analizden kaydedilen tarihî çıktı; yeni çalışma bunu değiştirmez.
- `sunum/Proje_Raporu.pdf`, `sunum/Sunum_Slaytlari.pdf`: özgün ders raporu ve sunumu.

Arşiv raporundaki kural sayıları ve k-NN sonucu önceki deneylere aittir. k-NN eğitim ve değerlendirme kodu repoda bulunmadığından bu sonuç yeni analizde doğrulanmış bir performans ölçümü değildir.

## Kaynaklar

- [arules](https://cran.r-project.org/package=arules)
- [visNetwork](https://cran.r-project.org/package=visNetwork)
- [arulesViz](https://cran.r-project.org/package=arulesViz) (arşiv scriptinde)

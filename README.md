# Market Sepet Analizi (Association Rule Mining)

**Çevrimiçi satın alma verilerinde birliktelik kuralı madenciliği uygulaması ve ürün yerleştirme önerileri**

Bilecik Şeyh Edebali Üniversitesi, İktisadi ve İdari Bilimler Fakültesi, Yönetim Bilişim Sistemleri — Veri Madenciliği Dersi Projesi

## Proje Hakkında

Bu proje, bir marketin satış verileri üzerinde **Apriori algoritması** kullanılarak birliktelik kuralı (association rule) madenciliği gerçekleştirir. Amaç, müşterilerin hangi ürünleri birlikte satın alma eğiliminde olduğunu tespit ederek çapraz satış (cross-sell), ürün yerleştirme ve promosyon stratejileri için öneriler geliştirmektir.

Analiz sonucunda elde edilen kurallar destek (support), güven (confidence) ve lift değerlerine göre değerlendirilmiş; en güçlü ilişkilere sahip ürün çiftleri belirlenerek mağaza içi ürün yerleşimi için somut öneriler sunulmuştur.

## Veri Seti

- **Dosya:** `veri/sepet_verisi.csv`
- **İçerik:** 7.501 alışveriş işlemi (sepet), 119 farklı ürün
- **Format:** Her satır bir müşterinin sepetini temsil eder (basket/transaction formatı)
- **Kaynak:** Market Basket Optimisation Dataset (açık kaynaklı, veri madenciliği çalışmalarında sıkça referans alınan bir veri setidir)

En çok satılan ürünler: Maden Suyu (1788 işlem), Yumurta (1348), Spagetti (1306), Patates Kızartması (1282), Çikolata (1229).

## Yöntem

1. **Veri Hazırlama:** R'da `arules` paketi ile veri, transaction (sepet) formatına dönüştürülmüş; tekrarlar temizlenmiştir.
2. **Modelleme (Apriori Algoritması):**
   - Destek (support): 0.003 – 0.01
   - Güven (confidence): 0.10 – 0.25
   - Minimum kural uzunluğu: 2
3. **Kural Temizleme:** Gereksiz/kapsayıcı (redundant) kurallar `is.subset()` ile filtrelenmiştir.
4. **Görselleştirme:** `arulesViz` paketi ile scatter plot, grouped matrix, network graph ve parallel coordinates grafikleri üretilmiştir.

## Öne Çıkan Bulgular

| Kural | Lift |
|---|---|
| {Fromage Blanc} → {Honey} | 5.16 |
| {Light Cream} → {Chicken} | 4.84 |
| {Pasta} → {Escalope} | 4.70 |
| {Tam Buğday Makarna} → {Zeytinyağı} | 4.12 |
| {Donmuş Sebze, Çorba} → {Süt} (Güven: %50) | 3.86 |
| {Karides, Domates} → {Donmuş Sebze} | 3.75 |

Bu bulgulara dayanarak, örneğin peynir reyonunun yanına kahvaltılık bal standı veya makarna reyonunun yanına dondurulmuş deniz ürünleri/şnitzel için mini soğutucular yerleştirilmesi gibi somut mağaza içi öneriler geliştirilmiştir.

Ayrıca k-NN algoritması ile sepet içeriğine göre en popüler ürünün (Maden Suyu) satın alınıp alınmayacağı %74,42 doğrulukla tahmin edilmiştir.

## Repo Yapısı

```
market-sepet-analizi/
├── veri/
│   └── sepet_verisi.csv              # Ham işlem (transaction) verisi
├── kod/
│   ├── market_sepet_analizi_v1.R     # İlk analiz scripti
│   └── market_sepet_analizi_v2.R     # Geliştirilmiş/temizlenmiş versiyon (kural temizleme dahil)
├── sonuclar/
│   └── Final_Market_Kurallari.csv    # Apriori algoritmasından elde edilen kurallar (744 kural)
└── sunum/
    ├── Proje_Raporu.pdf              # Detaylı proje raporu
    └── Sunum_Slaytlari.pdf           # Sunum slaytları
```

## Nasıl Çalıştırılır

Gerekli R paketleri:

```r
install.packages(c("arules", "arulesViz", "RColorBrewer"))
```

`kod/market_sepet_analizi_v2.R` dosyasını çalıştırın. Script çalıştığında bir dosya seçme penceresi açılır; `veri/sepet_verisi.csv` dosyasını seçmeniz yeterlidir. Script sırasıyla:

1. Veriyi transaction formatında yükler,
2. En çok satılan ürünleri görselleştirir,
3. Apriori algoritmasıyla birliktelik kurallarını üretir,
4. Kuralları temizleyip lift değerine göre sıralar,
5. Sonuçları `Final_Market_Kurallari.csv` olarak dışa aktarır.

## Kullanılan Teknolojiler

- **R** programlama dili
- `arules` — Apriori algoritması ve transaction veri yapıları
- `arulesViz` — Kural görselleştirme (scatter plot, network graph, grouped matrix)
- `RColorBrewer` — Grafik renklendirme

## Kaynakça

- Veri Seti: Market Basket Optimisation Dataset
- R Documentation: `arules` ve `arulesViz` paketleri

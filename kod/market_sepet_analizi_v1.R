# =========================================================
# PROJE ADI: MARKET SEPET ANALIZI (ASSOCIATION RULES)
# AMAC: Urun birlikteliklerini kesfetmek ve gorsellestirmek
# =========================================================

# ---------------------------------------------------------
# 1. BOLUM: KUTUPHANELERIN YUKLENMESI
# ---------------------------------------------------------
# Mevcut paketlerin kontrolu ve yuklenmesi
if(!require(arules)) install.packages("arules")
if(!require(arulesViz)) install.packages("arulesViz")
if(!require(caret)) install.packages("caret") # Stil icin

library(arules)
library(arulesViz)
library(caret)

# ---------------------------------------------------------
# 2. BOLUM: VERI YUKLEME VE ON HAZIRLIK
# ---------------------------------------------------------
print("Lutfen 'Market_Basket_Optimisation.csv' dosyasini seciniz...")

# Veri seti sepet (transaction) formatinda okunur
sepet_verisi <- read.transactions(file.choose(), 
                                  sep = ",", 
                                  rm.duplicates = TRUE)

# Veri setinin ozeti
print("--- Veri Seti Ozeti ---")
summary(sepet_verisi)

# Eksik veri kontrolu (Temiz veri onayi icin)
print(paste("Veri setinde eksik (NA) deger var mi?:", anyNA(sepet_verisi)))

# ---------------------------------------------------------
# 3. BOLUM: TEMEL GORSELLESTIRME (EN COK SATANLAR)
# ---------------------------------------------------------
# En cok satilan 15 urunu gosteren grafik
itemFrequencyPlot(sepet_verisi, topN=15, type="absolute", 
                  main='En Cok Satilan 15 Urun', 
                  xlab="Urunler", 
                  ylab="Islem Sayisi (Frekans)",
                  col=rainbow(15))

# ---------------------------------------------------------
# 4. BOLUM: MODELLEME (APRIORI ALGORITMASI)
# ---------------------------------------------------------

# --- MODEL 1: ANA KURALLAR (Guclu ve Yaygin) ---
# Destek: %1, Guven: %20
print("--- MODEL 1 HESAPLANIYOR (Genel Kurallar) ---")
kural_modeli_1 <- apriori(sepet_verisi, 
                          parameter = list(supp = 0.01, conf = 0.20, target="rules"))

# Lift degerine gore sirala ve ilk 10 kurali goster
print("En Guclu 10 Kural (Model 1):")
inspect(sort(kural_modeli_1, by="lift")[1:10])

# --- MODEL 2: DETAYLI KURALLAR (Nis ve Ozel) ---
# Destek: %0.5, Guven: %10 (Daha fazla kural yakalar)
print("--- MODEL 2 HESAPLANIYOR (Detayli Kurallar) ---")
kural_modeli_2 <- apriori(sepet_verisi, 
                          parameter = list(supp = 0.005, conf = 0.10, target="rules"))

print(paste("Model 2 ile bulunan toplam kural sayisi:", length(kural_modeli_2)))

# ---------------------------------------------------------
# 5. BOLUM: GELISMIS GORSELLESTIRME (SUNUM ICIN OZEL)
# ---------------------------------------------------------

# GRAFIK 1: Scatter Plot (Dagilim Grafigi)
# Tum kurallarin guven ve destek dagilimini gosterir. 
# Lift degeri renk koyulugu ile ifade edilir.
plot(kural_modeli_1, method = "scatterplot", 
     measure = c("support", "confidence"), 
     shading = "lift", 
     main = "Kural Dagilimi (Scatter Plot)")

# GRAFIK 2: Grouped Matrix (Gruplandirilmis Matris) - MODEL 2 ICIN
# Cok sayida kural oldugunda urun gruplari arasindaki iliskiyi gosterir.
# Baloncuk buyuklugu = Destek, Renk kirmiziligi = Lift
plot(kural_modeli_2, method = "grouped", 
     control = list(k = 20), # En onemli 20 grubu goster
     main = "Urun Gruplari Matrisi (Grouped Matrix)")

# GRAFIK 3: Network Graph (Ag Grafigi) - EN ETKILEYICI GORSEL
# Urunlerin birbirine nasil baglandigini gosteren orumcek agi.
# Hangi urunlerin "merkez" oldugunu gosterir.
plot(head(sort(kural_modeli_1, by="lift"), 20), # En iyi 20 kurali ciz
     method = "graph", 
     engine = "htmlwidget", # Interaktif (Mouse ile tutup cekilebilir)
     main = "Urun Iliski Agi (Network Graph)")

# GRAFIK 4: Parallel Coordinates (Paralel Koordinatlar)
# Musterinin bir urunden digerine gecis yolunu gosterir.
plot(head(sort(kural_modeli_1, by="lift"), 10), 
     method="paracoord", 
     main="Urunler Arasi Akis Yolu")

# ---------------------------------------------------------
# 6. BOLUM: SONUCLARIN DISARI AKTARILMASI
# ---------------------------------------------------------
# Kurallari CSV olarak kaydet (Raporuna eklemek icin Excel'de acabilirsin)
write(kural_modeli_1, file = "market_kurallari_model1.csv", 
      sep = ",", quote = TRUE, row.names = FALSE)

print("Islem tamamlandi. Grafikler cizildi ve kurallar 'market_kurallari_model1.csv' dosyasina kaydedildi.")

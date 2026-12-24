if(!require(arules)) install.packages("arules")
if(!require(arulesViz)) install.packages("arulesViz")
if(!require(caret)) install.packages("caret")

library(arules)
library(arulesViz)
library(caret)

print("Lutfen 'Market_Basket_Optimisation.csv' dosyasini seciniz...")

sepet_verisi <- read.transactions(file.choose(),
                                  sep = ",",
                                  rm.duplicates = TRUE)

print("--- Veri Seti Ozeti ---")
summary(sepet_verisi)

print(paste("Veri setinde eksik (NA) deger var mi?:", anyNA(sepet_verisi)))

itemFrequencyPlot(sepet_verisi, topN=15, type="absolute",
                  main='En Cok Satilan 15 Urun',
                  xlab="Urunler",
                  ylab="Islem Sayisi (Frekans)",
                  col=rainbow(15))

print("--- MODEL 1 HESAPLANIYOR (Genel Kurallar) ---")
kural_modeli_1 <- apriori(sepet_verisi,
                          parameter = list(supp = 0.01, conf = 0.20, target="rules"))

print("En Guclu 10 Kural (Model 1):")
inspect(sort(kural_modeli_1, by="lift")[1:10])

print("--- MODEL 2 HESAPLANIYOR (Detayli Kurallar) ---")
kural_modeli_2 <- apriori(sepet_verisi,
                          parameter = list(supp = 0.005, conf = 0.10, target="rules"))

print(paste("Model 2 ile bulunan toplam kural sayisi:", length(kural_modeli_2)))

plot(kural_modeli_1, method = "scatterplot",
     measure = c("support", "confidence"),
     shading = "lift",
     main = "Kural Dagilimi (Scatter Plot)")

plot(kural_modeli_2, method = "grouped",
     control = list(k = 20),
     main = "Urun Gruplari Matrisi (Grouped Matrix)")

plot(head(sort(kural_modeli_1, by="lift"), 20),
     method = "graph",
     engine = "htmlwidget",
     main = "Urun Iliski Agi (Network Graph)")

plot(head(sort(kural_modeli_1, by="lift"), 10),
     method="paracoord",
     main="Urunler Arasi Akis Yolu")

write(kural_modeli_1, file = "market_kurallari_model1.csv",
      sep = ",", quote = TRUE, row.names = FALSE)

print("Islem tamamlandi. Grafikler cizildi ve kurallar 'market_kurallari_model1.csv' dosyasina kaydedildi.")

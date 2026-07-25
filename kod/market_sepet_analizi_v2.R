# Kutuphaneleri yukluyoruz
if(!require(arules)) install.packages("arules")
if(!require(arulesViz)) install.packages("arulesViz")
if(!require(RColorBrewer)) install.packages("RColorBrewer") # Renkler icin

library(arules)
library(arulesViz)
library(RColorBrewer)

# veri setini cagiriyoruz
print("Lutfen 'Market_Basket_Optimisation.csv' dosyasini seciniz...")

sepet_verisi <- read.transactions(
  file.choose(),
  format = "basket",      # Satir bazli veri oldugunu belirtiyoruz
  sep = ",", 
  rm.duplicates = TRUE,   # Ayni urunden 2 tane varsa birini siler
  quote = "",             # ONEMLI: Hata almamak icin tirnaklari yok sayar
  skip = 0
)

# Veri seti hakkinda bilgi sahibi oluyoruz
print("--- Veri Seti Ozeti ---")
summary(sepet_verisi)

# Verileri gorsellestiriyoruz
itemFrequencyPlot(sepet_verisi, 
                  topN = 15, 
                  type = "absolute", 
                  col = brewer.pal(8, "Pastel2"), # Daha profesyonel renkler
                  main = "En Cok Satilan 15 Urun", 
                  xlab = "Urunler", 
                  ylab = "Islem Sayisi")

# Modelleme asamasina giris
print("--- Kurallar Hesaplaniyor ---")

# Parametreleri duzenliyoruz
kurallar <- apriori(sepet_verisi, 
                    parameter = list(supp = 0.003, conf = 0.2, minlen = 2))

print(paste("Ham Kural Sayisi:", length(kurallar)))

# Gereksiz kurallari temizliyoruz
print("--- Gereksiz Kurallar Temizleniyor ---")

# Kurallari guvene gore siraliyoruz
kurallar_sirali <- sort(kurallar, by = "confidence", decreasing = TRUE)

# Tekrar eden alt kume kurallarini buluyoruz
subset_matrix <- is.subset(kurallar_sirali, kurallar_sirali)
subset_matrix[lower.tri(subset_matrix, diag = TRUE)] <- FALSE # NA hatasini onler
redundant <- colSums(subset_matrix) >= 1

# Temizlenmis kurallari olusturuyoruz
kurallar_temiz <- kurallar_sirali[!redundant]

print(paste("Temizlenmis Kural Sayisi:", length(kurallar_temiz)))

# Lift'e gore en guclu kurallar?? belirliyoruz
en_iyi_kurallar <- sort(kurallar_temiz, by = "lift", decreasing = TRUE)

print("--- En Guclu 10 Kural ---")
inspect(head(en_iyi_kurallar, 10))

# 7. Gorselleri daha duzenli hale getiriyoruz

# Scatter Plot
plot(kurallar_temiz, 
     method = "scatterplot", 
     measure = c("support", "confidence"), 
     shading = "lift",
     jitter = 0) # Titresimi kapattik

# Network Graph
plot(head(en_iyi_kurallar, 20), 
     method = "graph", 
     engine = "htmlwidget")

# Sonuclari kaydediyoruz
write(kurallar_temiz, 
      file = "Final_Market_Kurallari.csv", 
      sep = ",", 
      quote = TRUE, 
      row.names = FALSE)




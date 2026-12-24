source("kod/market_sepet_analizi_v2.R")
baskets <- read_baskets("veri/sepet_verisi.csv")
freq <- sort(itemFrequency(baskets, type = "absolute"), decreasing = TRUE)
stopifnot(length(baskets) == 7501L, length(freq) == 119L,
          identical(names(freq)[1:5], c("mineral water", "eggs", "spaghetti", "french fries", "chocolate")),
          all(unname(freq[1:5]) == c(1788, 1348, 1306, 1282, 1229)))

small_path <- tempfile(fileext = ".csv")
writeLines(c('milk,milk,"bread, whole",', 'milk,eggs,,', ' eggs ,bread,,',
             'milk,bread,eggs,', 'bread,,,', 'rice,,,'), small_path)
small <- read_baskets(small_path)
small_freq <- itemFrequency(small, type = "absolute")
stopifnot(length(small) == 6L, length(small_freq) == 5L,
          small_freq[["milk"]] == 3L, small_freq[["eggs"]] == 3L,
          small_freq[["bread, whole"]] == 1L, !("" %in% names(small_freq)))
unlink(small_path)

result <- mine_baskets(baskets)
rules <- result$rules
q <- quality(rules)
stopifnot(length(rules) > 0L, length(rules) <= length(result$raw),
          !any(is.redundant(rules, measure = "confidence")),
          all(q$support >= 0.003 - 1e-10), all(q$confidence >= 0.2 - 1e-10),
          all(is.finite(q$lift)), all(q$lift > 0),
          all(diff(q$lift) <= 1e-10),
          all(abs(q$count / length(baskets) - q$support) < 1e-10),
          !anyDuplicated(labels(rules)))

matrix <- as(baskets, "matrix")
lhs_matrix <- as(lhs(rules), "matrix")
rhs_matrix <- as(rhs(rules), "matrix")
for (i in seq_len(length(rules))) {
  left_items <- colnames(lhs_matrix)[lhs_matrix[i, ]]
  right_items <- colnames(rhs_matrix)[rhs_matrix[i, ]]
  stopifnot(length(left_items) >= 1L, length(right_items) == 1L,
            !length(intersect(left_items, right_items)))
  has_left <- rowSums(matrix[, left_items, drop = FALSE]) == length(left_items)
  has_right <- rowSums(matrix[, right_items, drop = FALSE]) == length(right_items)
  count <- sum(has_left & has_right)
  support <- count / nrow(matrix)
  confidence <- count / sum(has_left)
  lift <- confidence / mean(has_right)
  stopifnot(count == q$count[i], abs(support - q$support[i]) < 1e-10,
            abs(mean(has_left) - q$coverage[i]) < 1e-10,
            abs(confidence - q$confidence[i]) < 1e-10, abs(lift - q$lift[i]) < 1e-10)
}

csv <- read.csv("outputs/Final_Market_Kurallari.csv", check.names = FALSE)
summary <- read.csv("outputs/summary.csv")
products <- read.csv("outputs/product-frequency.csv")
stopifnot(nrow(csv) == length(rules), identical(csv$rules, labels(rules)),
          all(abs(csv$lift - q$lift) < 1e-10),
          summary$baskets == 7501L, summary$products == 119L,
          summary$raw_rules == length(result$raw), summary$retained_rules == length(rules),
          products$product[1] == "mineral water", products$baskets[1] == 1788L)
files <- file.path("outputs", c("top-products.png", "rules-scatter.png", "rule-network.html",
                               "session-info.txt"))
stopifnot(all(file.exists(files)), all(file.info(files)$size > 0))
stopifnot(length(mine_baskets(small, support = 1)$rules) == 0L)
cat(sprintf("Validated %d rules against all %d baskets, CSV exports and visualizations.\n",
            length(rules), nrow(matrix)))

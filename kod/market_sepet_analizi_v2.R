library(arules)

read_baskets <- function(path) {
  if (!file.exists(path)) stop("Basket file not found: ", path)
  fields <- count.fields(path, sep = ",", quote = '"', comment.char = "")
  if (!length(fields) || anyNA(fields) || max(fields) < 1L) {
    stop("Expected a non-empty basket CSV without a header.")
  }
  data <- read.table(
    path, header = FALSE, sep = ",", quote = '"', comment.char = "",
    fill = TRUE, col.names = paste0("item", seq_len(max(fields))),
    colClasses = "character", na.strings = "", check.names = FALSE
  )
  baskets <- lapply(seq_len(nrow(data)), function(i) {
    items <- trimws(unlist(data[i, ], use.names = FALSE))
    unique(items[!is.na(items) & nzchar(items)])
  })
  if (!length(baskets) || any(lengths(baskets) == 0L)) {
    stop("Every non-blank row must contain at least one product.")
  }
  as(baskets, "transactions")
}

mine_baskets <- function(baskets, support = 0.003, confidence = 0.2) {
  if (length(support) != 1L || is.na(support) || !is.finite(support) ||
      support <= 0 || support > 1 ||
      length(confidence) != 1L || is.na(confidence) || !is.finite(confidence) ||
      confidence <= 0 || confidence > 1) {
    stop("Support and confidence must be numbers between 0 (exclusive) and 1.")
  }
  raw <- apriori(
    baskets,
    parameter = list(supp = support, conf = confidence, minlen = 2L, target = "rules"),
    control = list(verbose = FALSE)
  )
  rules <- raw
  if (length(raw)) {
    rules <- raw[!is.redundant(raw, measure = "confidence")]
    q <- quality(rules)
    rules <- rules[order(-q$lift, -q$support, labels(rules))]
  }
  list(raw = raw, rules = rules)
}

rules_table <- function(rules) {
  if (!length(rules)) {
    return(data.frame(rules = character(), support = numeric(), confidence = numeric(),
                      coverage = numeric(), lift = numeric(), count = integer()))
  }
  as(rules, "data.frame")
}

write_png <- function(path, draw) {
  png(path, width = 1400, height = 900, res = 130)
  on.exit(dev.off(), add = TRUE)
  draw()
}

write_charts <- function(frequency, rules, outdir) {
  top <- head(frequency, 15L)
  write_png(file.path(outdir, "top-products.png"), function() {
    par(mar = c(5, 12, 4, 2))
    barplot(rev(top), horiz = TRUE, las = 1, col = "#277D82", border = NA,
            main = "En çok sepette bulunan ürünler", xlab = "Sepet sayısı")
  })

  write_png(file.path(outdir, "rules-scatter.png"), function() {
    q <- quality(rules)
    if (!length(rules)) {
      plot.new()
      title("Eşikleri karşılayan kural bulunamadı")
      return(invisible(NULL))
    }
    palette <- colorRampPalette(c("#B6D8D7", "#1C5978"))(100L)
    color_index <- if (diff(range(q$lift)) == 0) {
      rep(50L, nrow(q))
    } else {
      1L + floor(99 * (q$lift - min(q$lift)) / diff(range(q$lift)))
    }
    plot(q$support, q$confidence, pch = 19, col = palette[color_index],
         main = "Birliktelik kurallarının dağılımı", xlab = "Destek", ylab = "Güven")
    legend("bottomright", legend = c("Düşük lift", "Yüksek lift"),
           pch = 19, col = palette[c(1, 100)], bty = "n")
  })

  graph_path <- file.path(outdir, "rule-network.html")
  if (!length(rules)) {
    writeLines("<!doctype html><meta charset='utf-8'><title>Rule network</title><p>No rules meet the thresholds.</p>", graph_path)
  } else {
    top_rules <- head(rules, 20L)
    left <- as(lhs(top_rules), "matrix")
    right <- as(rhs(top_rules), "matrix")
    q <- quality(top_rules)
    products <- union(colnames(left)[colSums(left) > 0],
                      colnames(right)[colSums(right) > 0])
    product_ids <- setNames(paste0("product-", seq_along(products)), products)
    rule_ids <- paste0("rule-", seq_len(length(top_rules)))
    nodes <- rbind(
      data.frame(id = unname(product_ids), label = products, group = "Product",
                 title = products),
      data.frame(id = rule_ids, label = paste("Rule", seq_along(rule_ids)), group = "Rule",
                 title = sprintf("%s | Support: %.4f | Confidence: %.3f | Lift: %.2f",
                                 labels(top_rules), q$support, q$confidence, q$lift))
    )
    edges <- do.call(rbind, lapply(seq_along(rule_ids), function(i) {
      antecedent <- unname(product_ids[colnames(left)[left[i, ]]])
      consequent <- unname(product_ids[colnames(right)[right[i, ]]])
      data.frame(from = c(antecedent, rep(rule_ids[i], length(consequent))),
                 to = c(rep(rule_ids[i], length(antecedent)), consequent),
                 arrows = "to")
    }))
    nodes$title <- htmltools::htmlEscape(nodes$title, attribute = FALSE)
    widget <- visNetwork::visNetwork(nodes, edges, height = "720px")
    widget <- visNetwork::visGroups(widget, groupname = "Product", color = "#B6D8D7")
    widget <- visNetwork::visGroups(widget, groupname = "Rule", color = "#1C5978",
                                    font = list(color = "white"))
    widget <- visNetwork::visOptions(widget, highlightNearest = TRUE, nodesIdSelection = TRUE)
    widget <- visNetwork::visLayout(widget, randomSeed = 42)
    htmlwidgets::saveWidget(widget, graph_path, selfcontained = FALSE)
  }
}

run_analysis <- function(path = "veri/sepet_verisi.csv", outdir = "outputs",
                         support = 0.003, confidence = 0.2) {
  baskets <- read_baskets(path)
  frequency <- sort(itemFrequency(baskets, type = "absolute"), decreasing = TRUE)
  result <- mine_baskets(baskets, support, confidence)
  dir.create(outdir, recursive = TRUE, showWarnings = FALSE)
  write.csv(
    data.frame(product = names(frequency), baskets = unname(frequency),
               proportion = unname(frequency) / length(baskets)),
    file.path(outdir, "product-frequency.csv"), row.names = FALSE
  )
  write.csv(rules_table(result$rules), file.path(outdir, "Final_Market_Kurallari.csv"),
            row.names = FALSE)
  write.csv(
    data.frame(baskets = length(baskets), products = length(frequency),
               min_support = support, min_confidence = confidence,
               raw_rules = length(result$raw), retained_rules = length(result$rules)),
    file.path(outdir, "summary.csv"), row.names = FALSE
  )
  write_charts(frequency, result$rules, outdir)
  capture.output(sessionInfo(), file = file.path(outdir, "session-info.txt"))
  cat(sprintf("Baskets: %d | Products: %d | Rules: %d -> %d\n",
              length(baskets), length(frequency), length(result$raw), length(result$rules)))
  if (length(result$rules)) inspect(head(result$rules, 10L))
  invisible(result)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) > 4L) {
    stop("Usage: Rscript kod/market_sepet_analizi_v2.R [basket.csv] [outdir] [support] [confidence]")
  }
  run_analysis(
    path = if (length(args) >= 1L) args[[1L]] else "veri/sepet_verisi.csv",
    outdir = if (length(args) >= 2L) args[[2L]] else "outputs",
    support = if (length(args) >= 3L) as.numeric(args[[3L]]) else 0.003,
    confidence = if (length(args) >= 4L) as.numeric(args[[4L]]) else 0.2
  )
}

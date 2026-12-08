# ============================================================
# Übung 3: Datenvisualisierung mit ggplot2 — Musterlösung
# Tobias Jansen
# ============================================================


# ---- Setup ----

library(tidyverse)

airbnb <- read_csv('data/airbnb_europe.csv')
head(airbnb)


# ---- Aufgabe 1: Das Grundgerüst ----

# (a) Streudiagramm dist vs. price (Rohdaten)
ggplot(airbnb, aes(x = dist, y = price)) +
  geom_point()

# Extremwerte (Listings mit Preisen >5.000 EUR) stauchen die y-Achse;
# die Masse der Punkte klebt am unteren Rand. Die Verteilung ist stark
# rechtsschief — ein typisches Motiv für die Log-Transformation.

# (b) Gleiches Diagramm mit log(price)
ggplot(airbnb, aes(x = dist, y = log(price))) +
  geom_point()

# log(price) macht die rechtsschiefe Verteilung sichtbar. Die Punktwolke
# füllt die y-Achse aus, und eine schwach negative Beziehung zwischen
# Distanz und Preis wird erkennbar.

# (c) Overplotting mit alpha = 0.2 entschärfen
ggplot(airbnb, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.2)

# alpha = 0.2 macht jeden Punkt zu 80 % transparent. Bereiche mit vielen
# überlappenden Beobachtungen werden dunkler — die Dichtestruktur wird
# sichtbar.


# ---- Aufgabe 2: Aesthetics ----

# (a) Farbe nach room_type, innerhalb von aes()
ggplot(airbnb, aes(x = dist, y = log(price), color = room_type)) +
  geom_point(alpha = 0.3)

# Entire home/apt-Listings liegen tendenziell oben, Shared rooms unten.
# Die Farbe macht aus einer eindimensionalen Punktwolke eine dreidim.
# Information.

# (b) Konstante Farbe AUSSERHALB von aes()
ggplot(airbnb, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.3, color = "steelblue")

# Innerhalb von aes() erwartet ggplot2 eine Variable: color = room_type
# wird als Variable interpretiert. Außerhalb von aes() ist color = "..."
# eine konstante Eigenschaft. color = room_type OHNE aes() führt zu
# einer Fehlermeldung, weil room_type kein Farbname ist.

# (c) Berlin-Teilstichprobe, gefärbt nach host_is_superhost
airbnb %>%
  filter(city == "Berlin") %>%
  ggplot(aes(x = dist, y = log(price), color = host_is_superhost)) +
  geom_point(alpha = 0.4)

# %>% führt den gefilterten Datensatz in ggplot() — ab dort wird mit +
# weitergebaut. Superhost-Listings liegen im Mittel etwas höher,
# der Distanz-Gradient bleibt aber sichtbar.


# ---- Aufgabe 3: Verteilungen ----

# (a) Histogramm von price (Rohwert)
ggplot(airbnb, aes(x = price)) +
  geom_histogram(bins = 50)

# Stark rechtsschief: Masse <300 EUR, lange dünne Spitzen weit nach rechts.
# Praktisch nicht interpretierbar ohne Log-Skala.

# (b) Histogramm von log(price)
ggplot(airbnb, aes(x = log(price))) +
  geom_histogram(bins = 50)

# Nahezu glockenförmig — typisches Verhalten log-normal verteilter Preise.
# Diese Form motiviert die Verwendung von log(price) als abhängige Variable
# in späteren Regressionen.

# (c) Boxplot von price nach city mit log-Skala
ggplot(airbnb, aes(x = city, y = price)) +
  geom_boxplot() +
  scale_y_log10()

# scale_y_log10() skaliert die Achse, OHNE die Werte zu transformieren.
# Vorteil gegenüber log(y): die Achsenbeschriftung bleibt in EUR.
# Amsterdam und Paris haben die höchsten Mediane; Athen und Budapest die
# niedrigsten. Die Streuung (Boxhöhe) variiert ebenfalls deutlich.


# ---- Aufgabe 4: Facetten ----

# (a) Streudiagramm facettiert nach city
ggplot(airbnb, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.2) +
  facet_wrap(~ city)

# Jede Stadt bekommt ein eigenes Panel mit identischen Achsen — Trends
# werden direkt vergleichbar.

# (b) Mit linearer Regressionsgerade pro Stadt
ggplot(airbnb, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.2) +
  geom_smooth(method = "lm") +
  facet_wrap(~ city)

# In Paris, London und Amsterdam ist die negative Steigung am stärksten —
# Distanz zum Zentrum hat dort den größten Preiseffekt. In kleineren
# Städten (Athen, Budapest) ist der Effekt schwächer.


# ---- Aufgabe 5: Beschriftung, Themes, Speichern ----

# (a) Publikationsreife Version des facettierten Streudiagramms
plot_final <- ggplot(airbnb, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.2) +
  geom_smooth(method = "lm", color = "firebrick") +
  facet_wrap(~ city) +
  labs(
    title    = "Distanz zum Stadtzentrum und Airbnb-Preis",
    subtitle = "Lineare Anpassung pro Stadt, 10 europäische Städte",
    x        = "Distanz zum Stadtzentrum (km)",
    y        = "log(Preis pro Nacht in EUR)",
    caption  = "Quelle: Kaggle — Gyódi & Nawaro (2021)"
  ) +
  theme_minimal()

plot_final

# (b) Verzeichnis sicherstellen und Grafik speichern
if (!dir.exists("plots")) dir.create("plots")
ggsave("plots/airbnb_dist_price.png", plot_final,
       width = 8, height = 5, dpi = 300)

# ggsave() speichert standardmäßig die zuletzt gezeichnete Grafik;
# durch Übergabe von plot_final ist das Verhalten explizit.


# ---- Aufgabe 6: Angewandter Block — Beispiel-Lösungspfad ----
#
# Diese Lösung dient als Referenz für die Bewertung: ein plausibles
# KI-Output und die zugehörige Kritik samt korrigierter Version.
#
# (i) Beispielhafter Original-KI-Code:
library(tidyverse)

airbnb <- read_csv("data/airbnb_europe.csv")

airbnb_clean <- airbnb %>%
  filter(price > 0, !is.na(price), !is.na(dist), !is.na(city)) %>%
  mutate(log_price = log(price))

city_labels <- airbnb_clean %>%
  group_by(city) %>%
  summarise(
    x = quantile(dist, 0.92),
    y = median(log_price),
    .groups = "drop"
  )

ggplot(airbnb_clean, aes(x = dist, y = log_price)) +
  geom_point(
    aes(color = city),
    alpha = 0.08,
    size = 0.4,
    shape = 16
  ) +
  geom_smooth(
    aes(color = city),
    method  = "loess",
    span    = 0.6,
    se      = TRUE,
    linewidth = 0.8,
    alpha   = 0.15
  ) +
  facet_wrap(
    ~ city,
    ncol   = 5,
    scales = "free_x"
  ) +
  scale_color_manual(
    values = c(
      "#E63946", "#457B9D", "#2A9D8F", "#E9C46A", "#F4A261",
      "#264653", "#6A4C93", "#1982C4", "#8AC926", "#FF595E"
    )
  ) +
  scale_y_continuous(
    name   = expression(log(Preis~pro~Nacht~"[EUR]")),
    breaks = log(c(20, 50, 100, 200, 500, 1000)),
    labels = function(x) paste0("€", round(exp(x)))
  ) +
  scale_x_continuous(
    name   = "Distanz zum Stadtzentrum [km]",
    expand = expansion(mult = c(0.02, 0.08))
  ) +
  labs(
    title    = "Preisstruktur europäischer Airbnb-Inserate nach Stadtlage",
    subtitle = "LOESS-Glättung mit 95%-Konfidenzband | log-skalierte Preisachse",
    caption  = paste0(
      "Datenquelle: Airbnb Europe Dataset (N\u00a0=\u00a0",
      scales::comma(nrow(airbnb_clean), big.mark = "."),
      " Inserate, 10 Städte).\n",
      "Eigene Darstellung. Preis in EUR pro Nacht."
    )
  ) +
  theme_minimal(base_size = 11, base_family = "sans") +
  theme(
    # Strip (Facetten-Titel)
    strip.text         = element_text(face = "bold", size = 9.5, margin = margin(b = 4)),
    strip.background   = element_rect(fill = "#F0F0F0", color = NA),
    
    # Achsen
    axis.title         = element_text(size = 9.5, color = "grey20"),
    axis.text          = element_text(size = 8,   color = "grey35"),
    axis.ticks         = element_line(color = "grey70", linewidth = 0.3),
    
    # Gitter
    panel.grid.major   = element_line(color = "grey88", linewidth = 0.35),
    panel.grid.minor   = element_blank(),
    panel.spacing      = unit(0.9, "lines"),
    
    # Titel / Untertitel / Caption
    plot.title         = element_text(face = "bold", size = 13, margin = margin(b = 4)),
    plot.subtitle      = element_text(size = 9.5, color = "grey40", margin = margin(b = 10)),
    plot.caption       = element_text(size = 7.5, color = "grey50", hjust = 0,
                                      margin = margin(t = 10)),
    plot.margin        = margin(12, 14, 10, 12),
    plot.background    = element_rect(fill = "white", color = NA),
    
    # Legende ausblenden (Info steckt in Facetten)
    legend.position    = "none"
  )

ggsave(
  filename = "airbnb_dist_logprice.pdf",
  width    = 14,
  height   = 7,
  units    = "in",
  device   = cairo_pdf
)

ggsave(
  filename = "airbnb_dist_logprice.png",
  width    = 14,
  height   = 7,
  units    = "in",
  dpi      = 300
)

# (ii) Annotation entlang der Rubrik:
#   (1) Funktionalität:    Läuft, aber gibt Warnungen wegen NAs und
#                          fehlender method-Angabe bei geom_smooth().
#   (2) Fehlende Werte:    Kein drop_na, kein na.rm — Warnungen, aber
#                          keine sichtbare Behandlung.
#   (3) Achsen & Einheiten:Keine Achsenbeschriftungen, keine Einheiten,
#                          keine Log-Skala. Rohpreis dominiert visuell.
#   (4) Theme:             Default theme_grey() — nicht publikationsreif.
#   (5) Tidyverse:         library(ggplot2) statt library(tidyverse);
#                          ggtitle() statt labs(); kein %>%.
#
# (iii) Korrigierte Version:

airbnb %>%
  drop_na(price, dist) %>%
  ggplot(aes(x = dist, y = log(price), color = city)) +
  geom_point(alpha = 0.2) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(
    title    = "Distanz zum Stadtzentrum und Airbnb-Preis",
    subtitle = "Lineare Anpassung pro Stadt",
    x        = "Distanz zum Stadtzentrum (km)",
    y        = "log(Preis pro Nacht in EUR)",
    color    = "Stadt",
    caption  = "Quelle: Kaggle — Gyódi & Nawaro (2021)"
  ) +
  theme_minimal()

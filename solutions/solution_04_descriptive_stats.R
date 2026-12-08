# ============================================================
# Lösung 4: Deskriptive Statistik und Explorative Datenanalyse
# ============================================================

library(tidyverse)
library(corrplot)
library(modelsummary)

airbnb <- read_csv("data/airbnb_europe.csv")


# ---- Aufgabe 1: Erster Überblick ----

# (a) Gesamtüberblick
summary(airbnb)
# guest_satisfaction hat NAs; price hat den größten Wertebereich (ca. 10–18545 EUR)

# (b) Dimensionen und Datentypen
glimpse(airbnb)
# 51707 Zeilen, 19 Spalten; city und room_type sind <chr>

# (c) Listings pro Stadt
airbnb %>%
  count(city, sort = TRUE)
# London und Paris haben die meisten, Lisbon/Athens die wenigsten Listings


# ---- Aufgabe 2: Lagemaße und Streuung manuell berechnen ----

# (a) Kennzahlen für price
airbnb %>%
  summarise(
    mean_price   = mean(price, na.rm = TRUE),
    median_price = median(price, na.rm = TRUE),
    sd_price     = sd(price, na.rm = TRUE),
    iqr_price    = IQR(price, na.rm = TRUE)
  )
# Mittelwert ist deutlich größer als Median: typisches Zeichen für Rechtsschief.
# Wenige sehr teure Listings ziehen den Mittelwert nach oben.

# (b) Kennzahlen für log(price)
airbnb %>%
  summarise(
    mean_log   = mean(log(price), na.rm = TRUE),
    median_log = median(log(price), na.rm = TRUE),
    sd_log     = sd(log(price), na.rm = TRUE),
    iqr_log    = IQR(log(price), na.rm = TRUE)
  )
# Nach Log-Transformation liegen Mittelwert und Median sehr nah beieinander:
# die Verteilung ist jetzt annähernd symmetrisch.

# (c) Perzentile
quantile(airbnb$price, probs = c(0.25, 0.5, 0.75, 0.90, 0.95), na.rm = TRUE)
# Das 95. Perzentil liegt weit über dem 75. Perzentil: starker Ausreißer-Effekt
# im oberen Schwanz der Verteilung.


# ---- Aufgabe 3: Gruppenvergleiche ----

# (a) Nach Stadt
airbnb %>%
  group_by(city) %>%
  summarise(
    mean_price   = mean(price, na.rm = TRUE),
    median_price = median(price, na.rm = TRUE),
    sd_price     = sd(price, na.rm = TRUE),
    n            = n(),
    .groups      = "drop"
  ) %>%
  arrange(desc(median_price))

# (b) Nach Zimmertyp
airbnb %>%
  group_by(room_type) %>%
  summarise(
    mean_price   = mean(price, na.rm = TRUE),
    median_price = median(price, na.rm = TRUE),
    n            = n(),
    .groups      = "drop"
  )
# Entire home/apt ist im Median ca. 2x so teuer wie Private room.
# Shared room ist marginal günstiger als Private room.

# (c) Nach Stadt und Zimmertyp
airbnb %>%
  filter(room_type != "Shared room") %>%
  group_by(city, room_type) %>%
  summarise(
    mean_price   = mean(price, na.rm = TRUE),
    median_price = median(price, na.rm = TRUE),
    .groups      = "drop"
  ) %>%
  arrange(desc(median_price))


# ---- Aufgabe 4: Schiefe und Log-Transformation ----

# (a) Mittelwert vs. Median
mean(airbnb$price, na.rm = TRUE)
median(airbnb$price, na.rm = TRUE)
# Mittelwert liegt klar über dem Median → rechtschiefe Verteilung

# (b) Anteil über dem Mittelwert
mean(airbnb$price > mean(airbnb$price, na.rm = TRUE), na.rm = TRUE)
# ca. 37% der Listings liegen über dem Mittelwert.
# Bei symmetrischer Verteilung wären es 50%; der Rest liegt darunter.
# Wenige sehr teure Ausreißer verschieben den Mittelwert nach oben.

# (c) Log-Transformation
airbnb %>%
  mutate(log_price = log(price)) %>%
  summarise(
    mean_log   = mean(log_price, na.rm = TRUE),
    median_log = median(log_price, na.rm = TRUE)
  )
# Mittelwert und Median von log(price) liegen sehr nah beieinander
# (Differenz < 0.1 log-Einheiten statt ~50 EUR bei den Rohdaten).

# (d) Begründung für log(price) in der Regression
# Rechtsschiefe abhängige Variablen verletzen die OLS-Annahme homoskedastischer
# und annähernd normalverteilter Residuen. log(price) ist annähernd symmetrisch,
# was zu besser spezifizierten Modellen und valideren Standardfehlern führt.
# Zusätzlich lässt sich der Koeffizient eines Regressors als prozentuale
# Preisänderung interpretieren (semi-log-Modell), was inhaltlich intuitiver ist.


# ---- Aufgabe 5: Korrelationsmatrix ----

# (a) Korrelationsmatrix berechnen
cor_matrix <- airbnb %>%
  select(price, dist, metro_dist, guest_satisfaction,
         cleanliness_rating, bedrooms, person_capacity) %>%
  cor(use = "complete.obs")

# (b) Gerundete Matrix ausgeben
round(cor_matrix, 2)
# bedrooms und person_capacity korrelieren am stärksten positiv mit price.
# dist korreliert negativ mit price: zentralere Lagen sind teurer.

# (c) Grafische Darstellung
corrplot(cor_matrix,
         method      = "color",
         type        = "lower",
         addCoef.col = "black",
         tl.col      = "black",
         tl.srt      = 45)
# Auffällig: bedrooms und person_capacity sind sehr stark miteinander korreliert.
# Das ist ein klassisches Multikollinearitätsproblem, das in Übung 7 behandelt wird.

# (d) Bonus: Spearman-Korrelation
cor_spearman <- airbnb %>%
  select(price, dist, metro_dist, guest_satisfaction,
         cleanliness_rating, bedrooms, person_capacity) %>%
  cor(use = "complete.obs", method = "spearman")

round(cor_spearman, 2)
# Die Rangfolge ändert sich kaum. Spearman ist robuster gegenüber Ausreißern,
# was bei einem stark rechtsschiefen price relevant ist.


# ---- Aufgabe 6: Angewandter Block — Korrigierte Table 1 ----

# Musterlösung mit modelsummary::datasummary()
# Die KI-Evaluation (Abschnitte i und ii) ist individuell und nicht vorgegeben.

airbnb %>%
  filter(room_type != "Shared room") %>%
  mutate(
    log_price = log(price),
    room_type = factor(room_type)
  ) %>%
  select(
    price, log_price, dist, metro_dist,
    guest_satisfaction, cleanliness_rating,
    bedrooms, person_capacity, room_type
  ) %>%
  datasummary(
    price + log_price + dist + metro_dist +
      guest_satisfaction + cleanliness_rating +
      bedrooms + person_capacity ~
      room_type * (Mean + SD + Median),
    data  = .,
    title = "Tabelle 1: Deskriptive Statistiken nach Zimmertyp",
    notes = "Quelle: Airbnb Europe Dataset (Kaggle, Gyódi & Nawaro 2021)."
  )

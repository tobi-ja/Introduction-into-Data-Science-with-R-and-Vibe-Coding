# ============================================================
# Übung 4: Deskriptive Statistik und Explorative Datenanalyse
# Datum: 01.06.2026
# ============================================================
#
# In den letzten Übungen habt ihr gelernt, Daten zu transformieren (Übung 2)
# und zu visualisieren (Übung 3). In dieser Übung lernt ihr, Daten numerisch
# zu beschreiben: Lagemaße, Streuungsmaße, Gruppenvergleiche und Korrelationen.
# Am Ende nutzt ihr ein KI-Tool, um eine Tabelle zu erstellen — und bewertet
# das Ergebnis kritisch.
#
# ============================================================


# Einmalig installieren, falls noch nicht vorhanden:
install.packages("corrplot")
install.packages("modelsummary")

library(tidyverse)
library(corrplot)

airbnb <- read_csv("data/airbnb_europe.csv")


# ---- Aufgabe 1: Erster Überblick ----

# Bevor wir einzelne Kennzahlen berechnen, verschaffen wir uns einen
# Gesamtüberblick. R stellt dafür mehrere nützliche Funktionen bereit:
#
#   summary(datensatz)         — Minimum, Maximum, Median, Mittelwert,
#                                Quartile und Anzahl NAs für alle Spalten
#   n_distinct(vektor)         — Anzahl eindeutiger Werte in einem Vektor
#   count(datensatz, spalte)   — Häufigkeitstabelle (wie viele Zeilen pro Wert?)

# (a) Wendet summary() auf den gesamten Datensatz an
#     Welche Variable hat den größten Wertebereich?

# (a) Gesamtüberblick
summary(airbnb)


# (b) Zählt mit count(), wie viele Listings es pro Stadt gibt.
#     Nutzt sort = TRUE, um absteigend zu sortieren.
#     Welche Stadt hat die meisten, welche die wenigsten Einträge?

# (b) Listings pro Stadt
airbnb %>%
  count(city, sort = TRUE)

airbnb %>%
  count(city, sort = F) %>% 
  arrange(desc(n))
# London und Rom haben die meisten, Amsterdam die wenigsten Listings


# ---- Aufgabe 2: Lagemaße und Streuung manuell berechnen ----

# Für eine einzelne Variable berechnen wir:
#   mean(x, na.rm = TRUE)             — arithmetischer Mittelwert
#   median(x, na.rm = TRUE)           — Zentralwert (50. Perzentil)
#   sd(x, na.rm = TRUE)               — Standardabweichung
#   IQR(x, na.rm = TRUE)              — Interquartilsabstand (Q3 − Q1)
#   quantile(x, probs = c(....))       — beliebige Perzentile
#
# Mit summarise() können mehrere Kennzahlen gleichzeitig berechnet werden:
#   airbnb %>%
#     summarise(
#       mittelwert = mean(price, na.rm = TRUE),
#       median     = median(price, na.rm = TRUE)
#     )

# (a) Berechnet in einem einzigen summarise()-Aufruf für price:
#       mean_price   = Mittelwert
#       median_price = Median
#       sd_price     = Standardabweichung
#       iqr_price    = Interquartilsabstand
#     Vergleicht Mittelwert und Median. Was sagt euch der Unterschied?
Lage_Streuung <- airbnb %>%
  summarise(
    Mittelwert   = mean(price, na.rm = TRUE),
    Median = median(price, na.rm = TRUE),
    Standardabweichung     = sd(price, na.rm = TRUE),
    Interquartilsabstand    = IQR(price, na.rm = TRUE)
  )

Lage_Streuung
# (b) Berechnet dieselben vier Kennzahlen für log(price).
#     Tipp: schreibt mean(log(price), na.rm = TRUE) direkt in summarise().
#     Wie verändern sich Mittelwert und Median nach der Log-Transformation?
Lage_Streuung_log <- airbnb %>%
  summarise(
    Mittelwert_log   = mean(log(price), na.rm = TRUE),
    Median_log = median(log(price), na.rm = TRUE),
    Standardabweichung_log     = sd(log(price), na.rm = TRUE),
    Interquartilsabstand_log    = IQR(log(price), na.rm = TRUE)
  )


# (c) Berechnet mit quantile() die Perzentile 25%, 50%, 75%, 90% und 95%
#     für price. Nutzt probs = c(0.25, 0.5, 0.75, 0.90, 0.95).
#     Was kostet ein Listing im 95. Perzentil — also die 5% teuersten Listings?
quantile(airbnb$price, probs = c(0.25, 0.5, 0.75, 0.90, 0.95), na.rm = TRUE)

quantile(airbnb$price, probs = 0.73, na.rm = TRUE)


# ---- Aufgabe 3: Gruppenvergleiche ----

# group_by() + summarise() ermöglicht es, Kennzahlen für jede Gruppe
# separat zu berechnen. Das ist das Grundwerkzeug jeder deskriptiven Analyse.
#
#   airbnb %>%
#     group_by(city) %>%
#     summarise(
#       mean_price = mean(price, na.rm = TRUE),
#       n          = n(),
#       .groups    = "drop"
#     ) %>%
#     arrange(desc(mean_price))
#
# Wichtig: .groups = "drop" am Ende verhindert unerwartete Gruppeneffekte
# in nachfolgenden Operationen.

# (a) Gruppiert nach city und berechnet für jede Stadt:
#       mean_price   = Mittelwert von price
#       median_price = Median von price
#       sd_price     = Standardabweichung von price
#       n            = Anzahl der Listings
#     Sortiert absteigend nach median_price.
#     Welche Stadt ist am teuersten, welche am günstigsten?

# (a) Nach Stadt
airbnb %>%
  group_by(city) %>%
  summarise(
    mean_price   = mean(price, na.rm = TRUE),
    median_price = median(price, na.rm = TRUE),
    sd_price     = sd(price, na.rm = TRUE),
    Anzahl            = n(),
    .groups      = "drop"
  ) %>%
  arrange(desc(median_price))



# (b) Gruppiert nach room_type und berechnet mean_price, median_price und n.
#     Wie groß ist der Preisunterschied zwischen "Entire home/apt"
#     und "Private room"? Vergleicht sowohl Mittelwert als auch Median.
# (b) Nach Zimmertyp
airbnb %>%
  group_by(room_type) %>%
  summarise(
    mean_price   = mean(price, na.rm = TRUE),
    median_price = median(price, na.rm = TRUE),
    Anzahl            = n(),
    .groups      = "drop"
  ) %>%
  arrange(desc(mean_price))

# Entire home/apt ist im Median ca. 1.5x so teuer wie Private room.
# Shared room ist marginal günstiger als Private room.




# (c) Gruppiert nach city UND room_type gleichzeitig.
#     Filtert zuerst auf room_type != "Shared room" (zu wenige Beobachtungen).
#     Berechnet mean_price und median_price. Nutzt .groups = "drop".
#     Welche Stadt–Zimmertyp-Kombination hat den höchsten mittleren Preis?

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

# Eine Verteilung heißt rechtsschief (positiv schief), wenn:
#   — der Mittelwert größer ist als der Median
#   — ein langer "Schweif" nach rechts existiert (wenige sehr hohe Werte)
#   — mehr als die Hälfte der Beobachtungen UNTER dem Mittelwert liegen
#
# Die Log-Transformation zieht die Verteilung zusammen und reduziert den
# Einfluss extremer Ausreißer. In der Regressionsanalyse (Übung 6–7)
# verwenden wir deshalb log(price) als abhängige Variable.

# (a) Gebt mean(airbnb$price) und median(airbnb$price) aus (zwei getrennte Zeilen).
#     Welcher Wert ist größer? Was bedeutet das für die Verteilung von price?

# (a) Mittelwert vs. Median
mean(airbnb$price, na.rm = TRUE)

airbnb %>% 
  summarise(
    Mean_price = mean(price, na.rm = TRUE)
)
median(airbnb$price, na.rm = TRUE)
# Mittelwert liegt klar über dem Median → rechtschiefe Verteilung


# (b) Berechnet, welcher Anteil der Listings ÜBER dem Mittelwert liegt.
#     Nutzt die folgende Formel:
#       mean(airbnb$price > mean(airbnb$price, na.rm = TRUE), na.rm = TRUE)
#     Bei einer symmetrischen Verteilung wären das 50%.
#     Was beobachtet ihr? Wie erklärt ihr den Unterschied?

# (b) Anteil über dem Mittelwert
mean(airbnb$price > mean(airbnb$price, na.rm = TRUE), na.rm = TRUE)
# ca. 31% der Listings liegen über dem Mittelwert.
# Bei symmetrischer Verteilung wären es 50%; der Rest liegt darunter.
# Wenige sehr teure Ausreißer verschieben den Mittelwert nach oben.




# (c) Erstellt mit mutate() eine neue Variable log_price = log(price).
#     Berechnet in einem summarise():
#       mean_log   = mean(log_price, na.rm = TRUE)
#       median_log = median(log_price, na.rm = TRUE)
#     Weist das Ergebnis NICHT zurück zu airbnb — die Kette gibt den Output direkt aus.
#     Liegen Mittelwert und Median jetzt näher beieinander als bei price?

# (c) Log-Transformation
airbnb %>%
  mutate(log_price = log(price)) %>%
  summarise(
    mean_log   = mean(log_price, na.rm = TRUE),
    mean = mean(price, na.rm = TRUE),
    median_log = median(log_price, na.rm = TRUE),
    median = median(price, na.rm = TRUE)
  )


# ---- Aufgabe 5: Korrelationsmatrix ----

# Eine Korrelationsmatrix zeigt, wie stark je zwei Variablen linear zusammenhängen.
# Der Korrelationskoeffizient r liegt immer zwischen -1 und +1:
#   r =  1  — perfekter positiver Zusammenhang
#   r =  0  — kein linearer Zusammenhang
#   r = -1  — perfekter negativer Zusammenhang
#
# Faustregel:
#   |r| < 0.3  — schwache Korrelation
#   |r| < 0.6  — moderate Korrelation
#   |r| >= 0.6 — starke Korrelation
#
# Syntax:
#   cor_matrix <- datensatz %>%
#     select(var1, var2, var3) %>%
#     cor(use = "complete.obs")       # use = "complete.obs" ignoriert Zeilen mit NAs
#
#   round(cor_matrix, 2)              # auf 2 Dezimalstellen runden
#
#   corrplot(cor_matrix,
#            method      = "color",   # farbige Kacheln
#            type        = "lower",   # nur unteres Dreieck
#            addCoef.col = "black",   # Zahlenwerte einblenden
#            tl.col      = "black",   # Achsenbeschriftung schwarz
#            tl.srt      = 45)        # Beschriftung schräg

# (a) Wählt mit select() die folgenden numerischen Variablen aus:
#       price, dist, metro_dist, guest_satisfaction,
#       cleanliness_rating, bedrooms, person_capacity
#     Berechnet die Pearson-Korrelationsmatrix mit cor(..., use = "complete.obs").
#     Weist das Ergebnis der Variable cor_matrix zu.
summary(airbnb)

cor_matrix <- airbnb %>% 
  select(price, dist, metro_dist, guest_satisfaction, cleanliness_rating, bedrooms, person_capacity) %>%
  cor(use = "complete.obs")


# (b) Gebt round(cor_matrix, 2) aus.
#     Welche Variable korreliert am stärksten mit price (positiv oder negativ)?
#     Überrascht euch das Ergebnis?

round(cor_matrix, 2)

# (c) Erstellt die grafische Korrelationsmatrix mit corrplot() (Syntax siehe oben).
#     Beschreibt eine auffällige Korrelation (außer der mit price), die ihr seht.
corrplot(cor_matrix,
                     method      = "color",   # farbige Kacheln
                     type        = "lower",   # nur unteres Dreieck
                     addCoef.col = "black",   # Zahlenwerte einblenden
                     tl.col      = "black",   # Achsenbeschriftung schwarz
                     tl.srt      = 45)        # Beschriftung schräg


# (d) Bonus (optional): Wiederholt (a) mit Spearman-Korrelation.
#     Ändert dazu cor(..., method = "spearman").
#     Ändert sich die Rangfolge der Zusammenhänge mit price?



# ---- Aufgabe 6: Angewandter Block — KI-gestützte Table 1 ----

# Ihr habt die Daten jetzt manuell beschrieben. In dieser Aufgabe übernimmt
# ein KI-Tool die Arbeit — und ihr bewertet das Ergebnis kritisch.
#
# "Table 1" ist in wissenschaftlichen Arbeiten die Standardtabelle,
# die deskriptive Statistiken für die wichtigsten Variablen zeigt,
# meist stratifiziert nach einer Gruppierungsvariable.
#
# Ablauf:
#   1. Öffnet ein KI-Tool eurer Wahl (ChatGPT, Claude, Copilot, ...).
#   2. Sendet den folgenden Prompt (ihr dürft ihn anpassen).
#   3. Kopiert den Original-Code der KI UNVERÄNDERT als Kommentarblock
#      in Abschnitt (i) dieses Skripts.
#   4. Bewertet den Code entlang der Rubrik in Abschnitt (ii).
#   5. Schreibt eine korrigierte, lauffähige Version in Abschnitt (iii).
#
# ---- Prompt-Vorlage (kopieren und an KI senden) ----
# Ich arbeite mit dem Datensatz airbnb_europe.csv (~51.700 Airbnb-
# Listings, 10 europäische Städte). Die relevanten Spalten sind:
# price (EUR pro Nacht), dist (km zum Stadtzentrum), metro_dist
# (km zur nächsten Metro-Station), guest_satisfaction (Bewertung),
# cleanliness_rating (Sauberkeit), bedrooms (Anzahl Schlafzimmer),
# person_capacity (max. Gäste), room_type (3 Kategorien: "Entire
# home/apt", "Private room", "Shared room").
#
# Erstelle mit dem R-Paket modelsummary (Funktion datasummary) oder
# gtsummary eine "Table 1" für eine Bachelorarbeit. Die Tabelle soll:
#   - die Variablen price, dist, metro_dist, guest_satisfaction,
#     cleanliness_rating, bedrooms und person_capacity enthalten
#   - nach room_type stratifiziert sein (Spalte pro Zimmertyp)
#   - Mittelwert +/- Standardabweichung oder Median [IQR] zeigen
#   - keine rohen R-Ausgaben enthalten (also formatiert, nicht print())
#   - Tidyverse-Konventionen folgen: %>% statt |>, snake_case
#
# Bitte gib mir nur den R-Code zurück, der direkt ausgeführt werden kann.
# ------------------------------------------------------------------
#
# Bewertungsrubrik (5 Punkte — bewertet jeden Punkt mit ja / nein / teilweise
# und schreibt eine kurze Begründung):
#
#   (1) Funktionalität:     Läuft der Code beim ersten Versuch ohne Fehler?
#   (2) Richtige Variablen: Sind die richtigen Variablen enthalten und
#                           keine unsinnigen (z. B. lat, lng, is_weekend)?
#   (3) Statistiken:        Zeigt die Tabelle sinnvolle Maße (Mittelwert ± SD
#                           oder Median [IQR])? Fehlen wichtige Kennzahlen?
#   (4) Formatierung:       Ist die Tabelle publikationsreif — keine rohen
#                           R-Ausgaben, sinnvolle Spaltenüberschriften,
#                           kein p-Wert in einer rein deskriptiven Tabelle?
#   (5) Tidyverse:          Werden %>% (nicht |>), snake_case und
#                           tidyverse-Funktionen verwendet?


library(tidyverse)
library(modelsummary)

# --- Daten laden -----------------------------------------------------------
df <- read_csv("data/airbnb_europe.csv") %>%
  mutate(
    room_type = factor(
      room_type,
      levels = c("Entire home/apt", "Private room", "Shared room")
    )
  )

# --- Hilfsfunktionen für Mean ± SD und Median [IQR] -----------------------
mean_sd_fmt <- function(x) {
  sprintf("%.1f (%.1f)", mean(x, na.rm = TRUE), sd(x, na.rm = TRUE))
}

median_iqr_fmt <- function(x) {
  q <- quantile(x, probs = c(0.25, 0.75), na.rm = TRUE)
  sprintf("%.1f [%.1f, %.1f]", median(x, na.rm = TRUE), q[1], q[2])
}

# --- Table 1 via datasummary -----------------------------------------------
table1 <- datasummary(
  (`Price (EUR/night)`         = price)               +
    (`Distance to centre (km)`  = dist)               +
    (`Distance to metro (km)`   = metro_dist)         +
    (`Guest satisfaction`       = guest_satisfaction) +
    (`Cleanliness rating`       = cleanliness_rating) +
    (`Bedrooms`                 = bedrooms)           +
    (`Person capacity`          = person_capacity)    ~
    room_type * (
      (`Mean (SD)`   = mean_sd_fmt) +
        (`Median [IQR]` = median_iqr_fmt)
    ),
  data    = df,
  output  = "gt",
  title   = "Table 1: Descriptive Statistics by Room Type",
  notes   = "Mean (SD) and Median [IQR] reported. Source: Airbnb Europe dataset."
)

table1

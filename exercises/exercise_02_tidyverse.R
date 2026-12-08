# ============================================================
# Übung 2: Datenrahmen und die Tidyverse-Grammatik
# Datum:04.05.2026
# ============================================================
#
# In Übung 1 habt ihr fertigen Code gelesen, annotiert und modifiziert.
#
# In dieser Übung gibt es keine KI-Unterstützung. Ziel ist es,
# die fünf wichtigsten dplyr-Verben so sicher zu beherrschen,
# dass ihr KI-generierten Code später beurteilen könnt.
#
# Schreibt jede Aufgabe als eine einzige %>%-Kette oder %>%-Kette (shortcut shift+strg+m oder für mac shift+command+m).
# ============================================================


# ---- Setup ----

library(tidyverse)

airbnb <- read_csv("data/airbnb_europe.csv")
head(airbnb, n=10)


# ---- Aufgabe 1: filter() und select() ----

# filter() wählt Zeilen aus, die eine Bedingung erfüllen.
# select() wählt Spalten aus.
#
# Syntax:
#   datensatz %>% filter(variable == "Wert")
#   datensatz %>% filter(zahl > 100)
#   datensatz %>% filter(bedingung_a & bedingung_b)   # UND
#   datensatz %>% filter(bedingung_a | bedingung_b)   # ODER
#   datensatz %>% select(spalte1, spalte2)

# (a) Filtert auf alle Listings in Barcelona.
#     Wählt die Spalten city, room_type, price, dist, guest_satisfaction aus.
#     Wie viele Listings gibt es in Barcelona?



# (b) Filtert auf Listings, die GLEICHZEITIG folgende Bedingungen erfüllen:
#       - room_type == "Entire home/apt"
#       - dist < 2  (weniger als 2 km vom Stadtzentrum)
#     Wählt city, room_type, price und dist aus.



# (c) Filtert auf Listings, bei denen ENTWEDER price < 50 ODER bedrooms == 0 gilt.
#     Wählt city, room_type, price und bedrooms aus.
#     Achtung: | im filter() ist der logische ODER-Operator, nicht der Pipe-Operator %>%



# ---- Aufgabe 2: mutate() ----

# mutate() erstellt neue Spalten aus bestehenden Variablen.
#
# Syntax:
#   datensatz %>%
#     mutate(
#       neue_spalte = ausdruck,
#       log_preis   = log(preis),
#       ist_gross   = bedrooms > 3
#     )

# Erstellt in einer einzigen mutate()-Kette drei neue Variablen:
#   log_price    = log(price)            — Log-Transformation des Preises
#   price_per_km = price / dist          — Preis pro km Entfernung vom Zentrum
#   is_central   = dist < 1              — TRUE wenn Listing innerhalb von 1 km
#
# Zeigt das Ergebnis mit select(city, price, log_price, price_per_km, is_central)
# und head(10) am Ende der Kette an.
# Weist das Ergebnis NICHT zurück zu airbnb — die Kette gibt den Output direkt aus.



# ---- Aufgabe 3: group_by() und summarise() ----

# group_by() + summarise() ist das Arbeitspferd der deskriptiven Analyse.
# group_by() teilt den Datensatz gedanklich in Gruppen auf.
# summarise() berechnet eine Kennzahl pro Gruppe.
#
# Syntax:
#   datensatz %>%
#     group_by(gruppe) %>%
#     summarise(
#       mittelwert = mean(variable, na.rm = TRUE),
#       n          = n()
#     )

# (a) Berechnet für jede Stadt:
#       mean_price   = Mittelwert von price
#       median_price = Median von price
#       n            = Anzahl der Listings
#     Sortiert absteigend nach mean_price. Vergesst na.rm = TRUE nicht.
#     Unterscheidet sich das Ranking nach Mittelwert und Median?



# (b) Gruppiert nach city UND room_type gleichzeitig.
#     Berechnet die Anzahl der Listings (n()) pro Gruppe.
#     Sortiert nach city, innerhalb der Stadt nach n absteigend.
#     Tipp: fügt .groups = "drop" als letztes Argument in summarise() ein.



# ---- Aufgabe 4: arrange() ----

# arrange() sortiert alle Zeilen. Standard: aufsteigend. desc() = absteigend.
#
# Syntax:
#   datensatz %>% arrange(spalte)           # aufsteigend
#   datensatz %>% arrange(desc(spalte))     # absteigend

# (a) Sortiert den Datensatz absteigend nach price.
#     Wählt city, room_type, price, bedrooms und dist aus.
#     Zeigt die 10 teuersten Listings mit head(10).



# (b) Berechnet den mittleren Preis pro Stadt (group_by + summarise)
#     und sortiert das Ergebnis von teuer nach günstig.



# ---- Aufgabe 5: Fehlende Werte ----

# Fehlende Werte heißen in R: NA (Not Available).
# mean() gibt NA zurück, sobald auch nur ein Wert fehlt — außer ihr nutzt na.rm = TRUE.
#
# Syntax:
#   datensatz %>% summarise(across(everything(), ~sum(is.na(.))))  # NAs zählen
#   mean(variable, na.rm = TRUE)                                  # NAs ignorieren
#   datensatz %>% drop_na(spalte)                                  # Zeilen entfernen

# (a) Zählt für jede Spalte, wie viele fehlende Werte vorhanden sind.
#     Nutzt summarise(across(everything(), ~sum(is.na(.)))).



# (b) Berechnet in einem summarise() zwei Versionen:
#       ohne_narm = mean(guest_satisfaction)            — ohne na.rm
#       mit_narm  = mean(guest_satisfaction, na.rm = TRUE)
#     Was passiert im ersten Fall, wenn fehlende Werte vorhanden sind?



# (c) Entfernt mit drop_na(guest_satisfaction) alle Zeilen mit fehlendem guest_satisfaction.
#     Berechnet danach den mittleren guest_satisfaction-Wert pro Stadt.
#     Sortiert absteigend.



# ---- Aufgabe 6: Integrierte Analyse ----

# Schreibt eine einzige %>%-Kette, die folgende Schritte in genau dieser Reihenfolge ausführt:
#
#   1. Filtert auf Wochentags-Listings (is_weekend == FALSE)
#   2. Erstellt log_price = log(price)
#   3. Gruppiert nach city und room_type
#   4. Berechnet mean_log_price = mean(log_price, na.rm = TRUE) und n = n()
#      Fügt .groups = "drop" hinzu
#   5. Filtert auf Gruppen mit mindestens 50 Listings (n >= 50)
#   6. Sortiert absteigend nach mean_log_price
#
# Welche Kombination aus Stadt und Zimmertyp hat den höchsten mittleren log(price)?

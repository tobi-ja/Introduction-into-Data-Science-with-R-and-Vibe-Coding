# ============================================================
# Übung 2: Datenrahmen und die Tidyverse-Grammatik — Musterlösung
# Tobias Jansen
# ============================================================


# ---- Setup ----

library(tidyverse)

airbnb <- read_csv("data/airbnb_europe.csv")
glimpse(airbnb)


# ---- Aufgabe 1: filter() und select() ----

# (a) Barcelona, relevante Spalten
airbnb %>%
  filter(city == "Barcelona") %>%
  select(city, room_type, price, dist, guest_satisfaction)

# (b) Gesamtwohnungen innerhalb von 2 km (UND-Verknüpfung)
airbnb %>%
  filter(room_type == "Entire home/apt", dist < 2) %>%
  select(city, room_type, price, dist)

# (c) Günstige Listings oder Listings ohne Schlafzimmer (ODER-Verknüpfung)
airbnb %>%
  filter(price < 50 | bedrooms == 0) %>%
  select(city, room_type, price, bedrooms) %>%
  arrange(price)


# ---- Aufgabe 2: mutate() ----

airbnb %>%
  mutate(
    log_price    = log(price),
    price_per_km = price / dist,
    is_central   = dist < 1
  ) %>%
  select(city, price, log_price, price_per_km, is_central) %>%
  head(10)

# log_price staucht die rechtsschiefe Preisverteilung zusammen.
# is_central ist ein logischer Dummy (TRUE/FALSE); in Regressionen zählen TRUE = 1, FALSE = 0.


# ---- Aufgabe 3: group_by() und summarise() ----

# (a) Mittlere und Medianpreise nach Stadt
airbnb %>%
  group_by(city) %>%
  summarise(
    mean_price   = mean(price, na.rm = TRUE),
    median_price = median(price, na.rm = TRUE),
    n            = n()
  ) %>%
  arrange(desc(mean_price))

# Der Mittelwert liegt in jeder Stadt deutlich über dem Median:
# Ausreißer (sehr teure Listings) ziehen den Durchschnitt nach oben.

# (b) Anzahl Listings nach Stadt × Zimmertyp
airbnb %>%
  group_by(city, room_type) %>%
  summarise(n = n(), .groups = "drop") %>%
  arrange(city, desc(n))

# .groups = "drop" hebt alle Gruppierungen nach summarise() auf.
# Ohne dieses Argument bliebe city als aktive Gruppe bestehen.


# ---- Aufgabe 4: arrange() ----

# (a) Die 10 teuersten Listings
airbnb %>%
  arrange(desc(price)) %>%
  select(city, room_type, price, bedrooms, dist) %>%
  head(10)

# (b) Städteranking nach Durchschnittspreis
airbnb %>%
  group_by(city) %>%
  summarise(mean_price = mean(price, na.rm = TRUE)) %>%
  arrange(desc(mean_price))


# ---- Aufgabe 5: Fehlende Werte ----

# (a) NAs pro Spalte zählen
airbnb %>%
  summarise(across(everything(), ~sum(is.na(.))))

# across(everything(), ~sum(is.na(.))) wendet sum(is.na(.)) auf alle Spalten an.
# ~ kennzeichnet eine anonyme Funktion; . steht für die jeweilige Spalte.

# (b) Auswirkung von na.rm
airbnb %>%
  summarise(
    ohne_narm = mean(guest_satisfaction),
    mit_narm  = mean(guest_satisfaction, na.rm = TRUE)
  )

# Sind NAs vorhanden, gibt mean() ohne na.rm = TRUE den Wert NA zurück.
# na.rm = TRUE ignoriert fehlende Werte vor der Berechnung.

# (c) drop_na() vor einer gruppierten Analyse
airbnb %>%
  drop_na(guest_satisfaction) %>%
  group_by(city) %>%
  summarise(mean_satisfaction = mean(guest_satisfaction)) %>%
  arrange(desc(mean_satisfaction))

# drop_na() entfernt Zeilen mit NA in der angegebenen Spalte aus dem Datenstrom.
# Im Gegensatz zu na.rm = TRUE betrifft das die gesamte Zeile, nicht nur eine Berechnung.


# ---- Aufgabe 6: Integrierte Analyse ----

airbnb %>%
  filter(is_weekend == FALSE) %>%
  mutate(log_price = log(price)) %>%
  group_by(city, room_type) %>%
  summarise(
    mean_log_price = mean(log_price, na.rm = TRUE),
    n              = n(),
    .groups        = "drop"
  ) %>%
  filter(n >= 50) %>%
  arrange(desc(mean_log_price))

# "Entire home/apt" in London und Amsterdam erzielt die höchsten mittleren Log-Preise
# an Wochentagen. Der Filter n >= 50 schließt Gruppen mit zu wenig Beobachtungen aus.

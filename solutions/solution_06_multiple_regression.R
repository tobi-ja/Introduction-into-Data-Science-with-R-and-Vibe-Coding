# ============================================================
# Lösung 6: Multiple Regression
# Datum: 15.06.2026
# ============================================================

# install.packages("modelsummary")
# install.packages("car")

library(tidyverse)
library(modelsummary)
library(car)

airbnb <- read_csv("data/airbnb_europe.csv")


# ============================================================
# ---- Aufgabe 1: Schrittweiser Modellaufbau ----
# ============================================================

# (a) Vier Modelle schätzen
modell1 <- lm(log(price) ~ dist,                                  data = airbnb)
modell2 <- lm(log(price) ~ dist + room_type,                      data = airbnb)
modell3 <- lm(log(price) ~ dist + room_type + bedrooms,           data = airbnb)
modell4 <- lm(log(price) ~ dist + room_type + bedrooms + city,    data = airbnb)

# (b) Modellvergleich nebeneinander
modelsummary(
  list(
    "M1: dist"              = modell1,
    "M2: + room_type"       = modell2,
    "M3: + bedrooms"        = modell3,
    "M4: + city"            = modell4
  ),
  stars   = TRUE,
  gof_map = c("nobs", "r.squared", "adj.r.squared")
)


# ============================================================
# ---- Aufgabe 2: Dummy-Variablen interpretieren ----
# ============================================================

# (a) Referenzkategorien bestimmen
levels(factor(airbnb$room_type))
# → erste Kategorie alphabetisch: "Entire home/apt"

levels(factor(airbnb$city))
# → erste Kategorie alphabetisch: "Amsterdam"

# (b) Koeffizient für "Private room" in Modell 4
summary(modell4)


# ============================================================
# ---- Aufgabe 3: Was passiert mit dem dist-Koeffizienten? ----
# ============================================================

# (a) dist-Koeffizienten ablesen (bereits sichtbar in der Tabelle oben)
coef(modell1)["dist"]
coef(modell2)["dist"]
coef(modell3)["dist"]
coef(modell4)["dist"]


# ============================================================
# ---- Aufgabe 4: Interaktion — ist der Distanz-Effekt überall gleich? ----
# ============================================================

# (a) Auf Berlin und Paris filtern
df_sub <- airbnb %>% filter(city %in% c("Berlin", "Paris"))

# (b) Interaktionsmodell schätzen
modell_int <- lm(log(price) ~ dist * city, data = df_sub)
summary(modell_int)

# (c) Visualisierung mit je einer Regressionsgeraden pro Stadt
ggplot(df_sub, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.15) +
  geom_smooth(method = "lm", color = "steelblue", se = TRUE) +
  facet_wrap(~ city) +
  labs(
    x     = "Entfernung zum Stadtzentrum (km)",
    y     = "log(Preis in EUR)",
    title = "Distanz-Effekt im Städtevergleich: Berlin vs. Paris"
  ) +
  theme_minimal()


# ============================================================
# ---- Aufgabe 5: Multikollinearität — VIF ----
# ============================================================

# (a) Modell mit bedrooms UND person_capacity
modell_vif <- lm(log(price) ~ dist + room_type + bedrooms + person_capacity + city,
                 data = airbnb)

# (b) VIF berechnen
vif(modell_vif)


# ============================================================
# ---- Aufgabe 6: Angewandter Block — Musterlösung (KI-korrigierte Version) ----
# ============================================================
#
# Referenzlösung für die in Aufgabe 6 geforderte KI-Aufgabe.
# Häufige KI-Fehler in dieser Aufgabe:
#   - dist + city statt dist * city für den Interaktionsterm
#   - Fehlende oder falsche Interpretation des dist-Koeffizientenwandels
#   - Verwechslung von lm(price ~ ...) und lm(log(price) ~ ...)

# Modelle M1–M4 (wie Aufgabe 1, bereits oben geschätzt)
modelsummary(
  list(
    "M1: dist"           = modell1,
    "M2: + room_type"    = modell2,
    "M3: + bedrooms"     = modell3,
    "M4: + city"         = modell4
  ),
  stars   = TRUE,
  gof_map = c("nobs", "r.squared", "adj.r.squared")
)

# Kommentar zum Koeffizientenwandel (typischer KI-Fehler: zu vage):
# FALSCH (zu allgemein): "Der Koeffizient ändert sich, weil mehr Variablen hinzukommen."
# RICHTIG: city und dist sind korreliert. Städte unterscheiden sich in ihrem
# Preisniveau (Paris > Berlin) UND in ihrer räumlichen Ausdehnung
# (Amsterdam kompakt, London weitläufig). Ohne city misst dist einen gemischten
# Effekt aus Entfernung + Stadtunterschieden → OVB.

# Interaktionsmodell Berlin vs. Paris
df_sub <- airbnb %>% filter(city %in% c("Berlin", "Paris"))

modell_int_ref <- lm(log(price) ~ dist * city, data = df_sub)
summary(modell_int_ref)

# Visualisierung
ggplot(df_sub, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.15) +
  geom_smooth(method = "lm", color = "steelblue") +
  facet_wrap(~ city) +
  labs(
    x     = "Entfernung zum Stadtzentrum (km)",
    y     = "log(Preis in EUR)",
    title = "Interaktion dist × city: Berlin vs. Paris"
  ) +
  theme_minimal()

# Interpretation des Interaktionskoeffizienten:
# dist:cityParis = Differenz der Steigungen (Paris - Berlin)
# Negativ → Preisabfall mit Entfernung ist in Paris steeper als in Berlin
# → Zentrale Lage hat in Paris einen größeren Preisaufschlag
coef(modell_int_ref)["dist:cityParis"]

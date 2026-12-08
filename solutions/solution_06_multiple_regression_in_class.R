# ============================================================
# Übung 6: Multiple Regression
# Datum: 15.06.2026
# ============================================================
#
# In Übung 5 habt ihr mit einem einfachen Modell gearbeitet:
#   lm(log(price) ~ dist)
#
# Jetzt erweitern wir dieses Modell schrittweise: mehr Variablen,
# Dummy-Variablen, Interaktionsterme und ein Test auf Multikollinearität.
#
# Lernziele:
#   - Mehrere Modelle nebeneinander schätzen und vergleichen
#   - Dummy-Variablen und Referenzkategorien verstehen
#   - Beobachten, wie sich Koeffizienten durch neue Variablen verändern
#   - Interaktionsterme spezifizieren und interpretieren
#   - Multikollinearität mit dem VIF erkennen
#
# ============================================================


# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("modelsummary")
install.packages("car")

library(tidyverse)
library(modelsummary)
library(car)

airbnb <- read_csv("data/airbnb_europe.csv")


# ============================================================
# ---- Aufgabe 1: Schrittweiser Modellaufbau ----
# ============================================================
#
# Wir bauen das Modell aus Übung 5 schrittweise aus, indem wir
# eine Variable nach der anderen hinzufügen.
#
# In R lässt sich eine weitere erklärende Variable einfach mit +
# in die Formel aufnehmen:
#   lm(log(price) ~ dist + room_type, data = airbnb)
#
# Mit modelsummary() können mehrere Modelle als benannte Liste
# übersichtlich nebeneinander dargestellt werden:
#   modelsummary(list("Modell 1" = m1, "Modell 2" = m2), stars = TRUE)


# (a) Schätzt die folgenden vier Modelle und speichert sie als
#     modell1, modell2, modell3 und modell4:
#
#       Modell 1: log(price) ~ dist
#       Modell 2: log(price) ~ dist + room_type
#       Modell 3: log(price) ~ dist + room_type + bedrooms
#       Modell 4: log(price) ~ dist + room_type + bedrooms + city

modell1 <- lm(log(price) ~ dist, data = airbnb)
modell2 <- lm(log(price) ~ dist + room_type, data = airbnb)
modell3 <- lm(log(price) ~ dist + room_type + bedrooms, data = airbnb)
modell4 <- lm(log(price) ~ dist + room_type + bedrooms + city, data = airbnb)

# (b) Stellt alle vier Modelle mit modelsummary() nebeneinander dar.
#     Nutzt gof_map = c("nobs", "r.squared", "adj.r.squared"),
#     um nur die wichtigsten Gütemaße anzuzeigen.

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
#
# Wenn eine kategoriale Variable (z. B. room_type) in lm() aufgenommen
# wird, erstellt R automatisch Dummy-Variablen. Eine Kategorie wird
# dabei als Referenzkategorie ausgelassen, ihr Effekt steckt im Intercept.
#
# Die übrigen Koeffizienten geben den Unterschied zur Referenzkategorie an.
#
# Die alphabetisch erste Kategorie wird standardmäßig als Referenz gewählt.
# Welche das ist, sieht man mit levels() auf eine factor-Variable:
   levels(factor(airbnb$room_type))


# (a) Bestimmt die Referenzkategorie für room_type und für city.
#     Nutzt levels(factor(...)) auf die jeweilige Spalte.
levels(factor(airbnb$room_type))
levels(factor(airbnb$city))

# (b) Schaut euch in summary(modell4) den Koeffizienten für
#     "room_typePrivate room" an.

summary(modell4)


# ============================================================
# ---- Aufgabe 3: Was passiert mit dem dist-Koeffizienten? ----
# ============================================================
#
# Der Koeffizient für dist misst, wie stark Entfernung den Preis
# beeinflusst, aber nur, wenn alle anderen Variablen im Modell konstant
# gehalten werden ("unter Kontrolle von ...").
#
# Wenn eine wichtige Variable fehlt, kann ihr Effekt fälschlicherweise
# auf dist "abgefärbt" werden. Das nennt man ausgelassene Variablenverzerrung
# (omitted variable bias).


# (a) Vergleicht den Koeffizienten für dist in den vier Modellen.
#     Die modelsummary()-Tabelle aus Aufgabe 1 zeigt ihn bereits an.







# ============================================================
# ---- Aufgabe 4: Interaktion — ist der Distanz-Effekt überall gleich? ----
# ============================================================
#
# Ein Interaktionsterm fragt: Ist der Effekt von Variable A auf y
# derselbe für alle Gruppen in Variable B, oder unterscheidet er sich?
#
# In R wird ein Interaktionsterm mit * spezifiziert:
#   lm(log(price) ~ dist * city, data = df_sub)
#
# Das ist äquivalent zu:
#   lm(log(price) ~ dist + city + dist:city, data = df_sub)
#
# Der Koeffizient dist:cityStadt B gibt an, um wie viel sich die
# Steigung von dist in Stadt B von der Steigung in Stadt A unterscheidet
# (der Referenzstadt).


# (a) Filtert den Datensatz auf "Berlin" und "Paris" zwei Städte eurer Wahl.
#     Speichert das Ergebnis als df_sub.

df_sub <- airbnb %>% filter(city %in% c("Berlin", "Paris"))

df_sub <- airbnb %>% 
  filter(city == "Paris" | city == "Berlin")


# (b) Schätzt das Interaktionsmodell:
#       lm(log(price) ~ dist * city, data = df_sub)
#     Speichert es als modell_int und gebt summary() aus.

modell_int <- lm(log(price) ~ dist*city, data = df_sub)
modell_int <- lm(log(price) ~ dist:city, data = df_sub)

summary(modell_int)

modell4_int <- lm(log(price) ~ dist + room_type + bedrooms + city +city:dist, data = airbnb)
summary(modell4_int)

# (c) Visualisiert den Zusammenhang zwischen dist und log(price)
#     getrennt für beide Städte. Nutzt:
#       - facet_wrap(~ city) für je ein Panel pro Stadt
#       - geom_smooth(method = "lm") für die Regressionsgerade
#     Unterscheiden sich die Steigungen sichtbar?

ggplot(df_sub, aes(x = dist, y = log(price)))+
  geom_point(alpha =0.15) +
  geom_smooth(method = "lm", color = "steelblue", se = TRUE) +
  facet_wrap(~city) +
  labs(
    x = "Entfernung zum Stadtzentrum (km)",
    y= "log(price) in €"
  )


# ============================================================
# ---- Aufgabe 5: Multikollinearität — VIF ----
# ============================================================
#
# Multikollinearität entsteht, wenn zwei erklärende Variablen stark
# miteinander korrelieren. Das Modell kann dann den Effekt jeder
# Variable kaum noch isolieren — die Standardfehler werden groß
# und Koeffizienten instabil.
#
# Das Variance Inflation Factor (VIF) misst, um welchen Faktor die
# Varianz eines Koeffizienten durch die Korrelation mit anderen
# Variablen aufgebläht wird:
#
#   VIF = 1         → keine Multikollinearität
#   VIF = 5 – 10   → problematisch
#   VIF > 10        → starke Multikollinearität
#
# In R: vif(modell) aus dem Paket car


# (a) Schätzt ein Modell, das sowohl bedrooms als auch person_capacity enthält:
#       log(price) ~ dist + room_type + bedrooms + person_capacity + city
#     Speichert es als modell_vif.
modell_vif <-lm(log(price) ~ dist + room_type + bedrooms + person_capacity + city, data = airbnb)
summary(modell_vif)

# (b) Berechnet den VIF für alle Variablen im Modell:
#       vif(modell_vif)
#     Welche der beiden Variablen hat den höheren VIF-Wert?
vif(modell_vif)

# ============================================================
# ---- Aufgabe 6: Angewandter Block — KI-gestützte Regressionsanalyse ----
# ============================================================
#
# Ihr habt in den Aufgaben 1–5 alle Analysen selbst durchgeführt.
# Jetzt übergebt ihr dieselbe Aufgabe an eine KI — und bewertet das Ergebnis.
#
# Ablauf:
#   1. Öffnet ein KI-Tool eurer Wahl (ChatGPT, Claude, Copilot, ...).
#   2. Sendet den Prompt unten (angepasst falls nötig).
#   3. Kopiert den Original-Code der KI als Kommentarblock in dieses Skript.
#   4. Bewertet den Code anhand der Rubrik.
#   5. Schreibt eine korrigierte, lauffähige Version darunter.
#
# Prompt-Vorlage (kopieren, anpassen, an die KI senden):
# -----------------------------------------------------------------
# Ich arbeite in R mit dem Datensatz airbnb_europe.csv (~51.700
# Airbnb-Listings, 10 europäische Städte). Spalten: price (EUR/Nacht),
# dist (km zum Stadtzentrum), room_type (3 Kategorien: "Entire home/apt",
# "Private room", "Shared room"), bedrooms (Anzahl), city (10 Städte).
# Pakete: tidyverse, modelsummary.
#
# Aufgaben:
# 1. Schätze diese vier Modelle und speichere sie als m1–m4:
#      m1: log(price) ~ dist
#      m2: log(price) ~ dist + room_type
#      m3: log(price) ~ dist + room_type + bedrooms
#      m4: log(price) ~ dist + room_type + bedrooms + city
# 2. Stelle alle vier Modelle mit modelsummary() nebeneinander dar.
#    Nutze stars = TRUE und zeige nur nobs, r.squared, adj.r.squared an.
# 3. Schreibe einen kurzen Kommentar (als #-Zeile), warum sich der
#    Koeffizient von dist zwischen m1 und m4 verändert.
# 4. Filtere auf Berlin und Paris, schätze lm(log(price) ~ dist * city)
#    und visualisiere mit geom_smooth(method = "lm") + facet_wrap(~ city).
#    Interpretiere den Interaktionskoeffizienten als #-Kommentar.
#
# Verwende %>% und tidyverse-Konventionen. Gib nur R-Code zurück.
# -----------------------------------------------------------------
#
# Kritikrubrik (bewertet jeden Punkt: ja / nein / teilweise + Begründung):
#
#   (1) Läuft der Code ohne Fehler beim ersten Versuch?
#   (2) Wird log(price) in allen Modellen korrekt als abhängige Variable verwendet?
#   (3) Erklärt die KI die Veränderung des dist-Koeffizienten korrekt?
#       (Stichwort: Städte unterscheiden sich im Preisniveau UND in typischen
#        Entfernungen → city und dist sind korreliert → OVB in Modell 1)
#   (4) Ist der Interaktionsterm korrekt spezifiziert (dist * city, nicht dist + city)?
#   (5) Verwendet der Code %>% und tidyverse-Konventionen?



library(tidyverse)
library(modelsummary)

airbnb <- read_csv("data/airbnb_europe.csv")

# Aufgabe 1: Modelle schätzen
m1 <- lm(log(price) ~ dist, data = airbnb)
m2 <- lm(log(price) ~ dist + room_type, data = airbnb)
m3 <- lm(log(price) ~ dist + room_type + bedrooms, data = airbnb)
m4 <- lm(log(price) ~ dist + room_type + bedrooms + city, data = airbnb)

# Aufgabe 2: Modelle nebeneinander darstellen
modelsummary(
  list("m1" = m1, "m2" = m2, "m3" = m3, "m4" = m4),
  stars = TRUE,
  gof_map = c("nobs", "r.squared", "adj.r.squared")
)

# Aufgabe 3:
# Der Koeffizient von dist wird in m4 kleiner (näher an 0) als in m1,
# da dist mit room_type, bedrooms und city korreliert ist (Omitted
# Variable Bias). Z.B. liegen günstigere/kleinere Unterkünfte (Shared/
# Private Rooms) oft weiter außerhalb, und Städte unterscheiden sich
# systematisch in Preisniveau und Stadtstruktur. Ohne diese Kontrollen
# fängt dist einen Teil dieser Effekte mit auf, wodurch der Koeffizient
# in m1 verzerrt (hier: stärker negativ) ausfällt als in m4.

# Aufgabe 4: Berlin & Paris, Interaktion dist * city
airbnb_bp <- airbnb %>%
  filter(city %in% c("Berlin", "Paris"))

m5 <- lm(log(price) ~ dist * city, data = airbnb_bp)
summary(m5)

airbnb_bp %>%
  ggplot(aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.1) +
  geom_smooth(method = "lm") +
  facet_wrap(~ city) +
  labs(x = "Distanz zum Stadtzentrum (km)", y = "log(Preis)")

# Interpretation des Interaktionskoeffizienten:
# Der Koeffizient von dist:cityParis (bzw. dist:cityBerlin, je nach
# Referenzkategorie) gibt an, um wie viel sich der Zusammenhang
# zwischen Distanz und log(Preis) zwischen den beiden Städten
# unterscheidet. Ist er signifikant von 0 verschieden, sinkt (oder
# steigt) der Preis mit zunehmender Entfernung vom Zentrum in der
# Vergleichsstadt steiler oder flacher als in der Referenzstadt –
# d.h. der "Zentrumseffekt" auf den Preis ist in den beiden Städten
# unterschiedlich stark ausgeprägt.
# ============================================================
# Übung 5: Einfache lineare Regression (OLS)
# Datum: 08.06.2026
# ============================================================
#
# Ökonometrie beginnt mit einer einfachen Frage: Wie verändert sich
# eine Variable, wenn sich eine andere verändert und zwar unter
# "Kontrolle" aller anderen Einflussfaktoren?
#
# In dieser Übung lernt man das grundlegende Werkzeug dafür:
# die einfache lineare Regression (Ordinary Least Squares, OLS).
#
# Außerdem lernt man:
#   - Wie R Wahrscheinlichkeitsverteilungen berechnet (dnorm, pnorm, ...)
#   - Was eine for-Schleife ist und wie man sie schreibt
#   - Wie man mit einer Monte-Carlo-Simulation die Stichprobenverteilung
#     eines Schätzers sichtbar macht
#
# ============================================================


# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("modelsummary")
# install.packages("broom")

library(tidyverse)
library(modelsummary)
library(broom)

airbnb <- read_csv("data/airbnb_europe.csv")


# ============================================================
# ---- Aufgabe 1: Einfache lineare Regression mit lm() ----
# ============================================================
#
# Eine lineare Regression schätzt den linearen Zusammenhang zwischen
# einer abhängigen Variable (y) und einer erklärenden Variable (x):
#
#   y = β₀ + β₁ * x + ε
#
# In R verwenden wir dafür die Funktion lm() (linear model):
#
#   lm(y ~ x, data = datensatz)
#
# Die Formel y ~ x bedeutet: "modelliere y als Funktion von x".
# lm() schätzt β₀ (Intercept) und β₁ (Steigung) so, dass die
# quadrierten Abstände zwischen beobachteten und vorhergesagten Werten
# minimiert werden — das ist das OLS-Prinzip.
#
# ~. wird auf Mac durch option+n erzeugt. 
#
# Warum log(price)?
#   Der Preis ist stark rechtsschief (wenige sehr teure Listings).
#   Durch den Logarithmus wird die Verteilung symmetrischer und
#   der Koeffizient lässt sich als prozentualer Effekt interpretieren.


# (a) Schätzt das Modell: log(price) = β₀ + β₁ * dist + ε
#     Speichert das Ergebnis als Objekt namens "modell1".



# (b) Gebt mit summary() eine vollständige Übersicht des Modells aus.
#     Welches Vorzeichen hat der Koeffizient für dist?
#     Was bedeutet das inhaltlich?



# (c) Extrahiert die geschätzten Koeffizienten mit coef().



# (d) Berechnet das 95%-Konfidenzintervall mit confint().




# ============================================================
# ---- Aufgabe 2: Regressionsgerade visualisieren ----
# ============================================================
#
# Mit geom_smooth(method = "lm") fügt ggplot2 automatisch die
# geschätzte Regressionsgerade in ein Streudiagramm ein.
# Das Konfidenzband (se = TRUE) zeigt die Unsicherheit der Schätzung.


# (a) Erstellt ein Streudiagramm mit dist auf der x-Achse und
#     log(price) auf der y-Achse. Nutzt alpha = 0.15 wegen Overplotting.



# (b) Fügt mit + geom_smooth(method = "lm", color = "red") die
#     OLS-Gerade hinzu. Beschriftet beide Achsen sinnvoll (labs()).




# ============================================================
# ---- Aufgabe 4: Regressionstabelle mit modelsummary() ----
# ============================================================
#
# modelsummary() erzeugt publikationsreife Regressionstabellen —
# so wie man sie in Bachelorarbeiten oder Papers findet.
#
# Syntax:
#   modelsummary(list("Spaltenname" = modell), stars = TRUE)
#
# stars = TRUE fügt Signifikanzsterne hinzu (*, **, ***).


# (a) Erstellt eine Regressionstabelle für modell1.



# (b) Welche Kennzahlen zeigt die Tabelle?
#     Was fehlt euch für eine vollständige Interpretation?
#     (Kommentar)


# ============================================================
# ---- Aufgabe 5: Verteilungsfunktionen in R ----
# ============================================================
#
# R hat für jede Standardverteilung vier Funktionen, erkennbar am Prefix:
#
#   d___() — Dichtefunktion (probability density)   → Höhe der Kurve bei x
#   p___() — Verteilungsfunktion (CDF)               → P(X ≤ x)
#   q___() — Quantilsfunktion (inverse CDF)          → Wert zu gegebenem p
#   r___() — Zufallszahlen (random numbers)          → zieht n Werte
#
# Für die Normalverteilung: dnorm, pnorm, qnorm, rnorm
# Für die t-Verteilung:     dt,    pt,    qt,    rt
# Für den F-Test:           df,    pf,    qf,    rf
#
# Warum brauchen wir das?
#   Der t-Wert im summary() ist: t = β̂ / SE(β̂)
#   Der p-Wert ist: P(|T| ≥ |t|) unter H₀: β = 0
#   Diese p-Werte werden aus der t-Verteilung berechnet.


# (a) Berechnet die Wahrscheinlichkeit, dass eine standardnormalverteilte
#     Zufallsvariable kleiner als 1.96 ist: P(Z ≤ 1.96)



# (b) Bei welchem z-Wert liegt das 97.5%-Quantil der Standardnormalverteilung?
#     (Das ist der kritische Wert für einen zweiseitigen Test bei α = 5%)



# (c) Zieht 1000 Zufallszahlen aus einer Normalverteilung mit
#     Mittelwert 0 und Standardabweichung 1. Speichert sie als "z_werte".



# (d) Visualisiert z_werte als Histogramm.
#     Überlagert die theoretische Normalverteilungskurve mit:
#     stat_function(fun = dnorm, args = list(mean = 0, sd = 1))
#     Tipp: Nutzt aes(y = after_stat(density)) im geom_histogram().



# (e) Lest aus dem summary(modell1) den t-Wert und p-Wert für dist ab.
#     Berechnet den p-Wert manuell nach:
#       p_wert <- 2 * pt(-abs(t_wert), df = nrow(airbnb) - 2)
#     Stimmt er mit dem Tabellenausdruck überein?



# ============================================================
# ---- Aufgabe 6: For-Schleifen und Monte-Carlo-Simulation ----
# ============================================================
#
# Eine for-Schleife wiederholt denselben Codeblock für jeden Wert
# in einer Sequenz:
#
#   for (i in 1:10) {
#     print(i)
#   }
#
# Mit Monte-Carlo-Simulationen können wir zeigen, was "Stichproben-
# verteilung" eines Schätzers bedeutet:
#
#   Wenn wir dieselbe Regression immer wieder auf verschiedene
#   Stichproben aus der gleichen Grundgesamtheit anwenden,
#   wie stark schwankt der geschätzte Koeffizient dann?
#
# Das ist die Kernfrage hinter Standardfehlern und Konfidenzintervallen.


# (a) Schreibt eine for-Schleife, die die Zahlen 1 bis 5 ausgibt.
#     Nutzt print() innerhalb der Schleife.



# (b) Schreibt eine for-Schleife, die 5 Zufallszahlen aus rnorm() zieht
#     und jeweils den Mittelwert ausgibt. Nutzt set.seed(1) vorher.



# (c) Monte-Carlo: Stichprobenverteilung des OLS-Schätzers
#
#     Plan:
#       1. Wiederholt B = 1000 Mal:
#            - Ziehe eine Zufallsstichprobe von n = 500 Listings
#            - Schätze lm(log(price) ~ dist) auf dieser Stichprobe
#            - Speichere den Koeffizienten für dist
#       2. Visualisiere die 1000 gespeicherten Schätzer als Histogramm
#
#     Das Ergebnis zeigt: Wenn wir immer wieder neue Stichproben
#     ziehen würden, wie würden unsere Schätzungen streuen?

set.seed(42)
B      <- 1000
slopes <- numeric(B)   # leerer Vektor mit 1000 Plätzen

for (i in 1:B) {
  # Ziehe eine Zufallsstichprobe
  stichprobe <- airbnb %>% slice_sample(n = 500)

  # Schätze das Modell
  modell_i   <- lm(log(price) ~ dist, data = stichprobe)

  # Speichere den dist-Koeffizienten
  slopes[i]  <- coef(modell_i)["dist"]
}

# (d) Visualisiert die Stichprobenverteilung:
#     Erstellt ein Histogramm der "slopes"-Werte.
#     Fügt eine vertikale Linie beim Mittelwert der Simulation ein
#     (geom_vline + mean(slopes)).
#     Was fällt euch an der Form der Verteilung auf?




# ============================================================
# ---- Aufgabe 7: Angewandter Block — KI-gestützte Regressionsanalyse ----
# ============================================================
#
# Bis hierher habt ihr alle Regressionen selbst geschrieben.
# Jetzt nutzt ihr ein KI-Toolund beurteilt das Ergebnis kritisch.
#
# Ablauf:
#   1. Öffnet das KI-Tool eurer Wahl (ChatGPT, Claude, Copilot, ...).
#   2. Sendet den Prompt unten (angepasst falls nötig).
#   3. Kopiert den Original-Code als Kommentarblock in dieses Skript.
#   4. Bewertet den Code anhand der Rubrik.
#   5. Schreibt eine korrigierte, lauffähige Version darunter.
#
# Prompt-Vorlage (kopieren, anpassen, an die KI senden):
# -----------------------------------------------------------------
# Ich arbeite in R mit dem Datensatz airbnb_europe.csv (~51.700
# Airbnb-Listings, 10 europäische Städte). Spalten: price (EUR/Nacht),
# dist (km zum Zentrum), guest_satisfaction (0–100),
# cleanliness_rating (0–10), room_type (3 Kategorien).
# Pakete: tidyverse, modelsummary, broom.
#
# Aufgabe:
# 1. Schätze zwei einfache OLS-Regressionen:
#      - log(price) ~ guest_satisfaction
#      - log(price) ~ cleanliness_rating
# 2. Erstelle eine Regressionstabelle mit modelsummary(),
#    die beide Modelle nebeneinander zeigt. Nutze stars = TRUE.
# 3. Erstelle für jede Regression einen Streudiagramm mit
#    geom_smooth(method = "lm"). Beide Plots nebeneinander mit patchwork.
# 4. Schreibe für jedes Modell eine kurze Interpretation des Koeffizienten
#    (als Kommentar im Code).
#
# Verwende %>% und tidyverse-Konventionen.
# Gib nur R-Code zurück.
# -----------------------------------------------------------------
#
# Kritikrubrik (bewertet jeden Punkt: ja / nein / teilweise + Begründung):
#
#   (1) Läuft der Code ohne Fehler beim ersten Versuch?
#   (2) Wird log(price) korrekt als abhängige Variable verwendet?
#   (3) Interpretiert die KI die Koeffizienten richtig (%-Effekt)?
#   (4) Wird modelsummary() korrekt eingesetzt (zwei Modelle, stars)?
#   (5) Entspricht der Code den Tidyverse-Konventionen (%>%, snake_case)?

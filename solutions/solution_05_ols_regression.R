# ============================================================
# Lösung 5: Einfache lineare Regression (OLS)
# Datum: 08.06.2026
# ============================================================

# install.packages("modelsummary")
# install.packages("broom")

library(tidyverse)
library(modelsummary)
library(broom)

airbnb <- read_csv("data/airbnb_europe.csv")


# ============================================================
# ---- Aufgabe 1: Einfache lineare Regression mit lm() ----
# ============================================================

# (a) Modell schätzen
modell1 <- lm(log(price) ~ dist, data = airbnb)

# (b) Überblick
summary(modell1)

# (c) Koeffizienten
coef(modell1)

# (d) Konfidenzintervall
confint(modell1)

# ============================================================
# ---- Aufgabe 2: Regressionsgerade visualisieren ----
# ============================================================

# (a) + (b) Streudiagramm mit Regressionsgerade
ggplot(airbnb, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.15) +
  geom_smooth(method = "lm", color = "red", se = TRUE) +
  labs(
    x     = "Entfernung zum Stadtzentrum (km)",
    y     = "log(Preis in EUR)",
    title = "Preis und Entfernung zum Stadtzentrum"
  ) +
  theme_minimal()

# ============================================================
# ---- Aufgabe 4: Regressionstabelle mit modelsummary() ----
# ============================================================

# (a) Tabelle erstellen
modelsummary(
  list("Modell 1: log(price) ~ dist" = modell1),
  stars = TRUE,
  gof_map = c("nobs", "r.squared", "adj.r.squared")
)

# (b) Kommentar:
# Die Tabelle zeigt Koeffizient, Standardfehler (in Klammern), Signifikanzsterne,
# Beobachtungszahl und R². Für eine vollständige Interpretation fehlen:
# Robuste Standardfehler (bei Heteroskedastizität), weitere Kontrollvariablen,
# ein Vergleich mit einem zweiten Modell.


# ============================================================
# ---- Aufgabe 5: Verteilungsfunktionen in R ----
# ============================================================

# (a) P(Z <= 1.96) — fast 97.5%
pnorm(1.96)

# (b) 97.5%-Quantil (kritischer Wert für zweiseitigen Test, alpha = 5%)
qnorm(0.975)

# (c) 1000 Zufallszahlen aus N(0,1)
z_werte <- rnorm(1000, mean = 0, sd = 1)

# (d) Histogramm mit überlagernder Normalverteilungskurve
ggplot(data.frame(z = z_werte), aes(x = z)) +
  geom_histogram(aes(y = after_stat(density)),
                 bins = 40, fill = "steelblue", color = "white", alpha = 0.7) +
  stat_function(fun = dnorm, args = list(mean = 0, sd = 1),
                color = "red", linewidth = 1) +
  labs(
    x     = "z",
    y     = "Dichte",
    title = "Standardnormalverteilung — Simulation vs. Theorie"
  ) +
  theme_minimal()

# (e) p-Wert manuell berechnen
t_wert <- summary(modell1)$coefficients["dist", "t value"]
p_manuell <- 2 * pt(-abs(t_wert), df = nrow(airbnb) - 2)

# Vergleich
t_wert
p_manuell
summary(modell1)$coefficients["dist", "Pr(>|t|)"]
# Beide Werte stimmen überein.


# ============================================================
# ---- Aufgabe 6: For-Schleifen und Monte-Carlo-Simulation ----
# ============================================================

# (a) Einfache for-Schleife
for (i in 1:5) {
  print(i)
}

# (b) Schleife mit Zufallszahlen
set.seed(1)
for (i in 1:5) {
  x <- rnorm(10)
  print(mean(x))
}

# (c) Monte-Carlo: Stichprobenverteilung des OLS-Schätzers für dist
set.seed(42)
B      <- 1000
slopes <- numeric(B)

for (i in 1:B) {
  stichprobe <- airbnb %>% slice_sample(n = 500)
  modell_i   <- lm(log(price) ~ dist, data = stichprobe)
  slopes[i]  <- coef(modell_i)["dist"]
}

# (d) Histogramm der Stichprobenverteilung
ggplot(data.frame(beta = slopes), aes(x = beta)) +
  geom_histogram(bins = 40, fill = "steelblue", color = "white") +
  geom_vline(xintercept = mean(slopes), color = "red",
             linetype = "dashed", linewidth = 1) +
  labs(
    x     = "Geschätzter Koeffizient für dist",
    y     = "Häufigkeit",
    title = "Monte-Carlo: Stichprobenverteilung des OLS-Schätzers",
    subtitle = paste0("B = 1000 Stichproben, n = 500 je Stichprobe | ",
                      "Mittelwert = ", round(mean(slopes), 4))
  ) +
  theme_minimal()

# ============================================================
# ---- Aufgabe 7: Angewandter Block — Musterlösung (KI-korrigierte Version) ----
# ============================================================
#
# Hier eine korrekte Referenzlösung für die in Aufgabe 7 geforderten Analysen.

library(patchwork)

# Modelle schätzen
modell_sat  <- lm(log(price) ~ guest_satisfaction, data = airbnb)
modell_clean <- lm(log(price) ~ cleanliness_rating, data = airbnb)

# Koeffizienteninterpretation:
# guest_satisfaction: 1 Punkt mehr Zufriedenheit → ca. (exp(β) - 1) * 100 % mehr Preis
(exp(coef(modell_sat)["guest_satisfaction"]) - 1) * 100

# cleanliness_rating: analog
(exp(coef(modell_clean)["cleanliness_rating"]) - 1) * 100

# Regressionstabelle
modelsummary(
  list(
    "Gästezufriedenheit" = modell_sat,
    "Sauberkeit"         = modell_clean
  ),
  stars    = TRUE,
  gof_map  = c("nobs", "r.squared")
)

# Visualisierung
p1 <- ggplot(airbnb, aes(x = guest_satisfaction, y = log(price))) +
  geom_point(alpha = 0.1) +
  geom_smooth(method = "lm", color = "red") +
  labs(x = "Gästezufriedenheit", y = "log(Preis)", title = "Modell 1") +
  theme_minimal()

p2 <- ggplot(airbnb, aes(x = cleanliness_rating, y = log(price))) +
  geom_point(alpha = 0.1) +
  geom_smooth(method = "lm", color = "darkgreen") +
  labs(x = "Sauberkeitsrating", y = "log(Preis)", title = "Modell 2") +
  theme_minimal()

p1 + p2

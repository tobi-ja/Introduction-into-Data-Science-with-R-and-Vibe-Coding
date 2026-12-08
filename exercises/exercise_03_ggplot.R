# ============================================================
# Übung 3: Datenvisualisierung mit ggplot2
# Datum: 11.05.2026
# ============================================================
#
# ggplot2 dient dazu alle Arten von Grafiken nach einem einheitlichen Schema zu erstellen:
# jede Grafik wird aus drei Bausteinen zusammengesetzt —
#   data    — der Datensatz
#   aes()   — welche Variable wird auf x, y, color, ... abgebildet?
#   geom_*  — welche geometrische Form (Punkt, Linie, Balken, ...)
#
# Layer werden mit + verbunden (NICHT %>%):
#   ggplot(data, aes(x = ..., y = ...)) +
#     geom_point() +
#     labs(...) +
#     theme_minimal()
#
# Schreibt eure Grafiken Schritt für Schritt: erst das Grundgerüst,
# dann Layer für Layer ergänzen.
# ============================================================


# ---- Setup ----

library(tidyverse)

airbnb <- read_csv("data/airbnb_europe.csv")
glimpse(airbnb)
head(airbnb)


# ---- Aufgabe 1: Das Grundgerüst — ggplot(), aes(), geom_point() ----

# Eine ggplot-Grafik besteht aus mindestens drei Teilen:
#   ggplot(data, aes(x = var_x, y = var_y)) +
#     geom_point()
#
# - ggplot()  startet die Grafik und übergibt den Datensatz.
# - aes()     legt fest, welche Variablen auf welche Achse abgebildet werden.
# - geom_*()  zeichnet die geometrische Form.

# (a) Erstellt ein Streudiagramm mit dist auf der x-Achse und price auf der y-Achse.
#     Welches Problem fällt euch sofort auf?
ggplot(data = airbnb, aes(x=dist, y=price))+
  geom_point()


# (b) Wiederholt das Diagramm, aber mit log(price) auf der y-Achse.
#     Tipp: schreibt aes(x = dist, y = log(price)).
#     Warum lässt sich die Struktur jetzt besser erkennen?
ggplot(data = airbnb, aes(x=dist, y=log(price)))+
  geom_point()


# (c) Bei ~51.000 Punkten überlagern sich viele Beobachtungen ("overplotting").
#     Fügt alpha = 0.2 als Argument in geom_point() ein (außerhalb von aes()).
#     Wie verändert sich der visuelle Eindruck?
ggplot(airbnb, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.2)



# ---- Aufgabe 2: Aesthetics — Farbe, Form, Größe ----

# In aes() können weitere Eigenschaften an Variablen gebunden werden:
#   aes(x = ..., y = ..., color = variable, shape = variable, size = variable)
#
# Faustregel:
#   - Soll die Eigenschaft VON EINER VARIABLEN ABHÄNGEN, gehört sie INNERHALB von aes().
#   - Soll die Eigenschaft FÜR ALLE PUNKTE GLEICH sein, gehört sie AUSSERHALB von aes().
#
# Beispiel:
#   geom_point(aes(color = room_type))   # Farbe variiert mit room_type
#   geom_point(color = "steelblue")      # alle Punkte sind steelblue

# (a) Erweitert das Streudiagramm aus Aufgabe 1(b) so, dass die Punkte
#     nach room_type eingefärbt werden. Nutzt alpha = 0.3.
ggplot(data = airbnb, aes(x=dist, y=log(price), color = room_type))+
  geom_point(alpha = 0.3)


# (b) Setzt stattdessen color = "steelblue" AUSSERHALB von aes().
#     Warum führt color = room_type außerhalb von aes() zu einer Fehlermeldung?
ggplot(data = airbnb, aes(x=dist, y=log(price)))+
  geom_point(color = "steelblue")

ggplot(data = airbnb, aes(x=dist, y=log(price)))+
  geom_point(color = room_type)

# (c) Filtert vorher mit filter(city == "Berlin") auf Berlin und färbt
#     die Punkte nach host_is_superhost. Schaltet beide Ebenen mit %>%
#     und + zusammen:
#        airbnb %>%
#          filter(...) %>%
#          ggplot(aes(...)) +
#          geom_point(...)

airbnb %>%
  filter(city == "Berlin") %>%
  ggplot(aes(x = dist, y = log(price), color = host_is_superhost)) +
  geom_point(alpha = 0.4)



# ---- Aufgabe 3: Verteilungen — Histogramm und Boxplot ----

# Für die Verteilung EINER Variablen:
#   ggplot(data, aes(x = variable)) + geom_histogram(bins = 50)
#
# Für die Verteilung einer Variablen über GRUPPEN:
#   ggplot(data, aes(x = gruppe, y = variable)) + geom_boxplot()
#
# Log-Skala der y-Achse (statt log(y) zu rechnen):
#   + scale_y_log10()

# (a) Zeichnet ein Histogramm von price mit bins = 50.
#     Was fällt an der Form der Verteilung auf?
ggplot(airbnb, aes(x = price)) +
  geom_histogram(bins = 50)



# (b) Wiederholt das Histogramm mit log(price). Wie ändert sich die Form?
ggplot(airbnb, aes(x = log(price))) +
  geom_histogram(bins = 50)


# (c) Zeichnet einen Boxplot von price (y) nach city (x).
#     Skaliert die y-Achse logarithmisch mit scale_y_log10().
#     Welche Stadt hat den höchsten Median, welche die größte Streuung?
ggplot(airbnb, aes(x = city, y = price)) +
  geom_boxplot() +
  scale_y_log10()


# ---- Aufgabe 4: Facetten — kleine Multiples ----

# facet_wrap() zerlegt eine Grafik in Teilgrafiken pro Kategorie:
#   ggplot(data, aes(x, y)) +
#     geom_point() +
#     facet_wrap(~ kategoriale_variable)
#
# Vorteil: jede Gruppe hat ihre eigene Achse, Trends werden direkt vergleichbar.

# (a) Erstellt ein Streudiagramm dist (x) vs. log(price) (y),
#     facettiert nach city (facet_wrap(~ city)). Nutzt alpha = 0.2.
ggplot(airbnb, aes(x=dist, y=log(price))) +
  geom_point(alpha = 0.2) +
  facet_wrap(~ city, ncol = 5)

ggplot(airbnb, aes(x=dist, y=log(price), color = city)) +
  geom_point(alpha = 0.2)


# (b) Fügt eine lineare Regressionsgerade pro Stadt hinzu:
#       + geom_smooth(method = "lm")
#     In welchen Städten ist der Distanz-Effekt am stärksten (steilste negative Steigung)?

ggplot(airbnb, aes(x = dist, y = log(price))) +
  geom_point(alpha = 0.2) +
  geom_smooth(method = "lm") +
  facet_wrap(~ city)


# ---- Aufgabe 5: Beschriftung, Themes, Speichern ----

# Eine publikationsreife Grafik braucht:
#   labs()          — Titel, Untertitel, Achsen, Quellenangabe
#   theme_*()       — Gesamterscheinung (theme_minimal, theme_classic, ...)
#   scale_*()       — Achsen-Skalen, Farbskalen
#
# Beispiel:
   ggplot(airbnb, aes(x=dist, y= log(price))) +
     geom_point(alpha = 0.2) +
     facet_wrap(~ city) +
     labs(
       title    = "Distanz zum Stadtzentrum und Preis",
       subtitle = "Airbnb-Listings, 10 europäische Städte",
       x        = "Distanz zum Stadtzentrum (km)",
       y        = "Preis pro Nacht (log-skaliert)",
       caption  = "Quelle: Kaggle (Gyódi & Nawaro 2021)"
     ) +
     theme_minimal()
#
# Speichern als PNG:
  ggsave('plots/R_plot_4.png', width = 8, height = 5, dpi = 300)

# (a) Wählt EINE eurer bisherigen Grafiken (Empfehlung: das facettierte
#     Streudiagramm aus Aufgabe 4) und erweitert sie um:
#       - aussagekräftigen Titel und Untertitel
#       - beschriftete Achsen mit Einheiten
#       - Quellenangabe in caption
#       - theme_minimal()
#     Weist die Grafik einem Objekt zu, z.B. plot_final <- ggplot(...) + ...



# (b) Stellt sicher, dass das Verzeichnis plots/ existiert (einmal anlegen).
#     Speichert plot_final mit ggsave() als PNG (width = 8, height = 5, dpi = 300).



# ---- Aufgabe 6: Angewandter Block — KI-gestützte Visualisierung ----

# Bis hierher habt ihr alle Grafiken selbst geschrieben. Jetzt nutzt
# ihr ein KI-Tool (ChatGPT, Claude, Copilot, ...) für eine Grafik —
# und beurteilt das Ergebnis kritisch.
#
# Ablauf:
#   1. Öffnet das KI-Tool eurer Wahl.
#   2. Übergebt der KI den Kontext: Datensatz, Spaltennamen, Aufgabe.
#   3. Lasst die KI eine ggplot2-Grafik schreiben.
#   4. Kopiert den Original-Code als Kommentarblock in dieses Skript.
#   5. Annotiert die Schwachstellen entlang der Rubrik (siehe unten).
#   6. Schreibt eine korrigierte, ausführbare Version darunter.
#
# Prompt-Vorlage (kopieren, anpassen, an die KI senden):
# -----------------------------------------------------------------
# Ich arbeite mit dem Datensatz airbnb_europe.csv (~51.700 Airbnb-
# Listings, 10 europäische Städte). Relevante Spalten: price (EUR
# pro Nacht), dist (km zum Stadtzentrum), city (Faktor mit 10
# Städten), room_type (3 Kategorien), bedrooms, host_is_superhost.
#
# Erstelle mit ggplot2 (Tidyverse, Pipe %>%) eine publikationsreife
# Grafik, die die Beziehung zwischen dist und log(price) für alle
# Städte zeigt. Die Grafik soll für eine Bachelorarbeit geeignet
# sein (Achsenbeschriftung, Quellenangabe, sauberes Theme).
# Bitte gib mir nur den R-Code zurück.
# -----------------------------------------------------------------
#
# Kritikrubrik (5 Punkte — bewertet jeden Punkt mit ja/nein/teilweise
# und schreibt eine kurze Begründung):
#
#   (1) Funktionalität: Läuft der Code ohne Fehler beim ersten Versuch?
#   (2) Fehlende Werte: Werden NAs sauber behandelt (drop_na, na.rm)?
#   (3) Achsen & Einheiten: Sind beide Achsen beschriftet, in passenden
#       Einheiten, und sind Skalen sinnvoll gewählt (z.B. log)?
#   (4) Theme & Lesbarkeit: Ist die Grafik publikationsreif (klares
#       Theme, lesbare Schriftgrößen, keine Defaults wie theme_grey)?
#   (5) Tidyverse-Konventionen: %>% (nicht |>), snake_case,
#       eine Verbphrase pro Zeile in der Pipe-Kette?
#
# ---- (i) Original-KI-Code (als Kommentar einfügen) ----

# # Hier den Original-Code der KI einfügen, ohne Veränderung.
# # Beispiel:
# # library(ggplot2)
# # ggplot(airbnb, aes(x = dist, y = price)) + geom_point() + ...


# ---- (ii) Annotation entlang der Rubrik ----

# (1) Funktionalität:    ...
# (2) Fehlende Werte:    ...
# (3) Achsen & Einheiten:...
# (4) Theme & Lesbarkeit:...
# (5) Tidyverse:         ...


# ---- (iii) Korrigierte Version ----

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

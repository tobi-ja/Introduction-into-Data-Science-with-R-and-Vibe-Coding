# ============================================================
# Lösung 9: Kapstone — Spotify-Hörhistorie
# Datum: 06.07.2026
# ============================================================
#
# Musterlösung für Teil A (Datenimport & Bereinigung) und für Teil B
# (Wochenend- vs. Wochentagseffekt über die Jahre). Benötigt euren
# eigenen Spotify-Export in Spotify_Daten/ (siehe README dort). Die
# Ergebnisse hängen von den Daten ab.

# install.packages("jsonlite")
# install.packages("lubridate")
# install.packages("modelsummary")
# install.packages("broom")
# install.packages("car")

library(tidyverse)
library(jsonlite)
library(lubridate)
library(modelsummary)
library(broom)
library(car)


# ============================================================
# TEIL A — Daten einlesen und bereinigen
# ============================================================

# ---- Aufgabe 1: JSON-Dateien einlesen ----

# (a) Audio-Dateien auflisten
audio_files <- list.files("Spotify_Daten",
                           pattern   = "^Streaming_History_Audio_.*\\.json$",
                           full.names = TRUE)
audio_files

# (b) Eine einzelne Datei inspizieren
eine_datei <- fromJSON(audio_files[1])
glimpse(eine_datei)
# Die Struktur ist bereits flach (keine verschachtelten Listen-Spalten) -
# flatten = TRUE würde hier nichts verändern, ist aber ein üblicher
# KI-Vorschlag, den man erst prüfen sollte, statt ihn blind zu übernehmen.

# (c) Alle Dateien einlesen und zusammenführen
spotify_raw <- audio_files %>%
  map_dfr(~ as_tibble(fromJSON(.x)))

nrow(spotify_raw)


# ---- Aufgabe 2: Warum aufgeteilte Dateien keine Sonderbehandlung brauchen ----

# (a) Zeitliche Kontinuität prüfen
zeitraeume <- map_dfr(audio_files, function(datei) {
  inhalt <- fromJSON(datei)
  tibble(datei = basename(datei), von = min(inhalt$ts), bis = max(inhalt$ts))
})
arrange(zeitraeume, von)
# Die Dateien schließen zeitlich aneinander an: Spotify teilt den Export
# nur aus technischen Gründen auf.

# (b) Zeilenzahl-Check
sum(map_int(audio_files, ~ nrow(fromJSON(.x))))
nrow(spotify_raw)
# Beide Zahlen stimmen überein - keine Zeilen gehen beim Zusammenführen
# verloren.


# ---- Aufgabe 3: Datenbereinigung ----

spotify_clean <- spotify_raw %>%
  # (a) leere/nicht benötigte Spalten entfernen
  select(-starts_with("audiobook_"), -ip_addr, -offline_timestamp) %>%
  # (b) content_type ableiten
  mutate(
    content_type = case_when(
      !is.na(spotify_track_uri)   ~ "music",
      !is.na(spotify_episode_uri) ~ "podcast",
      TRUE ~ NA_character_
    )
  ) %>%
  # (c) exakte Duplikate entfernen
  distinct() %>%
  # (d) fehlgeschlagene/sofort übersprungene Streams entfernen
  filter(ms_played > 0) %>%
  # (e) Zeitstempel parsen und Zusatzspalten erzeugen
  mutate(
    ts             = ymd_hms(ts, tz = "UTC"),
    date           = as_date(ts),
    year           = year(ts),
    month          = month(ts, label = TRUE),
    wday           = wday(ts, label = TRUE, week_start = 1),
    hour           = hour(ts),
    is_weekend     = wday(ts, week_start = 1) %in% c(6, 7),
    minutes_played = ms_played / 60000
  ) %>%
  # (f) Spalten umbenennen
  rename(
    track_name  = master_metadata_track_name,
    artist_name = master_metadata_album_artist_name,
    album_name  = master_metadata_album_album_name
  ) %>%
  arrange(ts)

# ms_played == 0 wird bewusst entfernt: das sind Streams, bei denen der
# Song sofort abgebrochen wurde (z. B. Ladefehler, Doppelklick) - keine
# echten Hördaten, aber inhaltlich ohne Bedeutung für Hörverhalten.


# ---- Aufgabe 4: Validierung und Speichern ----

# (a) Überblick und Datumsbereich
glimpse(spotify_clean)
range(spotify_clean$date)

# (b) Zeilenzahlen je Bereinigungsschritt
n_raw       <- nrow(spotify_raw)
n_distinct_ <- spotify_raw %>% distinct() %>% nrow()
n_final     <- nrow(spotify_clean)

tibble(
  schritt = c("roh", "nach distinct()", "nach ms_played > 0"),
  zeilen  = c(n_raw, n_distinct_, n_final)
)

# (c) Speichern
write_csv(spotify_clean, "data/spotify_clean.csv")


# ============================================================
# TEIL B — Analyse: Wochenend- vs. Wochentagseffekt über die Jahre
# ============================================================

# ---- Datensatz laden ----
# month/wday werden aus date neu abgeleitet, weil beim Schreiben nach
# CSV aus den geordneten Faktoren einfache Zeichenketten werden.
spotify_clean <- read_csv("data/spotify_clean.csv") %>%
  mutate(
    wday  = wday(date, label = TRUE, week_start = 1),
    month = month(date, label = TRUE)
  )

# ---- Aufgabe 5: Tagespanel erstellen ----
daily_panel <- spotify_clean %>%
  filter(content_type == "music") %>%
  group_by(date) %>%
  summarise(total_minutes = sum(minutes_played), n_streams = n(),
            .groups = "drop") %>%
  complete(date = seq(min(date), max(date), by = "day"),
           fill = list(total_minutes = 0, n_streams = 0)) %>%
  mutate(
    year       = year(date),
    year_c     = year - mean(year),
    month      = month(date, label = TRUE),
    wday       = wday(date, label = TRUE, week_start = 1),
    is_weekend = wday(date, week_start = 1) %in% c(6, 7)
  )
# year_c ist year um den Mittelwert zentriert. Das verändert die
# inhaltliche Aussage der Modelle nicht, macht aber vor allem den
# Interaktionsterm in M4 interpretierbar: ohne Zentrierung bezieht sich
# der Haupteffekt von is_weekend auf das (in diesem Datensatz nicht
# vorkommende) Jahr 0 - mit year_c bezieht er sich auf ein
# durchschnittliches Jahr im Beobachtungszeitraum.

# Check: complete() hat tatsächlich Lücken gefüllt, falls es welche gab
nrow(daily_panel)
as.numeric(max(daily_panel$date) - min(daily_panel$date)) + 1


# ---- Aufgabe 6: Deskriptive Statistik (Tabelle 1) ----
datasummary(
  total_minutes + n_streams ~ is_weekend * (Mean + SD + Median),
  data  = daily_panel,
  title = "Tabelle 1: Tägliche Hörzeit, Wochentag vs. Wochenende",
  notes = "Quelle: eigene Spotify-Hörhistorie (Extended Streaming History)."
)


# ---- Aufgabe 7: Visualisierungen ----

# 1. Heatmap: durchschnittliche Hörminuten nach Stunde x Wochentag
spotify_clean %>%
  filter(content_type == "music") %>%
  group_by(wday, hour) %>%
  summarise(avg_minutes = mean(minutes_played), .groups = "drop") %>%
  ggplot(aes(x = hour, y = wday, fill = avg_minutes)) +
  geom_tile() +
  scale_fill_viridis_c() +
  labs(
    x     = "Stunde",
    y     = "Wochentag",
    fill  = "Ø Minuten",
    title = "Wann höre ich Musik? Aktivität nach Stunde und Wochentag"
  ) +
  theme_minimal()

# 2. Zeittrend: tägliche Hörzeit über die Jahre
daily_panel %>%
  group_by(year) %>%
  summarise(total_hours = sum(total_minutes) / 60, .groups = "drop") %>%
  ggplot(aes(x = year, y = total_hours)) +
  geom_col(fill = "steelblue") +
  labs(
    x     = "Jahr",
    y     = "Gesamte Hörzeit (Stunden)",
    title = "Musik-Hörzeit pro Jahr"
  ) +
  theme_minimal()

# 3. Boxplot: tägliche Hörzeit, Wochentag vs. Wochenende
daily_panel %>%
  ggplot(aes(x = is_weekend, y = log(total_minutes + 1))) +
  geom_boxplot(fill = "steelblue", alpha = 0.6) +
  labs(
    x     = "Wochenende?",
    y     = "log(tägliche Hörminuten + 1)",
    title = "Tägliche Hörzeit: Wochentag vs. Wochenende"
  ) +
  theme_minimal()


# ---- Aufgabe 8: Regressionsmodelle (Tabelle 2) ----

modell1 <- lm(log(total_minutes + 1) ~ is_weekend,                 data = daily_panel)
modell2 <- lm(log(total_minutes + 1) ~ is_weekend + year_c,         data = daily_panel)
modell3 <- lm(log(total_minutes + 1) ~ is_weekend + year_c + month, data = daily_panel)
modell4 <- lm(log(total_minutes + 1) ~ is_weekend * year_c,         data = daily_panel)

# Tabelle 2: Modellvergleich
modelsummary(
  list(
    "M1: is_weekend"          = modell1,
    "M2: + year_c"            = modell2,
    "M3: + month"             = modell3,
    "M4: is_weekend * year_c" = modell4
  ),
  stars   = TRUE,
  gof_map = c("nobs", "r.squared", "adj.r.squared"),
  title   = "Tabelle 2: Tägliche Hörzeit erklärt durch Wochentag, Jahr und Monat"
)

# Koeffizientenwandel is_weekend zwischen M1 und M2:
coef(modell1)["is_weekendTRUE"]
coef(modell2)["is_weekendTRUE"]
# Vergleicht die beiden Werte: Ändert sich der Koeffizient kaum, ist
# is_weekend nicht mit year konfundiert. Ändert er sich deutlich, liegt
# ein Omitted-Variable-Bias vor wie beim dist/city-Beispiel in Übung 6.
# Nicht jede zusätzliche Kontrollvariable verändert den Koeffizienten
# von Interesse.

# Interaktionsterm interpretieren:
coef(modell4)["is_weekendTRUE:year_c"]
summary(modell4)$coefficients["is_weekendTRUE:year_c", "Pr(>|t|)"]
# Ist der Interaktionskoeffizient klein und nicht signifikant (p > 0.05),
# gibt es keinen Hinweis darauf, dass sich der Wochenend-Effekt über die
# Jahre verändert hat. Ist er signifikant, gibt sein Vorzeichen die
# Richtung der Veränderung an.

# Bonus: Multikollinearitätscheck (Kontrastfall zu Übung 6, wo
# bedrooms/person_capacity stark korrelierten)
vif(modell3)
# VIF-Werte nahe 1 bedeuten: kein Multikollinearitätsproblem.


# ---- Aufgabe 9: Residualdiagnostik ----

modell4_diag <- augment(modell4)

# Residuen vs. gefittete Werte
ggplot(modell4_diag, aes(x = .fitted, y = .resid)) +
  geom_point(alpha = 0.2) +
  geom_hline(yintercept = 0, color = "red", linetype = "dashed") +
  labs(
    x     = "Gefittete Werte",
    y     = "Residuen",
    title = "Residuen vs. gefittete Werte (Modell 4)"
  ) +
  theme_minimal()

# QQ-Plot
ggplot(modell4_diag, aes(sample = .resid)) +
  stat_qq() +
  stat_qq_line(color = "red") +
  labs(title = "QQ-Plot der Residuen (Modell 4)") +
  theme_minimal()


# ============================================================
# ---- Aufgabe 10: Angewandter Block — Musterlösung (KI-korrigierte Version) ----
# ============================================================
#
# Referenzlösung für die in Aufgabe 10 geforderte KI-Aufgabe.
# Häufige KI-Fehler in dieser Aufgabe:
#   - lm(total_minutes ~ ...) statt log(total_minutes + 1) ~ ... verwendet
#     (total_minutes ist rechtsschief und kann 0 sein)
#   - year statt year_c in der Interaktion verwendet, wodurch der
#     is_weekend-Haupteffekt in M4 unsinnig groß und nicht interpretierbar wird
#   - vorschnelle Behauptung, der is_weekend-Koeffizient ändere sich stark
#     zwischen M1 und M2, ohne die tatsächlichen Zahlen zu vergleichen

# Modelle M1-M4 (wie Aufgabe 8, bereits oben geschätzt)
modelsummary(
  list(
    "M1: is_weekend"          = modell1,
    "M2: + year_c"            = modell2,
    "M3: + month"             = modell3,
    "M4: is_weekend * year_c" = modell4
  ),
  stars   = TRUE,
  gof_map = c("nobs", "r.squared", "adj.r.squared")
)

# Kommentar zum Koeffizientenwandel (typischer KI-Fehler: unbelegte Behauptung):
# FALSCH (unbelegt): "Der is_weekend-Koeffizient ändert sich stark, weil year
#   hinzukommt - klassisches Omitted-Variable-Bias-Beispiel wie in Übung 6."
# RICHTIG: Erst coef(modell1)["is_weekendTRUE"] und
#   coef(modell2)["is_weekendTRUE"] vergleichen, dann argumentieren.

# Residualdiagnostik (Modell 4)
modell4_diag_ref <- augment(modell4)

ggplot(modell4_diag_ref, aes(x = .fitted, y = .resid)) +
  geom_point(alpha = 0.2) +
  geom_hline(yintercept = 0, color = "red", linetype = "dashed") +
  labs(
    x     = "Gefittete Werte",
    y     = "Residuen",
    title = "Residuen vs. gefittete Werte (Modell 4)"
  ) +
  theme_minimal()

# Prompt: "Ich arbeite in R mit einem täglichen Panel-Datensatz daily_panel
#   (eine Zeile pro Kalendertag). Spalten: total_minutes,
#   n_streams, year_c, month, is_weekend. Pakete: tidyverse, modelsummary,
#   broom. Schätze vier genestete lm()-Modelle (m1: is_weekend, m2: +
#   year_c, m3: + month, m4: is_weekend * year_c), stelle sie mit
#   modelsummary() dar und erstelle einen Residuen-vs-Fitted-Plot mit
#   broom::augment()."
# Was komplett selbst geschrieben wurde: die Datenbereinigung in Teil A,
#   der complete()-Schritt für das Tagespanel, die Zentrierung von year_c
#   sowie die Interpretation der Koeffizienten und des Interaktionsterms.

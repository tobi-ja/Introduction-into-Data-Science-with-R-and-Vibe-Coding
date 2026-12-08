# ============================================================
# Übung 9: Spotify Analyse
# Datum: 06.07.2026
# ============================================================
#
# Das ist die letzte Übung des Kurses. Bisher habt ihr immer mit dem
# Airbnb-Datensatz gearbeitet, der bereits fertig aufbereitet war
# (data/airbnb_europe.csv). Diesmal geht es um eure eigene Spotify-
# Hörhistorie, so wie Spotify sie als "Extended Streaming History"
# ausliefert.
#
# Das Repository enthält KEINE Spotify-Daten. Beantragt euren eigenen
# Export (dauert einige Tage, Anleitung in Spotify_Daten/README.md) und
# legt die JSON-Dateien in den Ordner Spotify_Daten/. Der Export enthält
# unter anderem IP-Adressen: ladet ihn nicht öffentlich hoch. Die
# .gitignore dieses Projekts schließt die Dateien bereits aus.
#
# Diese Übung besteht aus zwei Teilen, die euch wie gewohnt Schritt für
# Schritt durch die Analyse führen:
#
#   Teil A:
#     Die JSON-Dateien einlesen, zusammenführen und bereinigen.
#
#   Teil B:
#     Aus dem bereinigten Datensatz (data/spotify_clean.csv) ein
#     Tagespanel bauen und darauf eine vollständige kleine Analyse
#     durchführen: deskriptive Statistik, Visualisierungen, genestete
#     Regressionsmodelle und Residualdiagnostik — inklusive eines
#     angewandten KI-Blocks wie in den Übungen 5 und 6.
#
# Lernziele:
#   - Zeitstempel mit lubridate verarbeiten (parsen, Jahr/Monat/
#     Wochentag/Stunde extrahieren)
#   - JSON-Dateien mit jsonlite einlesen, mit purrr::map_dfr()
#     mehrere Dateien zusammenführen und einen rohen, unaufbereiteten
#     Datensatz eigenständig bereinigen
#   - Ein vollständiges kleines Analyseprojekt durchführen: Tagespanel,
#     deskriptive Statistik, Visualisierung, genestete Regressions-
#     modelle und Residualdiagnostik
#   - Den eigenen KI-Einsatz nachvollziehbar dokumentieren
#
# ============================================================


# Einmalig installieren, falls noch nicht vorhanden:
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


# ============================================================
# ---- Aufgabe 1: JSON-Dateien einlesen ----
# ============================================================
#
# Im Ordner Spotify_Daten/ liegen eure JSON-Dateien. Jede Datei enthält
# eine Liste von Streams mit Feldern wie ts (Zeitstempel), ms_played
# (Millisekunden gehört), master_metadata_track_name (Songtitel) und
# vielen weiteren.
#
# jsonlite::fromJSON() liest eine einzelne JSON-Datei ein.
# Mit list.files(pattern = "...") lassen sich mehrere Dateien anhand
# eines Musters (regulärer Ausdruck) auf einmal finden.


# (a) Listet alle Audio-Dateien im Ordner "Spotify_Daten" auf, deren
#     Name mit "Streaming_History_Audio_" beginnt und auf ".json" endet.
#     Nutzt list.files() mit pattern = "..." und full.names = TRUE.
#     Speichert das Ergebnis als "audio_files".


audio_files <- list.files("Spotify_Daten",
  pattern    = "^Streaming_History_Audio_.*\\.json$",
  full.names = TRUE
)
audio_files


# (b) Lest zunächst NUR EINE Datei ein (z. B. die erste aus audio_files)
#     mit jsonlite::fromJSON() und schaut sie euch an.
#     Wie viele Spalten gibt es? Welche Spalten haben viele NAs?
#     Hinweis: Manche KI-Tools schlagen automatisch
#     fromJSON(..., flatten = TRUE) vor — probiert aus, ob sich am
#     Ergebnis hier überhaupt etwas ändert, und überlegt warum
#     (Tipp: schaut euch die Struktur mit str() an, bevor ihr flatten
#     verwendet — nicht jede JSON-Datei braucht es).


eine_datei <- fromJSON(audio_files[1])
head(eine_datei)
# Die Struktur ist bereits flach (keine verschachtelten Listen-Spalten) -
# flatten = TRUE würde hier nichts verändern, ist aber ein üblicher
# KI-Vorschlag, den man erst prüfen sollte, statt ihn blind zu übernehmen.


# (c) Lest jetzt ALLE Dateien aus audio_files ein und führt sie zu
#     einem einzigen Datensatz zusammen. Nutzt dafür
#     purrr::map_dfr(audio_files, ~ as_tibble(fromJSON(.x))).
#     Speichert das Ergebnis als "spotify_raw".


spotify_raw <- audio_files %>%
  map_dfr(~ as_tibble(fromJSON(.x)))

nrow(spotify_raw)




# ============================================================
# ---- Aufgabe 2: Warum aufgeteilte Dateien keine Sonderbehandlung brauchen ----
# ============================================================
#
# Spotifys Export begrenzt die Größe jeder Datei. Ein Jahr mit vielen
# Streams wird deshalb an einer beliebigen Stelle "zerschnitten" und in
# einer weiteren Datei fortgesetzt.


# (a) Überprüft das selbst: Bestimmt für jede Datei den ersten und den
#     letzten Zeitstempel (min(ts) und max(ts)) und vergleicht
#     aufeinanderfolgende Dateien. (ts ist ein Zeichenkettenfeld,
#     alphabetisch sortieren funktioniert hier trotzdem, weil das Format
#     ISO 8601 ist: "JJJJ-MM-TTTHH:MM:SSZ").
#     Was fällt euch auf?


zeitraeume <- map_dfr(audio_files, function(datei) {
  inhalt <- fromJSON(datei)
  tibble(datei = basename(datei), von = min(inhalt$ts), bis = max(inhalt$ts))
})

arrange(zeitraeume, von)
# Die Dateien schließen zeitlich aneinander an - die Aufteilung ist rein
# technisch und hat keine inhaltliche Bedeutung.


# (b) Prüft, ob die Gesamtzeilenzahl von spotify_raw (aus Aufgabe 1c)
#     der Summe der einzelnen Dateilängen entspricht.
#     Fazit: Sobald alle Dateien zusammengeführt sind und wir "year"
#     später aus dem Zeitstempel selbst ableiten (nicht aus dem
#     Dateinamen), braucht es keine weitere Sonderbehandlung.


sum(map_int(audio_files, ~ nrow(fromJSON(.x))))
nrow(spotify_raw)
# Beide Zahlen stimmen überein - keine Zeilen gehen beim Zusammenführen
# verloren.




# ============================================================
# ---- Aufgabe 3: Datenbereinigung ----
# ============================================================
#
# spotify_raw enthält noch einige Probleme:
#   - die audiobook_*-Spalten sind oft komplett leer
#   - Podcast-Episoden haben keinen Songtitel/Interpreten
#   - es kann exakte Duplikate geben
#   - Zeilen mit ms_played == 0 sind fehlgeschlagene oder sofort
#     übersprungene Streams, keine echten Hördaten
#   - ts ist noch eine Zeichenkette, kein Datumsformat


# (a) Entfernt die audiobook_*-Spalten sowie ip_addr und
#     offline_timestamp (für die Analyse nicht benötigt).
#     Tipp: select(-starts_with("audiobook_"), -ip_addr, -offline_timestamp)

# (b) Erstellt eine neue Spalte "content_type", die "music" enthält,
#     wenn spotify_track_uri nicht NA ist, "podcast", wenn
#     spotify_episode_uri nicht NA ist, sonst NA.
#     Tipp: case_when()

# (c) Entfernt exakte Duplikatzeilen mit distinct().

# (d) Filtert Zeilen mit ms_played > 0 heraus. Begründet in einem
#     Kommentar, warum das sinnvoll ist.

# (e) Wandelt ts mit lubridate::ymd_hms(ts, tz = "UTC") in ein
#     echtes Zeitformat um und erstellt daraus folgende Spalten:
#       date           - nur das Datum (as_date())
#       year           - Jahr (year())
#       month          - Monat als Faktor mit Label (month(..., label = TRUE))
#       wday           - Wochentag als Faktor mit Label
#                        (wday(..., label = TRUE, week_start = 1))
#       hour           - Stunde (hour())
#       is_weekend     - TRUE für Samstag/Sonntag
#       minutes_played - ms_played / 60000

# (f) Benennt master_metadata_track_name in track_name,
#     master_metadata_album_artist_name in artist_name und
#     master_metadata_album_album_name in album_name um.
#     Speichert das Endergebnis als "spotify_clean".

# Lösung (a)-(f):
spotify_clean <- spotify_raw %>%
  # (a) leere/nicht benötigte Spalten entfernen
  select(-starts_with("audiobook_"), -ip_addr, -offline_timestamp) %>%
  # (b) content_type ableiten
  mutate(
    content_type = case_when(
      !is.na(spotify_track_uri) ~ "music",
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




# ============================================================
# ---- Aufgabe 4: Validierung und Speichern ----
# ============================================================


# (a) Schaut euch spotify_clean mit glimpse() an. Prüft mit
#     range(spotify_clean$date), ob der Zeitraum zu eurer Nutzung
#     passt.


glimpse(spotify_clean)
range(spotify_clean$date)


# (b) Berichtet, wie viele Zeilen bei jedem Bereinigungsschritt
#     entfernt wurden (roh -> nach distinct() -> nach dem
#     ms_played-Filter). Das wird später Teil eures Datenkapitels.


n_raw <- nrow(spotify_raw)
n_distinct_ <- spotify_raw %>%
  distinct() %>%
  nrow()
n_final <- nrow(spotify_clean)

tibble(
  schritt = c("roh", "nach distinct()", "nach ms_played > 0"),
  zeilen  = c(n_raw, n_distinct_, n_final)
)


# (c) Speichert spotify_clean als CSV unter "data/spotify_clean.csv"
#     (write_csv()). Ab jetzt arbeitet ihr mit dieser Datei weiter.


write_csv(spotify_clean, "data/spotify_clean.csv")




# ============================================================
# TEIL B — Analyse: Wochenend- vs. Wochentagseffekt über die Jahre
# ============================================================
#
# Forschungsfrage: Ist die tägliche Hörzeit am Wochenende anders als
# unter der Woche, und hat sich dieser Effekt über die Jahre verändert?


# ---- Datensatz laden ----
#
# Ladet den in Aufgabe 4c gespeicherten Datensatz.
#
# month und wday werden hier direkt aus date neu abgeleitet, weil
# beim Speichern als CSV (Aufgabe 4c) aus den geordneten Faktoren
# einfache Zeichenketten werden.

spotify_clean <- read_csv("data/spotify_clean.csv") %>%
  mutate(
    wday  = wday(date, label = TRUE, week_start = 1),
    month = month(date, label = TRUE)
  )


# ============================================================
# ---- Aufgabe 5: Tagespanel erstellen ----
# ============================================================
#
# Für die Regressionsmodelle unten aggregieren wir die einzelnen
# Streams auf Tagesebene (eine Zeile pro Kalendertag). Achtung dabei:
# Tage, an denen gar kein Stream stattfand, tauchen im Rohdatensatz
# gar nicht erst auf. Ohne Gegenmaßnahme würden solche Tage beim
# group_by(date) %>% summarise() einfach fehlen, statt korrekt mit
# 0 Minuten gezählt zu werden.


# (a) Filtert spotify_clean auf content_type == "music", gruppiert
#     nach date und berechnet je Tag total_minutes (Summe von
#     minutes_played) und n_streams (Anzahl Streams, n()).
#     Speichert das Ergebnis als "daily_panel".



# (b) Schließt Lücken (Tage ohne Stream) mit tidyr::complete():
#       complete(date = seq(min(date), max(date), by = "day"),
#                fill = list(total_minutes = 0, n_streams = 0))
#     Prüft mit nrow(daily_panel), ob sich die Zeilenzahl verändert
#     hat.



# (c) Erstellt folgende Zusatzspalten in daily_panel:
#       year       - Jahr (year(date))
#       year_c     - year, um den Mittelwert zentriert (year - mean(year));
#                    das macht spätere Interaktionsterme interpretierbar
#       month      - Monat als Faktor mit Label
#       wday       - Wochentag als Faktor mit Label (week_start = 1)
#       is_weekend - TRUE für Samstag/Sonntag



# (d) Validiert: Entspricht nrow(daily_panel) der Anzahl Tage zwischen
#     min(date) und max(date) (inklusive)? Nutzt dafür
#     as.numeric(max(date) - min(date)) + 1.




# ============================================================
# ---- Aufgabe 6: Deskriptive Statistik (Tabelle 1) ----
# ============================================================
#
# modelsummary::datasummary() aus Übung 4 eignet sich auch hier,
# um total_minutes und n_streams getrennt nach is_weekend
# darzustellen.


# (a) Erstellt eine Tabelle 1 mit datasummary():
#       total_minutes + n_streams ~ is_weekend * (Mean + SD + Median)
#     Was fällt euch beim Vergleich Wochentag vs. Wochenende auf?




# ============================================================
# ---- Aufgabe 7: Visualisierungen ----
# ============================================================


# (a) Heatmap: durchschnittliche Hörminuten nach Stunde und Wochentag.
#     Nutzt spotify_clean (gefiltert auf content_type == "music"),
#     gruppiert nach wday und hour, berechnet den Mittelwert von
#     minutes_played und stellt das Ergebnis mit geom_tile() dar
#     (x = hour, y = wday, fill = Ø Minuten).



# (b) Zeittrend: Gesamte Hörzeit (in Stunden) pro Jahr als Balkendiagramm
#     (geom_col()), berechnet aus daily_panel.



# (c) Boxplot: log(total_minutes + 1) getrennt nach is_weekend
#     (geom_boxplot()). Unterscheiden sich die Verteilungen sichtbar?




# ============================================================
# ---- Aufgabe 8: Regressionsmodelle (Tabelle 2) ----
# ============================================================
#
# Genau wie in Übung 6 bauen wir eine Sequenz genesteter Modelle auf,
# um zu sehen, wie sich der is_weekend-Koeffizient verändert, wenn
# weitere Variablen hinzukommen.


# (a) Schätzt vier Modelle auf daily_panel und speichert sie als
#     modell1 bis modell4:
#
#       modell1: log(total_minutes + 1) ~ is_weekend
#       modell2: log(total_minutes + 1) ~ is_weekend + year_c
#       modell3: log(total_minutes + 1) ~ is_weekend + year_c + month
#       modell4: log(total_minutes + 1) ~ is_weekend * year_c



# (b) Stellt alle vier Modelle mit modelsummary() nebeneinander dar
#     (stars = TRUE, gof_map = c("nobs", "r.squared", "adj.r.squared")).



# (c) Vergleicht coef(modell1)["is_weekendTRUE"] mit
#     coef(modell2)["is_weekendTRUE"]. Verändert sich der Koeffizient
#     stark oder kaum? Was bedeutet das inhaltlich (Kommentar)?



# (d) Lest den Interaktionskoeffizienten is_weekendTRUE:year_c aus
#     modell4 ab. Ist er groß/signifikant? Was würde das bedeuten,
#     wenn ja bzw. wenn nein (Kommentar)?

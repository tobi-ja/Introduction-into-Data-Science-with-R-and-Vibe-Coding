# ============================================================
# Übung 7: Versionskontrolle mit Git, GitHub und Copilot
# Datum: 22.06.2026
# ============================================================
#
# Bisher habt ihr eure Skripte lokal gespeichert und vermutlich Dateien
# wie "uebung_06_v2_final.R" oder "uebung_06_FINAL_FINAL.R" angelegt,
# wenn ihr etwas Neues ausprobieren wolltet. Versionskontrolle löst
# genau dieses Problem: Git speichert den gesamten Verlauf eurer
# Änderungen, sodass ihr jederzeit zurückspringen, Änderungen vergleichen
# und mit anderen zusammenarbeiten könnt — ohne Dateien zu duplizieren.
#
# GitHub ist die Plattform, auf der diese Git-Repositories online
# gespeichert werden. Über GitHub Education erhaltet ihr außerdem
# kostenlosen Zugriff auf GitHub Copilot, einen KI-Assistenten, der
# euch beim Schreiben von Code direkt in RStudio unterstützt.
#
# Diese Übung hat KEINEN angewandten KI-Block. Es geht ausschließlich
# um die Werkzeuge: Git, GitHub und das Einrichten von Copilot.
# Ab dieser Übung wird erwartet, dass ihr jede neue Übung committet.
#
# Lernziele:
#   - Verstehen, warum Versionskontrolle für reproduzierbare Forschung wichtig ist
#   - Ein GitHub-Education-Konto anlegen
#   - Ein RStudio-Projekt mit Git-Unterstützung einrichten (usethis::use_git())
#   - Ein lokales Repository mit einem GitHub-Repository verbinden
#     (Personal Access Token + usethis::use_github())
#   - Bestehende Dateien (Datensatz, Übungen 1-6) rückwirkend in
#     sinnvollen, einzelnen Commits versionieren
#   - GitHub Copilot in RStudio aktivieren und einmal ausprobieren
#   - Ein aussagekräftiges README.md für das Projekt schreiben
#
# ============================================================


# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("usethis")
# install.packages("gitcreds")

library(usethis)
library(gitcreds)


# ============================================================
# ---- Aufgabe 1: Warum Versionskontrolle? ----
# ============================================================
#
# Stellt euch vor, ihr arbeitet seit drei Wochen an eurer Bachelorarbeit-
# Analyse. Gestern lief alles, heute funktioniert nichts mehr — und ihr
# wisst nicht mehr, welche Zeile ihr verändert habt.
#
# Git löst genau dieses Problem: Jede gespeicherte Version eures Codes
# (ein "Commit") wird dauerhaft archiviert. Ihr könnt jederzeit zu einer
# früheren Version zurückkehren, Unterschiede zwischen Versionen ansehen,
# und mehrere Personen können gleichzeitig am selben Projekt arbeiten,
# ohne sich gegenseitig Dateien zu überschreiben.



# ============================================================
# ---- Aufgabe 2: GitHub-Account und GitHub Education ----
# ============================================================
#
# Diese Schritte finden im Browser statt, nicht in R. Hakt sie ab,
# sobald ihr sie erledigt habt (ändert [ ] zu [x] als Kommentar).

# (a) [ ] Erstellt einen GitHub-Account mit eurer Uni-E-Mail-Adresse
#         unter https://github.com/join (falls noch nicht vorhanden).

# (b) [ ] Beantragt den kostenlosen "GitHub Student Developer Pack" unter
#         https://education.github.com/pack — verifiziert euch mit eurem
#         Studierendenausweis bzw. eurer Uni-E-Mail. Das schaltet u.a.
#         GitHub Copilot kostenlos frei.

#         Merkt euch euren GitHub-Benutzernamen — ihr braucht ihn gleich.




# ============================================================
# ---- Aufgabe 3: RStudio-Projekt anlegen und Git initialisieren ----
# ============================================================
#
# Git und usethis arbeiten am besten innerhalb eines RStudio-Projekts
# (.Rproj-Datei). Ein Projekt bündelt alle Dateien eures Kurses in
# einem festen Arbeitsverzeichnis.
#
# Falls ihr noch kein .Rproj für diesen Kursordner habt:
#   File > New Project... > Existing Directory > [diesen Ordner wählen]
#
# usethis::use_git() initialisiert danach ein lokales Git-Repository
# im aktuellen Projektverzeichnis (entspricht "git init" im Terminal)
# und bietet an, den ersten Commit für euch zu erstellen.

# (a) Öffnet (oder erstellt) ein RStudio-Projekt für diesen Kursordner.
#     Prüft mit usethis::proj_get(), dass ihr im richtigen Verzeichnis seid.



# (b) Initialisiert Git mit usethis::use_git(). Bestätigt die vorgeschlagenen Schritte



# (c) Prüft den Status eures Repositories mit usethis::git_sitrep().
#     Was zeigt die Ausgabe an (Branch, Remote, uncommittete Dateien)?




# ============================================================
# ---- Aufgabe 4: Mit GitHub verbinden (Personal Access Token) ----
# ============================================================
#
# Um von RStudio aus auf GitHub pushen zu können, braucht ihr einen
# Personal Access Token (PAT) — ein passwortähnlicher Schlüssel, den
# ihr statt eures GitHub-Passworts verwendet.
#
# usethis::create_github_token() öffnet die passende GitHub-Seite im
# Browser mit den richtig vorausgewählten Berechtigungen (Scopes).
# Kopiert den erzeugten Token (er wird nur EINMAL angezeigt!) und
# speichert ihn lokal mit gitcreds::gitcreds_set().

# (a) Erstellt einen Personal Access Token mit usethis::create_github_token().
#     Kopiert den Token aus dem Browser.



# (b) Speichert den Token lokal mit gitcreds::gitcreds_set().
#     Fügt den kopierten Token ein, wenn ihr danach gefragt werdet.



# (c) Erstellt ein NEUES, PRIVATES Repository auf GitHub direkt aus R mit:
#       usethis::use_github(private = TRUE)
#     Wählt einen aussagekräftigen Namen, z. B. "ds-r-sose26-nachname".
#     WICHTIG: Wählt private = TRUE — eure Abgaben sind nicht öffentlich!




# ============================================================
# ---- Aufgabe 5: Bestehende Dateien rückwirkend committen ----
# ============================================================
#
# Euer Projektordner enthält bereits den Datensatz und eure Lösungen
# zu den Übungen 1-6 — aber Git weiß davon noch nichts, solange ihr
# diese Dateien nicht "stagt" (zum nächsten Commit vormerkt) und
# committet (dauerhaft im Verlauf speichert).
#
# Ein guter Commit-Verlauf erzählt eine Geschichte: nicht ein riesiger
# Commit mit "alles", sondern mehrere kleine, thematisch sortierte
# Commits. Empfohlene Reihenfolge für euer rückwirkendes Setup:
#
#   1. .gitignore (Projekt-Grundgerüst)
#   2. Datensatz (data/)
#   3. Übungen 1-6 (exercises/)
#   4. Lösungen, falls vorhanden (solutions/)
#
# In RStudio nutzt ihr dafür den "Git"-Tab (oben rechts): Häkchen bei
# den gewünschten Dateien setzen (= stagen), Commit-Message eintippen,
# "Commit" klicken. Alternativ über das Terminal-Pane mit git add/git commit.

# (a) Prüft mit usethis::git_sitrep() oder dem Git-Tab in RStudio, welche
#     Dateien aktuell "untracked" (noch nie versioniert) sind.



# (b) Stagt und committet den Datensatz und die Codes jeweils in einem eigenen
#     Commit. Schreibt eine aussagekräftige Commit-Message im Imperativ,
#     z. B. "Add cleaned Airbnb dataset".





# ============================================================
# ---- Aufgabe 6: Commits zu GitHub pushen ----
# ============================================================
#
# "Push" überträgt eure lokalen Commits zum Remote-Repository auf
# GitHub. Falls ihr in Aufgabe 4 use_github() bereits ausgeführt habt,
# ist die Verbindung (das "Remote") schon eingerichtet.

# (a) Pusht alle lokalen Commits zu GitHub. Über den "Push"-Button im
#     RStudio Git-Tab



# (b) Öffnet euer Repository im Browser und prüft: Sind alle erwarteten
#     Dateien und Commits sichtbar?




# ============================================================
# ---- Aufgabe 8: GitHub Copilot in RStudio aktivieren ----
# ============================================================
#
# Copilot ist ein KI-Autocomplete-Werkzeug, das Code-Vorschläge direkt
# im Editor anzeigt, während ihr schreibt. Voraussetzung: GitHub Student
# Developer Pack (Aufgabe 2) und eine aktuelle RStudio-Version.
#
# Aktivierung (Browser + RStudio, kein R-Code):

# (a) [ ] Prüft unter https://github.com/settings/copilot, dass Copilot
#         für euren Account aktiv ist (über Student Pack freigeschaltet).

# (b) [ ] Aktiviert Copilot in RStudio:
#         Tools > Global Options > Copilot > "Enable GitHub Copilot" anhaken
#         > "Sign in" und im Browser mit eurem GitHub-Account autorisieren.

# (c) Testet Copilot: Schreibt unten einen Kommentar, der beschreibt, was
#     die nächste Zeile tun soll, z. B.
#       # Funktion, die den Mittelwert einer Spalte ohne NA berechnet
#     und drückt danach Enter. Copilot sollte einen Vorschlag einblenden
#     (Tab zum Annehmen, Esc zum Verwerfen).
#     Schreibt als Kommentar darunter: Welchen Vorschlag hat Copilot
#     gemacht? War er korrekt? Habt ihr ihn angenommen oder verändert?

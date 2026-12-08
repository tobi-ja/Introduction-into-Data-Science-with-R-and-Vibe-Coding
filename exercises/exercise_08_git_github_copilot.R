# ============================================================
# Übung 8: GitHub-Verbindung, Commits und Copilot
# Datum: 29.06.2026
# ============================================================
#
# Letzte Woche habt ihr euer erstes RStudio-Projekt angelegt und
# Git lokal initialisiert (usethis::use_git()). Ihr habt also schon
# ein lokales Repository auf eurem Rechner.
#
# Diese Woche verbinden wir dieses lokale Repository mit GitHub,
# versionieren eure bisherigen Kursdateien in thematisch sinnvollen
# Commits und aktivieren zum Schluss GitHub Copilot als
# KI-Autocomplete-Werkzeug direkt in RStudio.
# ============================================================


# Einmalig installieren, falls noch nicht vorhanden:
# install.packages("usethis")
# install.packages("gitcreds")

library(usethis)
library(gitcreds)


# ============================================================
# ---- Aufgabe 1: GitHub-Konto und Student Developer Pack ----
# ============================================================
#
# Diese Schritte finden im Browser statt. Falls ihr sie letzte Woche
# bereits abgehakt habt, überspringt sie und macht bei Aufgabe 2 weiter.
# Hakt ab, sobald ein Schritt erledigt ist .

# (a) [ ] Erstellt einen GitHub-Account mit eurer Uni-E-Mail-Adresse
#         unter https://github.com/join (falls noch nicht vorhanden).
#         Merkt euch euren GitHub-Benutzernamen — ihr braucht ihn
#         später in Aufgabe 3.

# (b) [ ] Beantragt den kostenlosen "GitHub Student Developer Pack"
#         unter https://education.github.com/pack
#         Verifiziert euch mit eurem Studierendenausweis oder eurer
#         Uni-E-Mail. Das schaltet u.a. GitHub Copilot Pro kostenlos frei.

# (c) [ ] Prüft anschließend unter https://github.com/settings/copilot,
#         dass dort "GitHub Copilot is active" steht. Falls die
#         Freischaltung noch aussteht (kann bis zu 24h dauern), macht
#         ihr Aufgabe 7 in der nächsten Übung nach.



# ============================================================
# ---- Aufgabe 2: Personal Access Token (PAT) erstellen ----
# ============================================================
#
# Um von RStudio aus Commits zu GitHub übertragen (= "pushen") zu
# können, braucht ihr einen Personal Access Token (PAT). Das ist ein
# langer Zufallsschlüssel, der statt eures Passworts verwendet wird.
# Er wird nur einmal angezeigt — also sofort kopieren und sicher
# aufbewahren!
#
# Schritt 1: PAT erzeugen
#   Führt den folgenden Befehl aus. Ein Browser-Tab öffnet sich
#   automatisch auf der richtigen GitHub-Seite:

usethis::create_github_token()
#   Im Browser:
#   1. "Note": Gebt dem Token einen sprechenden Namen, z. B. "rstudio-ds-kurs".
#   2. "Expiration": Wählt 90 days (oder "No expiration" für Vereinfachung).
#   3. "Select scopes": Die Häkchen bei "repo", "user" und "workflow"
#      sollten bereits vorausgewählt sein.
#   4. Scrollt ganz nach unten und klickt den grünen Button
#      "Generate token".
#   5. Auf der nächsten Seite seht ihr den Token einmalig (er beginnt
#      mit "ghp_..."). SOFORT kopieren (Klick auf das Kopier-Icon oder
#      Strg+C / Cmd+C).
#      Fügt ihn vorübergehend in einen Texteditor ein, bis ihr ihn
#      in Schritt 2 in R gespeichert habt.

# Schritt 2: Token in RStudio speichern
#   gitcreds::gitcreds_set() speichert den Token im Betriebssystem-
#   Passwortmanager, sodass RStudio ihn bei jedem Push automatisch
#   verwendet. Ihr müsst ihn nie wieder von Hand eintippen.

gitcreds::gitcreds_set()

#   In der Konsole erscheint die Frage:
#     ? Enter password or token:
#   Fügt den kopierten Token ein (der Text wird nicht angezeigt, das
#   ist normal) und drückt Enter.
#   Erwartete Ausgabe:
#     -> Adding new credentials...
#     -> Removing credentials from cache...
#     -> Done.

# (a) Prüft mit gitcreds::gitcreds_get(), ob der Token korrekt gespeichert
#     wurde. In der Ausgabe sollte euer GitHub-Benutzername erscheinen
#     (das Passwortfeld wird aus Sicherheitsgründen maskiert).

gitcreds::gitcreds_get()


# ============================================================
# ---- Aufgabe 3: Repository auf GitHub anlegen ----
# ============================================================
#
# Ihr erstellt jetzt ein neues, leeres Repository auf GitHub im Browser.
# Wichtig: Wählt "Private"
#
# Schritt-für-Schritt im Browser:
#   1. Loggt euch ein unter https://github.com
#   2. Klickt oben rechts auf das "+" Icon → "New repository"
#   3. Repository name: Wählt einen sprechenden Namen, z. B.
#        r-sose26-nachname
#      (Kleinbuchstaben, Bindestriche statt Leerzeichen, kein Umlaut)
#   4. Description (optional): z. B.
#        Kursunterlagen Introduction into Data Science with R, SoSe 26
#   5. Sichtbarkeit: wählt PRIVATE 
#   6. Häkchen bei "Add a README file" setzen — das erzeugt einen
#      ersten Commit, damit das Repository sofort geklont werden kann.
#   7. Klickt den grünen Button "Create repository".
#
# Das Repository ist jetzt auf GitHub angelegt. Jetzt die Clone-URL kopieren:
#   8. Grüner Button "Code" (oben rechts auf der Repo-Seite) →
#      Reiter "HTTPS" auswählen → URL kopieren (z. B.
#      https://github.com/maxmuster/ds-r-sose26-muster.git)
#



# ============================================================
# ---- Aufgabe 4: Repository in RStudio klonen ----
# ============================================================
#
# "Klonen" bedeutet: das Repository von GitHub auf euren Rechner
# herunterladen und gleichzeitig ein neues RStudio-Projekt dafür
# anlegen. Danach ist die Verbindung zwischen lokalem Ordner und
# GitHub dauerhaft eingerichtet.
#
# Schritt-für-Schritt in RStudio:
#   1. File (Menüleiste) → New Project…
#   2. Klickt "Version Control"
#   3. Klickt "Git"
#   4. Repository URL: fügt die HTTPS-URL aus Aufgabe 3 ein
#        (z. B. https://github.com/maxmuster/ds-r-sose26-muster.git)
#   5. Project directory name: wird automatisch aus der URL befüllt —
#      so lassen.
#   6. Create project as subdirectory of: wählt einen sinnvollen
#      Speicherort (z. B. Desktop oder Dokumente).
#   7. Klickt "Create Project".
#   8. RStudio startet neu und öffnet das neue Projekt. Oben rechts
#      solltet ihr jetzt den "Git"-Tab sehen.
#
# Falls RStudio nach Benutzername und Passwort fragt:
#   → Benutzername: euer GitHub-Benutzername
#   → Passwort: der PAT aus Aufgabe 2 (nicht euer GitHub-Passwort!)

# (a) Prüft mit usethis::proj_get(), dass ihr im neuen geklonten
#     Projektordner seid (nicht noch im alten Ordner von letzter Woche).



# (b) Prüft mit usethis::git_sitrep() den Repository-Status.
#     Was zeigt die Ausgabe? Notiert insbesondere:
#     - Branch (sollte "main" sein)
#     - Remote (sollte auf eure GitHub-URL zeigen)




# ============================================================
# ---- Aufgabe 5: Kursdateien kopieren und committen ----
# ============================================================
#
# Das geklonte Repository enthält bisher nur die README-Datei.
# Ihr kopiert jetzt eure bisherigen Kursdateien (Datensatz, Übungen,
# Lösungen) aus dem alten Projektordner in den neuen geklonten Ordner
# und versioniert sie in thematisch sortierten Commits.
#
# Schritt 1 — Dateien kopieren (nicht in R, sondern im Datei-Explorer):
#   Mac: Finder öffnen → alten Kursordner navigieren
#   Windows: Datei-Explorer öffnen → alten Kursordner navigieren
#
#   Folgende Ordner/Dateien in den NEUEN geklonten Projektordner kopieren:
#     data/      → enthält airbnb_europe.csv
#     exercises/ → enthält eure Übungsdateien 1-7 (+ diese Datei, wenn fertig)
#     solutions/ → enthält eure Lösungen 1-6 (falls vorhanden)
#
#   NICHT kopieren:
#     Rplots.pdf      → zufälliger Plot-Output (kein sinnvoller Inhalt)

# Schritt 2 — Git-Tab in RStudio:
#
#   Den Git-Tab findet ihr im oberen rechten Panel in RStudio
#   (neben "Environment", "History" usw.).
#
#   Datei-Symbole im Git-Tab:
#     Gelbes ? → "untracked" (neue Datei, die Git noch nicht kennt)
#     Blaues M  → "modified" (bereits bekannte Datei, die geändert wurde)
#     Grünes A  → "staged" (zur Aufnahme in den nächsten Commit vorgemerkt)
#
#   Eine Datei stagen (= für den nächsten Commit vormerken):
#     Haken setzen in der Checkbox links neben dem Dateinamen in der
#     "Staged"-Spalte.
#
#   Einen Commit erstellen:
#     1. Klickt den Button "Commit" im Git-Tab.
#     2. Ein neues Fenster öffnet sich: links die geänderten Dateien,
#        rechts oben ein Textfeld für die Commit-Message.
#     3. Schreibt die Commit-Message (kurz, im Imperativ, auf Englisch,
#        z. B. "Add cleaned Airbnb dataset").
#     4. Klickt den Button "Commit".
#     5. Fenster mit Bestätigung erscheint → schließen.

# (a) Erstellt die folgenden Commits in dieser Reihenfolge:
#
#     Commit 1: Stagt NUR den Ordner data/
#               Commit-Message: "Add cleaned Airbnb dataset"
#
#     Commit 2: Stagt NUR den Ordner exercises/
#               Commit-Message: "Add exercises 1-7"
#
#
#     WICHTIG: Nicht alles auf einmal stagen! Ein Commit pro Thema
#     macht den Verlauf lesbar ,genau das ist der Sinn von Git.




# ============================================================
# ---- Aufgabe 6: Commits zu GitHub pushen ----
# ============================================================
#
# "Pushen" überträgt eure lokalen Commits zu GitHub. Das Remote-
# Repository (auf GitHub) ist dabei der "Spiegel" eures lokalen Repos.
#
# (a) Klickt im Git-Tab auf den grünen Pfeil nach oben ("Push").
#     Alternativ im Terminal-Pane:
#       git push
#
#     Falls RStudio nach Zugangsdaten fragt:
#       Benutzername: euer GitHub-Benutzername
#       Passwort: der PAT aus Aufgabe 2

# (b) Öffnet euer Repository im Browser (github.com/<benutzername>/<repo-name>)
#     und prüft:
#     [ ] Die Ordner data/, exercises/ und ggf. solutions/ sind sichtbar
#     [ ] Die Commit-Nachrichten erscheinen in der Commit-Liste
#     [ ] Das Repository ist auf "Private" gesetzt (kein öffentliches Schlosssymbol)



# ============================================================
# ---- Aufgabe 7: GitHub Copilot in RStudio aktivieren ----
# ============================================================
#
# GitHub Copilot ist ein KI-Autocomplete-Werkzeug, das direkt im
# RStudio-Editor Code-Vorschläge einblendet, während ihr schreibt.
# Voraussetzung: GitHub Student Developer Pack (Aufgabe 1).
#
# Schritt 1 — Im Browser prüfen, dass Copilot aktiv ist:
#   [ ] Öffnet https://github.com/settings/copilot
#       Dort sollte "GitHub Copilot is active" stehen.
#       Falls nicht: wartet bis zu 24h nach der Student-Pack-Beantragung.

# Schritt 2 — Copilot in RStudio aktivieren:
#   1. Klickt in der Menüleiste auf "Tools" → "Global Options…"
#   2. In der linken Seitenleiste scrollt nach unten und klickt auf "Copilot"
#      (ganz unten, unter "Code")
#   3. Setzt den Haken bei "Enable GitHub Copilot"
#   4. Klickt den Button "Sign In"
#   5. Ein Browser-Fenster öffnet sich: klickt "Authorize GitHub Copilot Plugin"
#      und bestätigt mit eurem GitHub-Passwort falls nötig.
#   6. Wechselt zurück zu RStudio — dort sollte jetzt stehen:
#        "Connected as [euer-github-benutzername]"
#   7. Klickt "OK", um die Optionen zu schließen.


# Schritt 3 — Copilot testen:
#   Öffnet diese Datei (oder eine beliebige .R-Datei) im Editor.
#   Schreibt auf einer neuen Zeile einen deutschen Kommentar, der
#   beschreibt, was die nächste Zeile Code tun soll. Zum Beispiel:

# Funktion, die den Mittelwert einer Spalte ohne fehlende Werte berechnet

#   Drückt Enter und wartet 1-2 Sekunden. Copilot blendet einen
#   Vorschlag grau ein.
#     Tab        → Vorschlag übernehmen
#     Esc        → Vorschlag ablehnen
#     Alt+]      → nächsten Vorschlag anzeigen
#     Alt+[      → vorherigen Vorschlag anzeigen


# ============================================================
# ---- Vorbereitung auf Übung 9: Spotify-Daten anfordern ----
# ============================================================
#
# In Übung 9 analysiert ihr eure persönlichen Spotify-Streaming-Daten.
# Spotify stellt diese Daten auf Anfrage zur Verfügung
#
# Schritt-für-Schritt im Browser:
#   1. Loggt euch unter https://www.spotify.com ein (mit eurem
#      Spotify-Account).
#   2. Navigiert zu:
#        https://www.spotify.com/de/account/privacy/
#   3. Scrollt auf der Seite nach unten bis zum Abschnitt
#      "Lade deine Daten herunter".
#   4. Klickt auf "Erweiterte Streaming-Verlaufsdaten anfordern"
#      (nicht "Kontodaten" — diese enthalten keine Hörverlaufsdaten).
#      Der erweiterte Verlauf umfasst alle Songs, Podcasts und
#      Künstler, die ihr je gehört habt.
#   5. Bestätigt die Anfrage per E-Mail (Spotify schickt euch einen
#      Bestätigungslink).
#   6. Ihr erhaltet die Daten als ZIP-Datei per E-Mail, sobald sie
#      bereit sind (in der Regel innerhalb von 30 Tagen).



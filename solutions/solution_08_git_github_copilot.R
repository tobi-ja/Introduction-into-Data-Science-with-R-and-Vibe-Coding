# ============================================================
# Lösung 8: GitHub-Verbindung, Commits und Copilot
# Datum: 29.06.2026
# ============================================================
#
# Hinweis für Korrektur:
#   Git/GitHub-Zustand ist account-spezifisch. Es gibt keine einzige
#   "richtige" Ausgabe — diese Lösung zeigt einen vollständigen,
#   plausiblen Durchlauf mit Beispiel-Benutzername "musterstudent"
#   und erwarteten Konsolenausgaben zur Orientierung.
#
# Was bei der Korrektur geprüft werden sollte:
#   [ ] Repository ist auf "Private" gesetzt
#   [ ] Mindestens 3 thematische Commits (kein einzelner "alles hinzugefügt")
#   [ ] .RData und .Rhistory sind NICHT committet (stehen in .gitignore)
#   [ ] Rplots.pdf ist NICHT committet
#
# ============================================================

library(usethis)
library(gitcreds)


# ============================================================
# ---- Aufgabe 1: GitHub-Konto und Student Developer Pack ----
# ============================================================

# (a) [x] GitHub-Account mit Uni-E-Mail erstellt: github.com/musterstudent-uni
# (b) [x] GitHub Student Developer Pack beantragt (education.github.com/pack)
# (c) [x] github.com/settings/copilot zeigt "GitHub Copilot is active"


# ============================================================
# ---- Aufgabe 2: Personal Access Token (PAT) erstellen ----
# ============================================================

usethis::create_github_token()
# -> öffnet github.com/settings/tokens/new mit vorausgewählten Scopes
#    (repo, user, workflow). Token nach Erstellung sofort kopieren.

gitcreds::gitcreds_set()
#> ? Enter password or token: [Token eingefügt]
#> -> Adding new credentials...
#> -> Removing credentials from cache...
#> -> Done.

# (a)
gitcreds::gitcreds_get()
#> <gitcreds>
#>   protocol: https
#>   host    : github.com
#>   username: musterstudent-uni
#>   password: <-- hidden -->


# ============================================================
# ---- Aufgabe 3: Repository auf GitHub anlegen ----
# ============================================================

# Schritte im Browser (Protokoll):
#   1. github.com → "+" → "New repository"
#   2. Name: r-sose26-musterstudent
#   3. Sichtbarkeit: Private (✓)
#   4. "Add a README file": angehakt (✓)
#   5. "Create repository" geklickt
#   6. Clone-URL kopiert (grüner "Code"-Button → HTTPS):
#      https://github.com/musterstudent-uni/r-sose26-musterstudent.git


# ============================================================
# ---- Aufgabe 4: Repository in RStudio klonen ----
# ============================================================

# Schritte in RStudio (Protokoll):
#   File → New Project → Version Control → Git
#   Repository URL: https://github.com/musterstudent-uni/r-sose26-musterstudent.git
#   Subdirectory: ~/Documents/
#   → Create Project

# (a)
usethis::proj_get()
#> [1] "/Users/musterstudent/Documents/r-sose26-musterstudent"

# (b)
usethis::git_sitrep()
#> ── Git status ──────────────────────────────────────────────────────────────────
#> Local repo: /Users/musterstudent/Documents/r-sose26-musterstudent
#> HEAD: 1a2b3c4 Initial commit (README)
#> Remote: origin
#>   url: https://github.com/musterstudent-uni/r-sose26-musterstudent.git
#>   (ahead 0, behind 0)
#
#   Wichtige Punkte in der Ausgabe:
#   - Branch ist "main"
#   - Remote "origin" zeigt auf die eigene GitHub-URL (Verbindung steht)


# ============================================================
# ---- Aufgabe 5: Kursdateien kopieren und committen ----
# ============================================================

# Schritt 1: Datei-Explorer
#   data/ und exercises/ aus dem alten Kursordner in das neue
#   geklonte Projektverzeichnis kopiert.
#   Rplots.pdf wurde NICHT kopiert.

# Schritt 2: Commits über den RStudio Git-Tab

# Commit 1 — Datensatz:
#   Staged: data/ (Haken gesetzt)
#   Commit-Message: "Add cleaned Airbnb dataset"

# Commit 2 — Übungen:
#   Staged: exercises/ (Haken gesetzt)
#   Commit-Message: "Add exercises 1-7"

# Ausgabe von git log --oneline im Terminal-Pane:
#   9f8e7d6 Add exercises 1-7
#   5c4b3a2 Add cleaned Airbnb dataset
#   1a2b3c4 Initial commit  <- von GitHub (README)


# ============================================================
# ---- Aufgabe 6: Commits zu GitHub pushen ----
# ============================================================

# (a) Grüner Pfeil ("Push") im Git-Tab geklickt.
#     Alternativ im Terminal: git push
#     Ausgabe:
#       Enumerating objects: 30, done.
#       Writing objects: 100% (30/30), 3.21 MiB | 2.14 MiB/s, done.
#       To https://github.com/musterstudent-uni/r-sose26-musterstudent.git
#          1a2b3c4..9f8e7d6  main -> main

# (b)
# [x] Ordner data/ und exercises/ sind im Browser sichtbar
# [x] Commit-Nachrichten erscheinen in der Commit-Liste auf GitHub
# [x] Repository ist auf "Private" gesetzt


# ============================================================
# ---- Aufgabe 7: GitHub Copilot in RStudio aktivieren ----
# ============================================================

# Schritt 1
# [x] github.com/settings/copilot zeigt "GitHub Copilot is active"

# Schritt 2
# [x] Tools → Global Options → Copilot → "Enable GitHub Copilot" angehakt
# [x] "Sign In" geklickt, im Browser autorisiert
# [x] RStudio zeigt: "Connected as musterstudent-uni"

# Schritt 3 — Copilot-Demo:
# Funktion, die den Mittelwert einer Spalte ohne fehlende Werte berechnet
mean_no_na <- function(x) {
  mean(x, na.rm = TRUE)
}
# Copilot-Vorschlag: exakt die obige Funktion, mit Tab übernommen.
#
# Hinweis für Korrektur: Copilot-Ausgaben sind nicht deterministisch.
#   Jeder plausible, lauffähige Code-Vorschlag gilt als korrekt.

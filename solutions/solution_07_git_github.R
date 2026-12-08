# ============================================================
# Lösung 7: Versionskontrolle mit Git, GitHub und Copilot
# Datum: 22.06.2026
# ============================================================
#
# Hinweis für Korrektur: Git/GitHub-Zustand ist account-spezifisch.
# Es gibt keine einzige "richtige" Ausgabe — diese Lösung zeigt einen
# vollständigen, plausiblen Durchlauf mit Beispiel-Repo-Namen, Beispiel-
# Commit-Messages und erwarteten Konsolenausgaben zur Orientierung.
#
# ============================================================

library(usethis)
library(gitcreds)


# ============================================================
# ---- Aufgabe 1: Warum Versionskontrolle? ----
# ============================================================
#
# Rein konzeptioneller Einstieg, keine Teilaufgaben — dient als
# Vorbereitung/Motivation für Aufgabe 2-6.


# ============================================================
# ---- Aufgabe 2: GitHub-Account und GitHub Education ----
# ============================================================
#
# (a) [x] GitHub-Account mit Uni-E-Mail erstellt (github.com/join)
# (b) [x] GitHub Student Developer Pack beantragt (education.github.com/pack)
#         Benutzername notiert, z. B. "musterstudent-uni"
#
# Hinweis für Korrektur: Dieser Schritt hat kein R-Äquivalent — es
# reicht, wenn die Checkboxen glaubwürdig abgehakt sind.


# ============================================================
# ---- Aufgabe 3: RStudio-Projekt anlegen und Git initialisieren ----
# ============================================================

# (a)
usethis::proj_get()
#> [1] "/Users/musterstudent/Documents/ds-r-sose26"

# (b)
usethis::use_git()
#> ✔ Initialising Git repo
#> ✔ Adding '.Rhistory', '.RData', '.Rproj.user' to '.gitignore'
#> There are 25 uncommitted files:
#>   * 'data/airbnb_europe.csv'
#>   * 'exercises/exercise_01_starter.qmd'
#>   * ...
#> Is it ok to commit them?
#> 1: Yes
#> Restart R and RStudio now? [Y/n]: Y
# -> einmal mit "Yes" bestätigen, RStudio neu starten

# (c)
usethis::git_sitrep()
#> ── Git status ──────────────────────────────────────────────
#> Branch: main
#> Remote: <none configured yet>
#> Uncommitted files: 25
#
#     Die Ausgabe zeigt den aktuellen Branch (main), dass noch kein
#     Remote (GitHub-Verbindung) existiert, und wie viele Dateien noch
#     nicht committet sind.


# ============================================================
# ---- Aufgabe 4: Mit GitHub verbinden (Personal Access Token) ----
# ============================================================

# (a)
usethis::create_github_token()
#     -> öffnet github.com/settings/tokens/new mit vorausgewählten Scopes
#        (repo, user, workflow). Token nach Erstellung kopieren.

# (b)
gitcreds::gitcreds_set()
#> ? Enter password or token: [Token einfügen]
#> -> Adding new credentials...
#> -> Removing credentials from cache...
#> -> Done.

# (c) Privates Repo direkt aus R erstellen:
usethis::use_github(private = TRUE)
#> ✔ Creating GitHub repository 'musterstudent-uni/ds-r-sose26-musterstudent'
#> ✔ Setting remote 'origin'
#> ✔ Pushing 'main' branch to GitHub and setting remote tracking branch
#> ✔ Opening URL 'https://github.com/musterstudent-uni/ds-r-sose26-musterstudent'
#
#     WICHTIG: private = TRUE nicht vergessen — Übungsabgaben sind
#     nicht öffentlich.


# ============================================================
# ---- Aufgabe 5: Bestehende Dateien rückwirkend committen ----
# ============================================================
#
# Beispielhafte Ausgangslage: ein erster Commit
# ("Initial commit: project setup") existiert bereits, danach sind die
# Ordner data/, exercises/, solutions/, slides/ noch "untracked".
# Zusätzlich liegen im Ordner data-raw/ (Rohdaten) und eine Datei
# Rplots.pdf — diese gehören NICHT ins Repository und sollten über
# .gitignore ausgeschlossen oder einfach nie gestaged werden (gezieltes
# `git add <pfad>` statt `git add -A` bzw. `git add .`).

# (a)
usethis::git_sitrep()
#     Im Terminal alternativ:
#       git status
#> Untracked files:
#>   data/
#>   exercises/
#>   solutions/
#>   slides/
#>   data-raw/            <- NICHT committen (Rohdaten, zu groß/irrelevant)
#>   Rplots.pdf            <- NICHT committen (Zufallsoutput)

# (b) Datensatz und Code (Übungen + Lösungen) jeweils in einem eigenen
#     Commit:
#
#   git add data/
#   git commit -m "Add cleaned Airbnb dataset"
#
#   git add exercises/
#   git commit -m "Add exercises 1-6"
#
#   git add solutions/
#   git commit -m "Add solutions 1-6"
#
#     Begründung: Ein Commit pro Ordner reicht hier, weil alle Übungen
#     1-6 zum gleichen Zeitpunkt rückwirkend hinzugefügt werden — eine
#     feinere Aufteilung pro Übung würde keine zusätzliche Information
#     über den Entstehungsprozess liefern, da sie ja nicht einzeln neu
#     entstanden sind.
#
#     Ergebnis (git log --oneline):
#> a1b2c3d Add solutions 1-6
#> 9f8e7d6 Add exercises 1-6
#> 5c4b3a2 Add cleaned Airbnb dataset
#> fa40531 Initial commit: project setup


# ============================================================
# ---- Aufgabe 6: Commits zu GitHub pushen ----
# ============================================================

# (a)
#   git push
#     (beim allerersten Push ggf. mit Tracking-Branch:
#      git push -u origin main — falls use_github() das nicht schon
#      automatisch erledigt hat)

# (b) Im Browser unter github.com/musterstudent-uni/ds-r-sose26-musterstudent
#     prüfen: data/, exercises/, solutions/ und 4 Commits sichtbar.


# ============================================================
# ---- Aufgabe 8: GitHub Copilot in RStudio aktivieren ----
# ============================================================
#
# (a) [x] Copilot unter github.com/settings/copilot aktiv (Student Pack)
# (b) [x] Copilot in RStudio aktiviert (Tools > Global Options > Copilot,
#         angemeldet mit GitHub-Account)

# (c) Beispiel-Demo:
# Funktion, die den Mittelwert einer Spalte ohne NA berechnet
mean_no_na <- function(x) {
  mean(x, na.rm = TRUE)
}
#     Copilot-Vorschlag (Beispieltranskript): Copilot hat exakt diese
#     Funktion vorgeschlagen. Der Vorschlag war korrekt und wurde
#     unverändert mit Tab übernommen.
#
#     Hinweis für Korrektur: Copilot-Ausgaben sind nicht deterministisch
#     und session-abhängig. Jede plausible, lauffähige Lösung zählt
#     als richtig — es geht nicht um eine exakte Übereinstimmung mit
#     diesem Beispiel.


# ============================================================
# ---- Hinweise für die Korrektur ----
# ============================================================
#
# Häufige Fehler, auf die geachtet werden sollte:
#   - .RData/.Rhistory wurden versehentlich mitcommittet (sollten in
#     .gitignore stehen, das usethis::use_git() automatisch ergänzt)
#   - private = TRUE wurde vergessen -> Repo ist öffentlich
#   - Ein einziger Commit "alles hinzugefügt" statt mehrerer thematischer
#     Commits
#   - Rohdaten (data-raw/) oder altes Material
#     wurden mitcommittet, statt gezielt nur die relevanten Ordner

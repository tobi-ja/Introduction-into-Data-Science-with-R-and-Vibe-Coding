# Introduction into Data Science with R and Vibe Coding

Exercises, solutions and slides from a course taught by Tobias Jansen in the summer semester 2026.
The course material is in **German**.

## Idea

AI tools can write R code. The course is about being able to read, check and correct it.
AI use ("vibe coding") is introduced step by step: students first read and debug curated code,
then write code by hand, then evaluate and correct AI output.
The motto from the introduction slides: *KI ist ein Werkzeug, kein Autopilot.*
(AI is a tool, not an autopilot.)

## Exercises

| No. | Topic | Task | Solution |
|---|---|---|---|
| 1 | Reading and debugging R code | `exercise_01_starter.qmd` | none |
| 2 | Tidyverse | `exercise_02_tidyverse.R` | `solution_02_tidyverse.R` |
| 3 | Visualisation with ggplot2 | `exercise_03_ggplot.R` | `solution_03_ggplot.R` |
| 4 | Descriptive statistics | in the in-class solution | `solution_04_descriptive_stats.R` |
| 5 | Simple OLS regression | `exercise_05_ols_regression.R` | `solution_05_ols_regression.R` |
| 6 | Multiple regression | `exercise_06_multiple_regression.R` | `solution_06_multiple_regression.R` |
| 7 | Git and GitHub | `exercise_07_git_github.R` | `solution_07_git_github.R` |
| 8 | GitHub and Copilot | `exercise_08_git_github_copilot.R` | `solution_08_git_github_copilot.R` |
| 9 | Your Spotify history | `exercise_09_spotify.R` | `solution_09_capstone_spotify.R` |

Tasks are in `exercises/`, solutions in `solutions/`. Files ending in `_in_class.R` are the
versions worked through in class. Some task files also contain worked code.

## Getting started

1. Install [R](https://r-project.org) (4.4 or newer), [RStudio](https://posit.co/download/rstudio-desktop),
   [Quarto](https://quarto.org/docs/get-started) and [Git](https://git-scm.com).
2. Clone this repository and open the `.Rproj` file, so that relative paths work.
3. Install the packages:

```r
install.packages(c("tidyverse", "modelsummary", "broom", "car", "corrplot",
                   "patchwork", "scales", "jsonlite", "usethis", "gitcreds", "webshot2"))
```

Exercise 9 needs your own Spotify export, see [`Spotify_Daten/README.md`](Spotify_Daten/README.md).

## Repository layout

| Folder | Content |
|---|---|
| `slides/` | Quarto slides: course introduction and exercise 1 |
| `exercises/`, `solutions/` | see above |
| `data/` | `airbnb_europe.csv` and the document that builds it |
| `data-raw/airbnb/` | raw city files |
| `plots/` | output folder for saved figures |

## Data

Airbnb listings in ten European cities, from:

Gyódi, K. and Nawaro, Ł. (2021). *Determinants of Airbnb prices in European cities: A spatial
econometrics approach (Supplementary Material)*. Zenodo.
<https://doi.org/10.5281/zenodo.4446043>. Licensed under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

`data/airbnb_europe.csv` is a combined, cleaned and renamed version of the raw files.

## Licence

- R code: [MIT](LICENSE)
- Slides, exercise texts and other teaching material: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)
- Data: CC BY 4.0 by the original authors, see above

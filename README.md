# DS 6335 Final Project – Understanding Missed Clinic Appointments

Individual consulting project: SQL (DuckDB via DBI in R), statistical model formulation,
Git/GitHub reproducibility, and a critical audit of generative-AI use.

## Repository contents

| File | Purpose |
|---|---|
| `Final_project_generate_data.R` | Creates `DS6335_clinic_project.duckdb` (tables: patients, clinics, appointments) |
| `analysis.R` | Runs all Part B SQL queries (read-only) and the Part C `action_log` edits on a fresh copy of the database |
| `report.pdf` | Final report (Sections A–E, SQL appendix, AI use log) |
| `.gitignore` | Excludes `*.duckdb`, temporary files and secrets |

The database file is **not** committed. Regenerate it with the steps below.

## Requirements

- R (4.x) and RStudio
- R packages `DBI` and `duckdb`

```r
install.packages(c("DBI", "duckdb"))
```

## Reproduce everything (exact commands)

1. Clone the repository and open the folder as your working directory
   (in RStudio: *File → Open Project* or `setwd("path/to/this/folder")`).

2. In a **fresh R session**, run:

```r
source("Final_project_generate_data.R")   # creates DS6335_clinic_project.duckdb
source("analysis.R")                      # prints every result with a label
```

Or from a terminal in the project folder:

```bash
Rscript Final_project_generate_data.R
Rscript analysis.R
```

## Notes

- Part B opens the database with `read_only = TRUE`, so the source tables cannot change.
- Part C copies the database to `DS6335_clinic_project_copy.duckdb` (deleted and re-created on each run)
  and does all `CREATE / INSERT / UPDATE / DELETE / ALTER / DROP` work there. The run ends with
  `action_log` dropped and the three source tables still at 2,400 / 6 / 450 rows.
- Analysis population: appointments with status `Completed` or `Missed`; missed = 1 for Missed,
  0 for Completed; `Cancelled` is excluded from the denominator.

## Git workflow used

- `main` – stable branch.
- `analysis-dev` – working branch for the SQL script and report changes.
- Work was committed on `analysis-dev`, then merged into `main` with `git merge --no-ff`
  so the merge commit is visible in the history (`git log --oneline --graph --all`).

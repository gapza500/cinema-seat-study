# Cinema Seat Study

**Would an empty-looking seat map justify cutting an afternoon screening?** In 21 groups where every observed record was selectable, **none** had a comparable later start within 60 minutes. Even the closest match started **110 minutes later**. The practical decision is to keep the schedule until the screening, timing and destination capacity can be verified.

[Desktop portfolio](previews/portfolio.png) · [Mobile](previews/mobile.png) · [Analysis board](previews/whiteboard.png) · [Mobile board](previews/whiteboard-mobile.png) · [Gallery](previews/gallery.png) · [SQLite queries](sql)

[![Thai case study showing why the closest later start falls outside the one-hour window](previews/portfolio.png)](previews/portfolio.png)

## How the comparison works

One group combines records with the same file label, branch name, film, auditorium and displayed start time. It is an analytical grouping. A file label cannot establish a screening date or capture time.

- Start with 3,770 groups from noon to before 18:00 with at least 50 known statuses. The 21 fully selectable groups had complete status coverage.
- Look for the same film at the same branch in another auditorium in the same file, through 23:59. Both groups must have complete status coverage, at least 50 records and a matching seat type and listed price.
- Three groups had a comparable later start. Their nearest gaps were 110, 130 and 420 minutes. These are differences between listed start times. Customer waiting time is unknown.

## What changes when the matching rules get stricter?

[![Seat-map coverage, paired afternoon film comparisons and later starts](previews/whiteboard.png)](previews/whiteboard.png)

**Requiring a venue ID would throw away useful observations.** Of 1,555,655 records before deduplication, 1,161,642 matched the directory, 392,987 had a name without a confirmed ID and 1,026 lacked a name. The time comparison therefore uses exact branch names within a file. The review directory contains eight original codes plus 44 added during reconciliation. Eight of the 52 refer to branded auditoria. These are working identifiers, and the number of physical sites remains unverified.

**The afternoon pattern varies by film.** For each film, match the file label, branch, auditorium, seat type and listed price across 12:00–13:59 and 14:00–17:59. Divide unavailable records by known statuses within each side of the pair. Use the pair’s combined known count as the weight on both sides.

| Film | Pairs | Before 14:00 | From 14:00 | Difference | Difference with ≥50 known per side |
|---|---:|---:|---:|---:|---:|
| Sinners | 277 | 7.92% | 9.91% | +2.00 pp | +1.72 pp |
| Conan | 200 | 14.04% | 14.02% | −0.02 pp | +0.43 pp |

The board shows the four films with the most matched pairs, covering 1,239 of 1,614 pairs. Requiring 50 known statuses per side retains 765 of the 1,239 pairs. Sinners still has a higher unavailable share after 14:00. The small difference for Conan changes sign. Differences use unrounded rates. The unequal windows and changing mix of pairs preclude a causal interpretation. Seat-map status alone cannot establish payment, attendance or lost revenue.

## Inspect the work

[![The board, a sensitivity slide and an aggregate SQLite result](previews/gallery.png)](previews/gallery.png)

| Question | SQL |
|---|---|
| Which records enter the comparison? | [Build temporary views](sql/prepare.sql) |
| How many groups pass each test? | [Screen groups](sql/screen.sql) · [Nearest later start](sql/delays.sql) |
| How do the two windows compare? | [Matched film rates](sql/matched.sql) |
| Which venue names and IDs are covered? | [Directory](sql/directory.sql) · [Reconciliation](sql/registry.sql) · [Label coverage](sql/venues.sql) |

The SQL is available for method review. It requires a local Theater database. Run the preparation script once per read-only SQLite session, then use `:pct = 0` and the `k = 50` row for the screening test. Use `:floor = 1` and `:floor = 50` for the film comparison. The public preview contains aggregate screenshots and code only.

## Project notes

The original 2025 group project collected seat maps and schedules with Node.js and Puppeteer. This portfolio revisits the archived outputs using SQLite, a local query-driven dashboard and an offline case study. The reanalysis, implementation and checks used AI assistance. No live collection is required.

**v36 preview** clarifies the 60-minute test, defines a group and adds a readable mobile board and shows an aggregate directory check alongside the sensitivity analysis. Future revisions will appear at this repository’s main page.

Illustrative photograph by [Elijah Flores, 2016](https://commons.wikimedia.org/wiki/File:Movie_theater_seats_%28Unsplash%29.jpg), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). It does not identify an auditorium in the data. Thai portfolio typography uses [Noto Sans Thai](https://github.com/google/fonts/tree/main/ofl/notosansthai).

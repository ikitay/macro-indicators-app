# Roadmap

What is planned for *Exploring Macroeconomics Through Data*, and why. Done
items move to `changelog.md`.

## Done (2026-12-08)

- GDP levels: GDP in dollars, GDP per person, GDP per person at PPP and real
  GDP per person growth, under "Tamaño y nivel de vida".
- Composition of GDP: investment (gross fixed capital formation), exports and
  imports, under "Composición del PBI", with the "Comercio exterior" card in
  Explorar un país.
- Indicator groups that fold in Explorar un país.

## Next

### Official exchange rate (`PA.NUS.FCRF`)

World Bank, local currency units per US$, period average.

- **Why care:** for Argentina the official rate was far from the rate most
  transactions used under the exchange controls of 2011–2015 and from 2019.
  Shown bare, it misleads students the same way INDEC's CPI did in 2007–2016.
- **Decide first:** how to present it. Options: a note and shading of the
  control periods, as the app does for the provincial CPIs, or a parallel rate
  from another source for Argentina.
- **Also decide:** where it goes in the menus and on what axis. It is a level
  in local currency, so countries cannot be compared directly; a log axis or
  an index (base year = 100) is needed.

### International reserves

World Bank: in US$ (`FI.RES.TOTL.CD`) and in months of imports
(`FI.RES.TOTL.MO`).

- **Why care:** the World Bank has only gross reserves. For Argentina, gross
  and net reserves differ a lot (swaps, bank deposits, IMF loans), and the
  public debate is about net reserves.
- **Decide first:** whether gross reserves with a note are enough, or the app
  needs net reserves for Argentina from the BCRA.
- **Where it goes:** "Sostenibilidad externa", next to the current account and
  FDI. Months of imports compares across countries; dollars does not.

### Full rebuild of the data snapshot

Run `Rscript scripts/prepare_wdi_snapshot.R` with the latest World Bank, IMF
and datos.gob.ar data.

- **Why now:** the series added on 2026-12-08 come from the World Bank's
  November 2026 update; the rest, from October 2026. In some countries GDP
  growth and per-person growth may not quite match until a full rebuild.
- **When:** after the course ends. A rebuild changes values students used in
  the graded assignment and in `docs/consigna/datos_app_8_paises.xlsx`.
- **Check after the rebuild:** the tests that pin real values (e.g.
  `test-levels.R`, the Desafíos answer keys in `R/challenges_data.R`), and the
  assignment workbook.
- **Network:** the build needs `databankfiles.worldbank.org`, `www.imf.org`
  and `apis.datos.gob.ar` (the "macro-indicators-app" cloud environment allows
  them).

### README: bslib version

The app calls `bslib::navbar_options()`, which needs bslib 0.9 or later.
Distribution packages (e.g. Debian's r-cran-bslib 0.6) are too old: add the
minimum version to the Quick Start install line.

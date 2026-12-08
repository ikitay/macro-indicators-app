# Size of the economy and standard of living: the GDP levels behind the rates

test_that("the new series are in the snapshot, the GDP in miles de millones de US$", {
  ar <- macro_df[macro_df$iso2c == "AR" & macro_df$year == 2023, ]
  expect_gt(ar$gdp_usd, 300)      # Argentina: hundreds of miles de millones
  expect_lt(ar$gdp_usd, 2000)
  # GDP per person = GDP / population, up to the World Bank's rounding
  expect_equal(ar$gdp_usd * 1e9 / ar$population, ar$gdp_pc_usd, tolerance = 0.01)
  expect_gt(ar$gdp_pc_ppp, ar$gdp_pc_usd)  # prices in Argentina are lower than in the US
  us <- macro_df[macro_df$iso2c == "US" & macro_df$year == 2023, ]
  expect_gt(us$gdp_usd, 20000)
  # Per-person growth is about GDP growth minus population growth
  for (v in c("gdp_usd", "gdp_pc_usd", "gdp_pc_ppp", "gdp_pc_growth"))
    expect_gt(sum(!is.na(macro_df[[v]])), 6000, label = v)
})

test_that("values are written with their unit, as in Argentina", {
  expect_equal(fmt_value(646.2, "gdp_usd"), "US$ 646 mil millones")
  expect_equal(fmt_value(27360, "gdp_usd"), "US$ 27,4 billones")
  expect_equal(fmt_value(13731.4, "gdp_pc_usd"), "US$ 13.731")
  expect_equal(fmt_value(27230, "gdp_pc_ppp"), "US$ 27.230 (PPA)")
  expect_equal(fmt_value(2.345, "inflation"), "2,35 %")
  expect_equal(fmt_value(NA, "gdp_usd"), "s/d")
  expect_equal(var_kind("gdp_usd"), "level")
  expect_equal(var_kind("gdp_pc_growth"), "growth")
  expect_equal(var_kind("inflation"), "rate")
})

test_that("Compare Countries indexes dollar amounts and chains per-person growth", {
  testServer(compare_countries_server, args = list(data = reactive(macro_df)), {
    session$setInputs(countries = "AR", variable = "gdp_pc_ppp", year_range = c(2000, 2010),
                      display_mode = "indexed", base_year = 2000, show_crisis = FALSE,
                      smooth_lines = FALSE, show_table = FALSE)
    df <- plot_data()
    expect_equal(df$val[df$year == 2000], 100)
    expect_equal(df$val[df$year == 2010],
                 100 * snap("Argentina", 2010, "gdp_pc_ppp") / snap("Argentina", 2000, "gdp_pc_ppp"))
    expect_match(as.character(output$change_note$html), "Índice \\(año base = 100\\)")
    expect_no_error(output$compare_plot)

    session$setInputs(variable = "gdp_pc_growth")
    g <- sapply(2001:2002, function(y) snap("Argentina", y, "gdp_pc_growth"))
    expect_equal(plot_data()$val[plot_data()$year == 2002], 100 * prod(1 + g / 100))
    expect_match(as.character(output$change_note$html), "PBI real por habitante")

    session$setInputs(variable = "gdp_usd", display_mode = "raw", countries = c("AR", "US"))
    expect_match(output$compare_plot, '"type":"log"', fixed = TRUE)
  })
})

test_that("Global Explorer opens with income per person on a log axis", {
  expect_match(as.character(global_explorer_ui("x")),
               '<option value="gdp_pc_ppp" selected>', fixed = TRUE)
  testServer(global_explorer_server, args = list(data = reactive(macro_df)), {
    for (mode in c("linear", "trim", "symlog")) {
      session$setInputs(x_var = "gdp_pc_ppp", y_var = "inflation", size_var = "gdp_usd",
                        regions = names(REGION_COLORS), static_year = 2019, scale_mode = mode,
                        log_size = TRUE, show_labels = TRUE)
      d <- plot_data()
      expect_equal(d$x_plot, d$x_val)   # dollar amounts are never transformed
      x_axis <- jsonlite::fromJSON(output$scatter_plot, simplifyVector = FALSE)$x$layout$xaxis
      expect_equal(x_axis$type, "log")
    }
    # Trimming judges incomes on the log scale: the richest countries stay
    session$setInputs(scale_mode = "trim")
    expect_false(any(c("Estados Unidos", "Luxemburgo") %in% attr(plot_data(), "excluded")$country))
    expect_match(plot_data()$hover_text[plot_data()$iso2c == "AR"], "US\\$ [0-9.]+ \\(PPA\\)")
  })
})

test_that("Explore Country shows the size of the economy in the last year of the period", {
  testServer(explore_country_server, args = list(data = reactive(macro_df)), {
    session$setInputs(country = "AR", year_range = c(2000, 2023),
                      show_central = character(0), show_sustainability = character(0),
                      show_size = group_vars("size"), show_other = character(0),
                      show_trend = FALSE, show_recession = TRUE)
    html <- as.character(output$size_box$html)
    expect_match(html, "Argentina en 2023")
    expect_match(html, fmt_value(snap("Argentina", 2023, "gdp_usd"), "gdp_usd"), fixed = TRUE)
    expect_match(html, fmt_value(snap("Argentina", 2023, "gdp_pc_ppp"), "gdp_pc_ppp"), fixed = TRUE)
    expect_match(as.character(output$summary_cards$html), "US\\$")
    expect_no_error(output$main_plot)
    # Ending the period earlier moves the cards to that year
    session$setInputs(year_range = c(2000, 2015))
    expect_match(as.character(output$size_box$html), "Argentina en 2015")
  })
})

test_that("the glossary explains GDP per person and PPP", {
  expect_false(is.null(info_icon("PBI por habitante")))
  expect_false(is.null(info_icon("Paridad de poder adquisitivo (PPA)")))
})

test_that("log axes are labelled with round numbers written as in Argentina", {
  tk <- log_axis_ticks(c(800, 120000))
  expect_equal(tk$tickvals, c(500, 1000, 2000, 5000, 10000, 20000, 50000, 1e5, 2e5))
  expect_equal(tk$ticktext[tk$tickvals == 10000], "10.000")
  wide <- log_axis_ticks(c(0.05, 27000))   # GDP from tiny islands to the US
  expect_true(all(log10(wide$tickvals) %% 1 == 0))
  expect_equal(log_axis_ticks(c(NA, -1)), list())
})

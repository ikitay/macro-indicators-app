# Composition of GDP: investment, exports and imports

test_that("exports minus imports is the trade balance the app already shows", {
  d <- macro_df[!is.na(macro_df$exports) & !is.na(macro_df$imports) &
                  !is.na(macro_df$trade_balance), ]
  expect_gt(nrow(d), 4000)
  # The same World Bank accounts, up to rounding and a vintage or two
  expect_lt(median(abs(d$exports - d$imports - d$trade_balance)), 0.01)
  ar <- d[d$iso2c == "AR" & d$year == 2023, ]
  expect_equal(ar$exports - ar$imports, ar$trade_balance, tolerance = 0.01)
  expect_gt(sum(!is.na(macro_df$investment)), 5000)
})

test_that("Explore Country folds the groups that are not objectives", {
  html <- as.character(explore_country_ui("x"))
  open_groups <- regmatches(html, gregexpr('<details class="indicator-group" open', html))[[1]]
  expect_length(open_groups, 2)                       # central and sustainability
  expect_length(regmatches(html, gregexpr('<details class="indicator-group"', html))[[1]],
                length(OBJECTIVE_GROUPS))
  for (g in names(OBJECTIVE_GROUPS)) expect_match(html, paste0('id="x-show_', g, '"'))
})

test_that("the trade card shades the balance in the colour of its sign", {
  testServer(explore_country_server, args = list(data = reactive(macro_df)), {
    session$setInputs(country = "AR", year_range = c(1995, 2005),
                      show_central = group_vars("central"), show_sustainability = character(0),
                      show_composition = character(0), show_size = character(0),
                      show_other = character(0), show_trend = FALSE, show_recession = FALSE)
    traces <- jsonlite::fromJSON(output$trade_plot, simplifyVector = FALSE)$x$data
    fills <- sapply(Filter(function(t) identical(t$fill, "toself"), traces), `[[`, "fillcolor")
    expect_true(any(grepl("220,38,38", fills)))    # 1990s deficits
    expect_true(any(grepl("22,163,74", fills)))    # surpluses after 2002
    expect_equal(output$n_composition, "(0 de 3)")
  })
})

test_that("countries without trade data get a message, not an error", {
  testServer(explore_country_server, args = list(data = reactive(macro_df)), {
    session$setInputs(country = "AF", year_range = c(1990, 1995),
                      show_central = group_vars("central"), show_sustainability = character(0),
                      show_trend = FALSE, show_recession = FALSE)
    expect_error(output$trade_plot, "No hay datos de exportaciones")
  })
})

test_that("the balance area follows the lines and splits where they cross", {
  b <- trade_bands(2000:2002, exports = c(10, 14, 12), imports = c(12, 12, 10))
  # 2000-01: deficit of 2 becomes a surplus of 2, crossing halfway
  expect_length(b, 3)
  expect_false(b[[1]]$surplus)
  expect_equal(b[[1]]$x, c(2000, 2000.5, 2000))
  expect_equal(b[[1]]$y, c(10, 12, 12))
  expect_true(b[[2]]$surplus)
  expect_true(b[[3]]$surplus)                   # 2001-02 stays in surplus: one band
  expect_equal(b[[3]]$y, c(14, 12, 10, 12))
  expect_length(trade_bands(c(2000, 2002), c(1, 2), c(0, 0)), 0)   # a gap: no band
})

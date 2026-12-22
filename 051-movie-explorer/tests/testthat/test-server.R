test_that("movie explorer server filters and counts movies", {
  app_dir <- normalizePath("../..", mustWork = TRUE)

  session <- shiny::MockShinySession$new()
  session$setInputs(
    reviews = 80,
    year = c(1970, 2014),
    oscars = 0,
    boxoffice = c(0, 800),
    genre = "All",
    director = "",
    cast = "",
    xvar = "Meter",
    yvar = "Reviews"
  )

  shiny::testServer(app_dir, session = session, {
    unfiltered <- movies()
    expect_s3_class(unfiltered, "data.frame")
    expect_gt(nrow(unfiltered), 0)
    expect_true(all(c("ID", "Title", "Year", "has_oscar") %in% names(unfiltered)))
    expect_equal(output$n_movies, as.character(nrow(unfiltered)))

    session$setInputs(genre = "Action", oscars = 1)
    filtered <- movies()
    expect_gt(nrow(filtered), 0)
    expect_lt(nrow(filtered), nrow(unfiltered))
    expect_true(all(filtered$has_oscar == "Yes"))
    expect_true(all(grepl("Action", filtered$Genre, fixed = TRUE)))
    expect_equal(output$n_movies, as.character(nrow(filtered)))

    session$setInputs(genre = "All", oscars = 0, director = "Miyazaki")
    by_director <- movies()
    expect_gt(nrow(by_director), 0)
    expect_true(all(grepl("Miyazaki", by_director$Director, ignore.case = TRUE)))

    session$setInputs(director = "NoSuchDirectorXYZ")
    empty <- movies()
    expect_equal(nrow(empty), 0)
    expect_equal(output$n_movies, "0")
  })
})

test_that("tr_compare_models compares engines and returns a tidy table", {
  df <- test_helper_data(150)
  train <- df[1:100, ]
  test <- df[101:150, ]

  result <- suppressWarnings(
    tr_compare_models(train, test, outcome = "disease", engines = "logistic_reg")
  )

  expect_s3_class(result, "triageR_comparison")
  expect_equal(nrow(result$comparison), 1)
  expect_true(all(c("engine", "roc_auc", "sens", "spec", "accuracy", "brier_score")
                  %in% names(result$comparison)))
  expect_true(!is.null(result$roc_plot))
})

test_that("tr_compare_models compares multiple engines", {
  skip_if_not_installed("ranger")

  df <- test_helper_data(150)
  train <- df[1:100, ]
  test <- df[101:150, ]

  result <- suppressWarnings(
    tr_compare_models(train, test, outcome = "disease",
                      engines = c("logistic_reg", "random_forest"))
  )

  expect_equal(nrow(result$comparison), 2)
  expect_equal(sort(names(result$models)), c("logistic_reg", "random_forest"))
})

test_that("tr_compare_models errors when outcome is missing", {
  df <- test_helper_data(50)
  expect_error(
    tr_compare_models(df, df, outcome = "not_a_column", engines = "logistic_reg"),
    "must be present"
  )
})

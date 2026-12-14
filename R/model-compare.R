#' Compare several model engines on the same train/test split
#'
#' Fits each requested engine on `train`, validates each on `test`, and
#' returns a tidy comparison table plus a single ROC plot with all engines
#' overlaid. Every engine sees exactly the same data, so differences in
#' performance reflect the models and not the split.
#'
#' @param train Data frame used to fit every model.
#' @param test Data frame used to validate every model. Must be separate
#'   from `train` for the comparison to be meaningful.
#' @param outcome Character. Name of the binary outcome column.
#' @param engines Character vector of engines to compare. Any of
#'   `"logistic_reg"`, `"random_forest"`, `"boost_tree"`. Defaults to all
#'   three. Engines whose packages are not installed are skipped with a
#'   warning.
#' @param predictors Character vector of predictor names. If `NULL`
#'   (default), all columns except `outcome` are used.
#'
#' @return A `triageR_comparison` object (list) containing `comparison`
#'   (a tibble of metrics per engine, sorted by AUC), `roc_plot` (an
#'   overlaid ROC plot), and the fitted `models` and `validations`.
#' @export
#'
#' @examples
#' set.seed(1)
#' df <- data.frame(
#'   age = round(rnorm(100, 55, 12)),
#'   sex = sample(c("M", "F"), 100, replace = TRUE),
#'   disease = sample(c(0, 1), 100, replace = TRUE)
#' )
#' train <- df[1:70, ]
#' test <- df[71:100, ]
#' if (requireNamespace("ranger", quietly = TRUE)) {
#'   tr_compare_models(train, test, outcome = "disease",
#'                     engines = c("logistic_reg", "random_forest"))
#' }
tr_compare_models <- function(train, test, outcome,
                              engines = c("logistic_reg", "random_forest", "boost_tree"),
                              predictors = NULL) {

  engines <- unique(match.arg(engines, several.ok = TRUE))

  if (!is.data.frame(train) || !is.data.frame(test)) {
    stop("`train` and `test` must both be data frames.", call. = FALSE)
  }
  if (!outcome %in% names(train) || !outcome %in% names(test)) {
    stop("Outcome column '", outcome, "' must be present in both `train` ",
         "and `test`.", call. = FALSE)
  }

  models <- list()
  validations <- list()

  # tr_validate() draws plots as a side effect, so route them to a null
  # device while the engines run, then close it before the final plot.
  grDevices::pdf(NULL)
  dev_id <- grDevices::dev.cur()
  null_dev_open <- TRUE
  on.exit(if (null_dev_open) grDevices::dev.off(dev_id), add = TRUE)

  for (e in engines) {
    result <- tryCatch({
      m <- suppressMessages(
        tr_fit(train, outcome = outcome, engine = e, predictors = predictors)
      )
      v <- suppressMessages(tr_validate(m, newdata = test))
      list(model = m, validation = v)
    }, error = function(err) {
      warning("Engine '", e, "' was skipped: ", conditionMessage(err),
              call. = FALSE)
      NULL
    })
    if (!is.null(result)) {
      models[[e]] <- result$model
      validations[[e]] <- result$validation
    }
  }

  grDevices::dev.off(dev_id)
  null_dev_open <- FALSE

  if (length(validations) == 0) {
    stop("None of the requested engines could be fitted.", call. = FALSE)
  }

  # Comparison table: one row per engine, sorted by AUC
  comparison <- dplyr::bind_rows(lapply(names(validations), function(e) {
    m <- validations[[e]]$metrics
    tibble::as_tibble(c(list(engine = e), stats::setNames(as.list(m$.estimate), m$.metric)))
  }))
  comparison <- comparison[order(-comparison$roc_auc), ]

  # Overlaid ROC curves, labelled with each engine's AUC
  roc_all <- dplyr::bind_rows(lapply(names(validations), function(e) {
    r <- validations[[e]]$roc_curve
    r$engine <- e
    r
  }))
  auc_labels <- stats::setNames(
    paste0(comparison$engine, " (AUC = ", sprintf("%.3f", comparison$roc_auc), ")"),
    comparison$engine
  )
  roc_all$label <- factor(auc_labels[roc_all$engine], levels = auc_labels)

  palette <- c("#2C5F8A", "#E4572E", "#17A398", "#F2A541")

  roc_plot <- ggplot2::ggplot(
    roc_all,
    ggplot2::aes(x = 1 - specificity, y = sensitivity, color = label)
  ) +
    ggplot2::geom_abline(lty = 3, color = "gray50", linewidth = 0.8) +
    ggplot2::geom_path(linewidth = 1.2) +
    ggplot2::scale_color_manual(values = palette[seq_along(auc_labels)]) +
    ggplot2::labs(
      title = "ROC Curves by Model Engine",
      subtitle = "All engines validated on the same holdout set",
      x = "1 - Specificity",
      y = "Sensitivity",
      color = NULL
    ) +
    ggplot2::theme_minimal(base_size = 13) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold"),
      panel.grid.minor = ggplot2::element_blank(),
      legend.position = "bottom"
    )

  out <- list(
    comparison = comparison,
    roc_plot = roc_plot,
    models = models,
    validations = validations
  )
  class(out) <- "triageR_comparison"

  message("Model comparison (sorted by AUC):\n")
  message(paste(utils::capture.output(print(comparison)), collapse = "\n"))
  message("\nNote: small differences between engines on a single holdout ",
          "set may not be meaningful. Interpret with caution.")
  print(roc_plot)

  invisible(out)
}

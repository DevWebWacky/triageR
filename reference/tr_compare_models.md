# Compare several model engines on the same train/test split

Fits each requested engine on `train`, validates each on `test`, and
returns a tidy comparison table plus a single ROC plot with all engines
overlaid. Every engine sees exactly the same data, so differences in
performance reflect the models and not the split.

## Usage

``` r
tr_compare_models(
  train,
  test,
  outcome,
  engines = c("logistic_reg", "random_forest", "boost_tree"),
  predictors = NULL
)
```

## Arguments

- train:

  Data frame used to fit every model.

- test:

  Data frame used to validate every model. Must be separate from `train`
  for the comparison to be meaningful.

- outcome:

  Character. Name of the binary outcome column.

- engines:

  Character vector of engines to compare. Any of `"logistic_reg"`,
  `"random_forest"`, `"boost_tree"`. Defaults to all three. Engines
  whose packages are not installed are skipped with a warning.

- predictors:

  Character vector of predictor names. If `NULL` (default), all columns
  except `outcome` are used.

## Value

A `triageR_comparison` object (list) containing `comparison` (a tibble
of metrics per engine, sorted by AUC), `roc_plot` (an overlaid ROC
plot), and the fitted `models` and `validations`.

## Examples

``` r
set.seed(1)
df <- data.frame(
  age = round(rnorm(100, 55, 12)),
  sex = sample(c("M", "F"), 100, replace = TRUE),
  disease = sample(c(0, 1), 100, replace = TRUE)
)
train <- df[1:70, ]
test <- df[71:100, ]
if (requireNamespace("ranger", quietly = TRUE)) {
  tr_compare_models(train, test, outcome = "disease",
                    engines = c("logistic_reg", "random_forest"))
}
#> Model comparison (sorted by AUC):
#> # A tibble: 2 × 6
#>   engine        roc_auc  sens  spec accuracy brier_score
#>   <chr>           <dbl> <dbl> <dbl>    <dbl>       <dbl>
#> 1 random_forest   0.440 0.333 0.833    0.633       0.269
#> 2 logistic_reg    0.343 0.167 0.833    0.567       0.279
#> 
#> Note: small differences between engines on a single holdout set may not be meaningful. Interpret with caution.
```

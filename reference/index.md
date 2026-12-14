# Package index

## Data Preparation

Load, inspect, and impute clinical data

- [`tr_load_clinical()`](https://devwebwacky.github.io/triageR/reference/tr_load_clinical.md)
  : Load and standardize a clinical dataset
- [`tr_check_missing()`](https://devwebwacky.github.io/triageR/reference/tr_check_missing.md)
  : Check missing data in a clinical dataset
- [`tr_impute()`](https://devwebwacky.github.io/triageR/reference/tr_impute.md)
  : Impute missing values in a clinical dataset

## Model Fitting & Validation

Fit, validate, and compare binary classification models

- [`tr_fit()`](https://devwebwacky.github.io/triageR/reference/tr_fit.md)
  : Fit a clinical prediction model
- [`tr_validate()`](https://devwebwacky.github.io/triageR/reference/tr_validate.md)
  : Validate a clinical prediction model
- [`tr_compare_models()`](https://devwebwacky.github.io/triageR/reference/tr_compare_models.md)
  : Compare several model engines on the same train/test split
- [`tr_explain()`](https://devwebwacky.github.io/triageR/reference/tr_explain.md)
  : Explain a clinical prediction model

## Survival Analysis

Fit and validate time-to-event models

- [`tr_fit_survival()`](https://devwebwacky.github.io/triageR/reference/tr_fit_survival.md)
  :

  Fits a survival model using the `censored`/`parsnip` framework. The
  outcome must be specified as separate time and event columns
  (following
  [`survival::Surv()`](https://rdrr.io/pkg/survival/man/Surv.html)
  convention), and the user must explicitly choose an engine.

- [`tr_validate_survival()`](https://devwebwacky.github.io/triageR/reference/tr_validate_survival.md)
  : Validate a clinical survival model

## AI Agent

AI-assisted method recommendation, sensitivity analysis, and pipeline
review

- [`tr_recommend_method()`](https://devwebwacky.github.io/triageR/reference/tr_recommend_method.md)
  : Recommend an appropriate statistical or ML method (AI agent)
- [`tr_sensitivity()`](https://devwebwacky.github.io/triageR/reference/tr_sensitivity.md)
  : Run an automated sensitivity analysis battery
- [`tr_agent_review()`](https://devwebwacky.github.io/triageR/reference/tr_agent_review.md)
  : Review a clinical modelling pipeline for common pitfalls

## Reporting & App

Generate TRIPOD+AI-aligned reports and launch the interactive app

- [`tr_tripod_report()`](https://devwebwacky.github.io/triageR/reference/tr_tripod_report.md)
  : Generate a TRIPOD+AI-aligned clinical model report
- [`tr_launch_app()`](https://devwebwacky.github.io/triageR/reference/tr_launch_app.md)
  : Launch the triageR Shiny app

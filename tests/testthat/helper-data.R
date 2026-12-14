test_helper_data <- function(n = 100, seed = 1) {
  set.seed(seed)
  data.frame(
    age = round(rnorm(n, 55, 12)),
    bmi = round(rnorm(n, 27, 4), 1),
    sex = sample(c("M", "F"), n, replace = TRUE),
    disease = sample(c(0, 1), n, replace = TRUE, prob = c(0.6, 0.4))
  )
}

test_survival_helper_data <- function() {
  set.seed(123)
  n <- 150
  age <- round(stats::rnorm(n, 62, 9))
  sex <- sample(1:2, n, replace = TRUE)
  ecog <- sample(0:3, n, replace = TRUE)
  rate <- 0.002 * exp(0.02 * (age - 62) + 0.3 * ecog)
  event_time <- stats::rexp(n, rate = rate)
  censor_time <- stats::runif(n, 100, 700)
  data.frame(
    time = pmin(event_time, censor_time),
    status = as.numeric(event_time <= censor_time),
    age = age,
    sex = sex,
    ecog = ecog
  )
}

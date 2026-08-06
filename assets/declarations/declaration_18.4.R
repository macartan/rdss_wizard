b <- 0.2
N <- 500

declaration_18.4 <-
  declare_model(
    N = N,
    X = rep(c(0, 1), each = N / 2),
    U = rnorm(N, sd = 0.25),
    potential_outcomes(Y ~ b * Z + X + U)
  ) +
  declare_inquiry(ATE = b) +
  declare_assignment(
    Z = block_ra(blocks = X, block_prob = c(0.2, 0.5)),
    probs =
      obtain_condition_probabilities(assignment = Z, 
                                     blocks = X, 
                                     block_prob = c(0.2, 0.5)),
    ipw = 1 / probs
  ) +
  declare_measurement(Y = reveal_outcomes(Y ~ Z)) +
  declare_estimator(
    Y ~ Z,
    covariates = ~ X,
    .method = lm_lin,
    weights = ipw,
    label = "Lin"
  ) +
  declare_estimator(
    Y ~ Z,
    .method = difference_in_means,
    blocks = X,
    label = "Block differences in means"
  )


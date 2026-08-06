set.seed(343) # fix random seed to yield a fixed population of units
portola <-
  fabricate(
    N = 2100,
    Y_star = rnorm(N)
  )

cuts <- 7
sample_size <- 100

declaration_15.1 <-
  declare_model(data = portola) +
  declare_measurement(Y = as.numeric(cut(Y_star, cuts))) +
  declare_inquiry(Y_bar = mean(Y)) +
  declare_sampling(S = complete_rs(N, n = sample_size)) +
  declare_estimator(Y ~ 1, inquiry = "Y_bar")


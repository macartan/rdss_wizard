# The same estimator might be used for estimands defined with
# respect to different groups, with implications for coverage

N <- 20
n <- 10

declaration_7.1 <-
  declare_model(
    N = N, 
    Y = 1 + rnorm(N)
  ) +
  declare_inquiry(
    superpopulation_mean = 1,
    population_mean = mean(Y)
  ) + 
  declare_sampling(
    S = complete_rs(N, n = n)
  ) +
  declare_inquiry(
    sample_mean = mean(Y)
  ) + 
  declare_estimator(Y ~ 1)

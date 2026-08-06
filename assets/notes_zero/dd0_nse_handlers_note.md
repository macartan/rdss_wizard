# Note for colleagues: DeclareDesignZero and tidyselect / NSE handlers

**Claim.** DeclareDesignZero should let callers choose whether step and estimator arguments are passed as **values** or as **expressions**. Without that, designs that use tidyselect-style handlers (for example `tidyr::pivot_wider`) break under Zero even when they are correct under DeclareDesign.

**Context.** We are moving the RDSS Live Designs Shiny app from DeclareDesign to DeclareDesignZero. Most book-style declarations run unchanged. Cross-classified fabrication needs the documented fabricatrZero edits (`declare_level()`, `.by = c(...)`). Those are mechanical and already applied in the wizard.

One failure is different. The trust-game design (`declaration_17.6`) includes:

```r
declare_step(
  id_cols = pair,
  names_from = role,
  values_from = c(ID, a),
  handler = tidyr::pivot_wider
)
```

Under DeclareDesign this works: bare names are passed through as expressions, and `pivot_wider` selects columns by name. Under DeclareDesignZero the same arguments are evaluated against the data first, so the handler receives vectors (pair labels, role codes, ID strings). tidyselect then tries to select columns named `001`, `002`, and so on, and the step errors.

Alex's Zero notes put this in the open compatibility set. DeclareDesign passes **expressions**; Zero passes **values**. Values are what ordinary R fitting functions want (and close issues such as #463 for `rma.uni`). Expressions are what tidyselect and name-resolving helpers want. Neither convention covers both call sites.

**Motivation for a package change.** Quoting column names in the declaration (`id_cols = "pair"`, and so on) unblocks this one design, but it is a local workaround. Book designs, `rdss` helpers, and user code written against classic DeclareDesign will keep hitting the same split. Quiet wrong answers are worse than errors: the meta-analysis path in the notes returns a table of `NA` estimates rather than failing. An explicit argument on `declare_estimator()` and `declare_step()` that names the convention (defaulting to values, with an expressions option for tidyselect-style handlers) makes the choice visible at the call site and gives `rdss` and existing designs a migration path.

**Ask.** Add that convention flag (or equivalent NSE preservation for handler arguments that tidyselect consumes), so Zero can keep value-passing where it helps and expression-passing where handlers require it.

**Wizard status.** Interference-based network design `18.13` is off in the shiny metadata until that dependency is available. Designs `16.3` and `18.10` use the fabricatrZero multilevel API. Design `17.6` uses quoted names as a temporary workaround pending the Zero change above.

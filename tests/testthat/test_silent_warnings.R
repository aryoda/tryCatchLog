# Tests are run within the folder "tryCatchLog/tests/testthat".
# Clean it up at the beginning of a test!

library(tryCatchLog)
library(testthat)



# Silent warnings -------------------------------------------------------------------------------------------------

context("test_silent_warnings.R")



source("init_unit_test.R")



# suppress logging of errors and warnings to avoid overly output
source("disable_logging_output.R")



# Test implementations --------------------------------------------------------------------------------------------

test_that("Globally disabled silent warnings throw a warning if no parameter given", {
  expect_warning(tryCatchLog(log(-1)))
  expect_warning(tryLog(log(-1)))
})



test_that("Globally disabled silent warnings throw a warning if parameter says the same", {
  expect_warning(tryCatchLog(log(-1), silent.warnings = FALSE))
  expect_warning(tryLog(log(-1), silent.warnings = FALSE))
})



test_that("enabled silent.warnings do not throw a warning", {
  expect_silent(tryCatchLog(log(-1), silent.warnings = TRUE))
  expect_silent(tryLog(log(-1), silent.warnings = TRUE))
})




# CHANGE OF OPTIONS !!! -------------------------------------------------------------------------------------------
options("tryCatchLog.silent.warnings" = TRUE)
# CHANGE OF OPTIONS !!! -------------------------------------------------------------------------------------------



test_that("Globally enabled silent warnings throws no warning", {
  expect_silent(tryCatchLog(log(-1)))
  expect_silent(tryLog(log(-1)))
})


test_that("Globally enabled silent warnings throws a warning when overwritten via parameter", {
  expect_warning(tryCatchLog(log(-1), silent.warnings = FALSE))
  expect_warning(tryLog(log(-1), silent.warnings = FALSE))
})



# Some "cross checks"



test_that("errors are silent but returned as object of 'try-error' class", {
  expect_silent(tryLog(log("a")))
  expect_equal(class(tryLog(log("a"))), "try-error")
  # expect_true("condition" %in% names(attributes(tryLog(log("a")))))
})



test_that("tryCatchLog did throw an error", {
  expect_error(tryCatchLog(log("abc"), error = stop))
})



test_that("simpleWarning signaled without muffleWarning restart does not fail when silent.warnings = TRUE", {
  res <- tryCatchLog(
    signalCondition(simpleWarning("my simple warning")),
    silent.warnings = TRUE,
    warning = function(w) conditionMessage(w)
  )
  expect_equal(res, "my simple warning")

  log <- last.tryCatchLog.result()
  expect_equal(NROW(log), 1)
  expect_equal(log$severity[1], "WARN")
  expect_equal(log$msg.text[1], "my simple warning")

  res_trylog <- tryCatch(
    tryLog(signalCondition(simpleWarning("my simple warning")), silent.warnings = TRUE),
    warning = function(w) conditionMessage(w)
  )
  expect_equal(res_trylog, "my simple warning")

  # When a muffleWarning restart is available, the simpleWarning is muffled silently
  expect_silent(
    res_restart <- tryCatchLog({
      withRestarts(
        signalCondition(simpleWarning("my muffled simple warning")),
        muffleWarning = function() NULL
      )
      "continued"
    }, silent.warnings = TRUE)
  )
  expect_equal(res_restart, "continued")
})



# clean-up test setup ---------------------------------------------------------------------------------------------
options("tryCatchLog.write.error.dump.file" = FALSE)    # global default setting for all tryCatchLog call params "write.error.dump.file"
options("tryCatchLog.write.error.dump.folder" = ".")
options("tryCatchLog.silent.warnings" = FALSE)
options("tryCatchLog.silent.messages" = FALSE)

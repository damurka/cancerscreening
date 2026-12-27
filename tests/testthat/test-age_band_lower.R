test_that(".age_band_lower extracts the numeric lower bound of each band", {
  bands <- c('0-4', '25-29', '45-49', '80+', 'All Ages')
  expect_identical(
    cancerscreening:::.age_band_lower(bands),
    c(0L, 25L, 45L, 80L, NA_integer_)
  )
})

test_that(".age_band_lower works on factor input, including kpp2019's own age column", {
  bands <- factor(c('25-29', '0-4', '80+'), levels = c('0-4', '25-29', '80+'))
  expect_identical(cancerscreening:::.age_band_lower(bands), c(25L, 0L, 80L))

  expect_identical(
    cancerscreening:::.age_band_lower(kpp2019::pop1$age),
    suppressWarnings(as.integer(gsub('[^0-9].*', '', as.character(kpp2019::pop1$age))))
  )
})

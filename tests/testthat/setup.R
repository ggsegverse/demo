# R/aaa-utils.R resolves the app root from the working directory at source
# time, so the app's files have to be sourced from the app directory -- in the
# same alphabetical order Shiny uses.
app_dir <- normalizePath(file.path(testthat::test_path(), "..", ".."))

withr::with_dir(app_dir, {
  suppressMessages({
    library(shiny)
    library(ggseg)
    library(ggseg3d)
    library(ggplot2)
    library(ggseg.formats)
  })

  for (f in sort(list.files("R", pattern = "[.]R$", full.names = TRUE))) {
    source(f, local = globalenv())
  }
})

# The app's functions live in globalenv, so a test swaps one of them, or the
# registry they read, there -- and puts it back when the test ends.
local_global <- function(name, value, env = parent.frame()) {
  original <- get(name, envir = globalenv())
  assign(name, value, envir = globalenv())
  withr::defer(assign(name, original, envir = globalenv()), env)
}

# Adds a stub row, copied from dk with the given fields overridden, to the
# registry, for cases no installed atlas provides.
local_registry_rows <- function(..., env = parent.frame()) {
  stub <- atlas_registry[atlas_registry$id == "ggseg.formats::dk", ]
  fields <- list(...)
  stub[names(fields)] <- fields
  stub$id <- paste(stub$package, stub$object, sep = "::")
  local_global("atlas_registry", rbind(atlas_registry, stub), env)
}

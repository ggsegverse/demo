# Renders every registered atlas from its generated snippet. Slow, so it is
# opt-in locally and always on in CI.
skip_unless_full_run <- function() {
  testthat::skip_if_not(
    nzchar(Sys.getenv("GGSEGDEMO_FULL_TESTS")),
    "set GGSEGDEMO_FULL_TESTS=1 to render every atlas"
  )
}

describe("every registered atlas", {
  it("renders in 2D, and in 3D when it has 3D geometry", {
    skip_unless_full_run()
    errors <- lapply(atlas_registry$id, atlas_render_error)
    failed <- !vapply(errors, is.null, logical(1))
    report <- paste0(atlas_registry$id[failed], ": ", unlist(errors))
    expect(!any(failed), paste(report, collapse = "\n"))
  })
})

describe("atlas_render_error()", {
  it("is NULL for an atlas that draws", {
    expect_null(atlas_render_error("ggseg.formats::dk"))
  })

  it("reports why an atlas fails to draw", {
    local_registry_rows(package = "ggseg.formats", object = "not_an_atlas")
    expect_match(
      atlas_render_error("ggseg.formats::not_an_atlas"),
      "not_an_atlas"
    )
  })
})

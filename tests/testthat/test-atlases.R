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

  it("reports an atlas that cannot be loaded", {
    local_registry_rows(object = "not_an_atlas")
    expect_match(
      atlas_render_error("ggseg.formats::not_an_atlas"),
      "not_an_atlas"
    )
  })

  it("reports a 2D plot that fails only when built", {
    local_global("code_2d", function(id, opts) {
      paste(
        "ggplot2::ggplot(data.frame(a = 1)) +",
        "ggplot2::geom_point(ggplot2::aes(a, no_such_col))"
      )
    })
    expect_match(atlas_render_error("ggseg.formats::dk"), "no_such_col")
  })

  it("reports an atlas that fails only in 3D", {
    local_global("code_3d", function(id, opts) 'stop("vertices do not fit")')
    expect_match(atlas_render_error("ggseg.formats::dk"), "do not fit")
  })

  it("skips 3D for an atlas without 3D geometry", {
    local_registry_rows(object = "flat_only", has_3d = FALSE)
    dk_code_2d <- code_2d
    local_global("code_2d", function(id, opts) {
      dk_code_2d("ggseg.formats::dk", opts)
    })
    local_global("code_3d", function(id, opts) 'stop("3D was attempted")')
    expect_null(atlas_render_error("ggseg.formats::flat_only"))
  })
})

describe("atlas_drop_reason()", {
  it("keeps an atlas that draws", {
    expect_null(atlas_drop_reason("ggseg.formats::dk"))
  })

  it("drops an atlas whose type the app cannot label", {
    local_registry_rows(object = "dk_unknown", type = "not_a_type")
    expect_match(
      atlas_drop_reason("ggseg.formats::dk_unknown"),
      "no label for type \"not_a_type\""
    )
  })

  it("drops an atlas that fails to draw, with the reason", {
    local_global("code_3d", function(id, opts) 'stop("vertices do not fit")')
    expect_match(atlas_drop_reason("ggseg.formats::dk"), "do not fit")
  })
})

describe("local_registry_rows()", {
  it("restores the registry when the test ends", {
    local(local_registry_rows(object = "temporary"))
    expect_false("ggseg.formats::temporary" %in% atlas_registry$id)
  })
})

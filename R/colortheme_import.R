# R/colortheme_import.R

# colortheme (built-ins)
import_themes_colortheme <- function(
    env = colortheme_registry(), overwrite = TRUE, quiet = TRUE
) {
  register <- function(name, type, kernel, kernel.args = list(), options = list()) {
    register_colortheme(
      name = name, source = "colortheme", type = type, env = env,
      overwrite = overwrite, kernel = kernel, kernel.args = kernel.args,
      options = options
    )
  }
  # algorithmic / programmable themes
  register(
    name = "hcl", type = "qualitative",
    kernel = c(
      text = paste0(
        "function(n, direction, chroma, luminance, offset, ...) {",
        "  if (n <= 0L) return(character(0L));",
        "  hues <- seq(offset, offset + 360 * (1 - 1 / n) * sign(direction), length.out = n) %% 360;",
        "  hcl(h = hues, c = chroma, l = luminance)",
        "}"
      ),
      namespace = "grDevices"
    ),
    kernel.args = list(
      direction = 1L, chroma = 100, luminance = 65, offset = 15
    ),
    options = list(
      kernel.size = Inf,
      reverse.method = "kernel.args$direction <- - kernel.args$direction"
    )
  )
  register(
    name = "highlight", type = "qualitative",
    kernel = c(
      text = paste0(
        "function(n, accent, base, which = 1L, ...) {",
        "  if (n <= 0L) return(character(0L));",
        "  x <- rep_len(base, n);",
        "  if (!is.list(which)) which <- as.list(which);",
        "  acc <- rep_len(accent, length(which));",
        "  for (i in seq_along(which)) {",
        "    idx <- which[[i]];",
        "    idx <- ifelse(idx < 0L, n + 1L + idx, idx);",
        "    idx <- idx[!is.na(idx) & idx >= 1L & idx <= n];",
        "    x[idx] <- acc[i];",
        "  };",
        "  x",
        "}"
      ),
      namespace = "grDevices"
    ),
    kernel.args = list(
      accent = c("#D64550", "#2B5C8F", "#E09F3E", "#2A9D8F"),
      base = "#BFBFBF",
      which = list(1L, 5L, 9L, 13L)
    ),
    options = list(
      kernel.size = 16L,
      reverse.method = "kernel.args$accent <- rev(kernel.args$accent)"
    )
  )
  # standard continuous & stepped themes
  register("bluescale", "sequential", c("#132B43", "#56B1F7"))
  register("grayscale", "sequential", c("#FEFEFE", "#0F0F0F"))
  register(
    "neon", "sequential",
    c("#1E56C6", "#4B52D4", "#7B49D6", "#A63EC9", "#CD2FB2", "#EA2A91", "#FF3B6B")
  )
  register(
    "azurerose", "diverging",
    c("#005AAD", "#3B78C2", "#729BD6", "#AFC4E8", "#F7F7F7", "#E8B3CC", "#D67FA8", "#BD4989", "#A4136E")
  )
  register("steps", "diverging", c("#2B5C8F", "#EAEAEA", "#D64550"), options = list(ramp.steps = 11L))
  register("bluesteps", "sequential", c("#132B43", "#56B1F7"), options = list(ramp.steps = 11L))
  # Japanese traditional palettes
  register(
    "ukiyoe", "qualitative",
    c(aitetsu = "#1D3557", bengara = "#C85A32", yamabuki = "#E09F3E", aotake = "#2A9D8F", edomurasaki = "#6D597A", rikyunezumi = "#8D99AE")
  )
  register(
    "kasane", "diverging",
    c(
      konjo = "#1A365D", hanada = "#3B6998", byakugun = "#84A9C0", kinari = "#F4F4F0",
      ikkonzome = "#E8A598", sohi = "#D16654", kokihi = "#9E2A2B"
    )
  )
  register(
    "ai", "sequential",
    c(
      kamenozoki = "#E6F2F2", mizuasagi = "#A8D5BA", asagi = "#56A3A6",
      nando = "#2B728E", ai = "#1D4E6E", kachigaeshi = "#0D2538"
    )
  )
  register(
    "shiki", "qualitative",
    c(
      koubai = "#B8336A", usubeni = "#E58FB1", tokiwa = "#2D6A4F", wakatake = "#74C69D",
      kohaku = "#B5651D", kariyasu = "#E9C46A", tetsukon = "#264653", hisoku = "#8AB17D"
    )
  )
  TRUE
}


# grDevices
import_themes_grDevices <- function(
    env = colortheme_registry(), overwrite = TRUE, quiet = TRUE
) {
  if (!requireNamespace("grDevices", quietly = TRUE)) {
    if (!quiet) message("Package 'grDevices' is not installed; skipping.")
    return(FALSE)
  }

  hcl_types <- c(
    sequential  = "sequential",
    diverging   = "diverging",
    divergingx  = "diverging",
    qualitative = "qualitative"
  )
  for (pal_type in names(hcl_types)) {
    theme_type <- hcl_types[[pal_type]]
    for (x in grDevices::hcl.pals(type = pal_type)) {
      register_colortheme(
        name = x, source = "grDevices", type = theme_type, env = env,
        overwrite = overwrite,
        kernel = c(text = "hcl.colors", namespace = "grDevices"),
        kernel.args = list(palette = x, rev = FALSE),
        options = list(
          kernel.size = Inf,
          reverse.method = "kernel.args$rev <- !kernel.args$rev"
        )
      )
    }
  }
  for (x in grDevices::palette.pals()) {
    register_colortheme(
      name = x, source = "grDevices", type = "qualitative", env = env,
      overwrite = overwrite,
      kernel = c(text = "palette.colors", namespace = "grDevices"),
      kernel.args = list(palette = x, recycle = FALSE),
      options = list(kernel.size = switch(
        x, 8L, Paired = 12L, "Pastel 1" = 9L, "Set 1" = 9L, "Set 3" = 12L,
        "Tableau 10" = 10L, "Classic Tableau" = 10L, "Polychrome 36" = 36L,
        Alphabet = 26L
      ))
    )
  }
  TRUE
}


# viridisLite
import_themes_viridisLite <- function(
    env = colortheme_registry(), overwrite = TRUE, quiet = TRUE
) {
  if (!requireNamespace("viridisLite", quietly = TRUE)) {
    if (!quiet) message("Package 'viridisLite' is not installed; skipping.")
    return(FALSE)
  }

  pals <- c("magma", "inferno", "plasma", "viridis", "cividis", "rocket", "mako", "turbo")
  for (x in pals) {
    register_colortheme(
      name = x, source = "viridisLite", type = "sequential", env = env,
      overwrite = overwrite,
      kernel = c(text = "viridis", namespace = "viridisLite"),
      kernel.args = list(option = x, begin = 0.2, end = 0.8, direction = 1),
      options = list(
        kernel.size = Inf,
        reverse.method = "kernel.args$direction <- - kernel.args$direction"
      )
    )
  }
  TRUE
}


# RColorBrewer
import_themes_RColorBrewer <- function(
    env = colortheme_registry(), overwrite = TRUE, quiet = TRUE
) {
  if (!requireNamespace("RColorBrewer", quietly = TRUE)) {
    if (!quiet) message("Package 'RColorBrewer' is not installed; skipping.")
    return(FALSE)
  }

  info <- RColorBrewer::brewer.pal.info
  for (i in seq_len(nrow(info))) {
    x <- rownames(info)[i]
    type <- as.character(info[i, 2L])
    register_colortheme(
      name = x, source = "RColorBrewer", type = type, env = env,
      overwrite = overwrite,
      kernel = c(
        text = sprintf("brewer.pal(n = %d, name = '%s')", info[i, 1L], x),
        namespace = "RColorBrewer"
      )
    )
  }
  TRUE
}


# khroma
import_themes_khroma <- function(
    env = colortheme_registry(), overwrite = TRUE, quiet = TRUE
) {
  if (!requireNamespace("khroma", quietly = TRUE)) {
    if (!quiet) message("Package 'khroma' is not installed; skipping.")
    return(FALSE)
  }

  info <- khroma::info()
  info <- info[
    info$type %in% c("sequential", "diverging", "qualitative"), , drop = FALSE
  ]
  for (i in seq_len(nrow(info))) {
    x <- info[i, 1L]
    register_colortheme(
      name = x, source = "khroma", type = info[i, 2L], env = env,
      overwrite = overwrite,
      kernel = c(text = sprintf("color(palette = '%s')", x), namespace = "khroma"),
      kernel.args = list(range = c(0.0, 1.0)),
      options = list(kernel.size = info[i, 3L], na.color = info[i, 4L])
    )
  }
  TRUE
}


# scico
import_themes_scico <- function(
    env = colortheme_registry(), overwrite = TRUE, quiet = TRUE
) {
  if (!requireNamespace("scico", quietly = TRUE)) {
    if (!quiet) message("Package 'scico' is not installed; skipping.")
    return(FALSE)
  }

  div_pals <- c(
    "broc", "cork", "vik", "lisbon", "tofino", "berlin", "roma", "bam", "vanimo", "managua"
  )
  for (x in scico::scico_palette_names()) {
    type <- if (x %in% div_pals) "diverging" else "sequential"
    register_colortheme(
      name = x, source = "scico", type = type, env = env,
      overwrite = overwrite,
      kernel = c(text = "scico", namespace = "scico"),
      kernel.args = list(palette = x, begin = 0, end = 1, direction = 1),
      options = list(
        kernel.size = Inf,
        reverse.method = "kernel.args$direction <- - kernel.args$direction"
      )
    )
  }
  TRUE
}


# MetBrewer
import_themes_MetBrewer <- function(
    env = colortheme_registry(), overwrite = TRUE, quiet = TRUE
) {
  if (!requireNamespace("MetBrewer", quietly = TRUE)) {
    if (!quiet) message("Package 'MetBrewer' is not installed; skipping.")
    return(FALSE)
  }

  seq_pals <- c(
    "Derain", "Greek", "Hokusai", "Hokusai2", "Hokusai3", "Homer1",
    "Homer2", "Manet", "OKeeffe2", "Peru2", "Pillement", "Tam",
    "VanGogh1", "VanGogh3", "Veronese"
  )
  div_pals <- c(
    "Benedictus", "Cassatt1", "Cassatt2", "Demuth", "Hiroshige", "Ingres",
    "Isfahan1", "Morgenstern", "OKeeffe1", "Paquin", "Pissaro", "Pissarro", "Troy"
  )
  recycle_pals <- c(
    "Austria", "Egypt", "Juarez", "Klimt", "Lakota",
    "Navajo", "NewKingdom", "Redon", "Tara", "Tsimshian", "Wissing"
  )
  pals <- MetBrewer::MetPalettes
  for (x in names(pals)) {
    palette.formatter <- NULL
    if (x %in% seq_pals) {
      type <- "sequential"
    } else if (x %in% div_pals) {
      type <- "diverging"
    } else {
      type <- "qualitative"
      palette.formatter <- if (x %in% recycle_pals) "recycle" else "interpolate"
    }
    register_colortheme(
      name = x, source = "MetBrewer", type = type, env = env,
      overwrite = overwrite,
      kernel = c(
        text = "function(...) as.vector(do.call(met.brewer, list(...)))",
        namespace = "MetBrewer"
      ),
      kernel.args = list(
        name = x, direction = 1L, override.order = FALSE
      ),
      options = list(
        kernel.size = length(pals[[x]][[1L]]),
        reverse.method = "kernel.args$direction <- - kernel.args$direction",
        ramp.rescaler = switch(
          x, NULL,
          Ingres = c(0.1, 1), Isfahan1 = c(0, 0.9), Cassatt1 = c(0, 0.9)
        ),
        ramp.steps = length(pals[[x]][[1L]]),
        palette.formatter = palette.formatter
      )
    )
  }
  TRUE
}

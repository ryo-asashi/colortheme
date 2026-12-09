# R/colortheme_registry.R

#' List, Register, Import, and Configure Color Themes
#'
#' @description
#' \code{colorthemes()} returns a data frame listing available color themes in the registry.
#' \code{register_colortheme()} registers a single custom color theme into the registry.
#' \code{import_colorthemes()} imports pre-defined themes from \pkg{colortheme} and optional external packages.
#' \code{colortheme_options()} sets or retrieves global package options.
#'
#' @details
#' \code{colorthemes()} extracts metadata from the registry environment and structures it into a data frame, allowing users to discover themes by \code{name}, \code{source}, and \code{type} (with case-insensitive prefix matching).
#'
#' \code{register_colortheme()} takes a color vector, a color-generating function, or an existing \code{"colortheme"} object and registers it under a specified \code{name} and \code{source} (defaulting to \code{"custom/newtheme"}).
#' To keep the registry lightweight, the \code{kernel} argument supports lazy loading: pass a character vector or list of length 2 where the first element is an R expression returning a kernel (e.g., \code{"rainbow"}) and the second is the namespace (e.g., \code{"grDevices"}).
#'
#' \code{import_colorthemes()} batch-imports themes from supported sources (\code{"colortheme"}, \code{"grDevices"}, \code{"viridisLite"}, \code{"RColorBrewer"}, \code{"khroma"}, \code{"scico"}, and \code{"MetBrewer"}) into \code{env}.
#'
#' \code{colortheme_options()} provides a scoped interface to R's global \code{\link[base]{options}()}, automatically prefixing option names with \code{colortheme.}. Supported options are \code{"sequential"}, \code{"diverging"}, \code{"qualitative"} (default theme names or objects), and \code{"registry"} (the active registry environment).
#'
#' @param name for \code{colorthemes()}, a character vector of theme names to match (case-insensitive prefix matching). For \code{register_colortheme()}, a single string for the new theme name.
#' @param source for \code{colorthemes()} and \code{import_colorthemes()}, a character vector of sources to match (case-insensitive prefix matching). For \code{register_colortheme()}, a single string for the source name.
#' @param type a character string or vector specifying the theme type(s): \code{"sequential"}, \code{"diverging"}, or \code{"qualitative"}.
#' @param env an environment where color themes are registered. Defaults to the package registry (\code{getOption("colortheme.registry")}).
#' @param kernel a color vector, a palette function, a ramp function, a \code{"colortheme"} object, or a length-2 character vector/list for lazy evaluation. If \code{NULL}, the theme is removed.
#' @param kernel.args a list of arguments passed to the color kernel.
#' @param options a list of option values controlling the color theme's behavior.
#' @param overwrite for \code{register_colortheme()} and \code{import_colorthemes()}, logical. If \code{FALSE}, existing themes with the same \code{name} and \code{source} in \code{env} are not overwritten.
#' @param quiet logical. If \code{FALSE}, informs the user if an optional package is not installed or fails to import.
#' @param ... for \code{colortheme_options()}, options to be defined in \code{name = value} form, a single named list of options, or character strings specifying option names to retrieve.
#'
#' @returns
#' \itemize{
#'   \item \code{colorthemes()}: A data frame with columns \code{"name"}, \code{"source"}, and \code{"type"}.
#'   \item \code{register_colortheme()}: Invisibly returns the metadata of the previous theme that was overwritten (or \code{NULL} if none existed; returns the existing metadata if \code{overwrite = FALSE} and the theme already exists).
#'   \item \code{import_colorthemes()}: Invisibly returns a character vector of source names that were imported.
#'   \item \code{colortheme_options()}: A named list of current option values (when called with no arguments or character strings), or invisibly a named list of previous values (when setting options).
#' }
#'
#' @seealso \code{\link{colortheme}}
#'
#' @examples
#' # List all available themes
#' head(colorthemes())
#'
#' # Case-insensitive prefix matching
#' colorthemes(name = "ma")
#'
#' # Register a custom theme and remove it afterward
#' register_colortheme(
#'   kernel = c("#264653", "#2a9d8f", "#e9c46a", "#f4a261", "#e76f51"),
#'   name = "sand", source = "custom", type = "sequential"
#' )
#' colorthemes(name = "sand")
#' register_colortheme(NULL, name = "sand", source = "custom")
#'
#' # View, modify, and restore global options
#' colortheme_options()
#' old <- colortheme_options(sequential = "Viridis")
#' colortheme_options("sequential")
#' colortheme_options(old)
#' @name colorthemes
NULL


# local helpers

colortheme_env <- new.env(parent = emptyenv())


colortheme_registry <- function() {
  getOption("colortheme.registry", default = colortheme_env)
}


colortheme_default <- function(
    type = c("sequential", "diverging", "qualitative"), use.options = TRUE
) {
  type <- match.arg(type)
  package_default <- switch(
    type, sequential = "bluescale", diverging = "azurerose", qualitative = "hcl"
  )
  if (!use.options) return(package_default)
  getOption(paste0("colortheme.", type), default = package_default)
}


# exports

#' @rdname colorthemes
#' @export colorthemes
colorthemes <- function(name = NULL, source = NULL, type = NULL, env = NULL) {
  env <- env %||% colortheme_registry()
  nst <- c("name", "source", "type")
  err <- data.frame(
    name = character(),
    source = character(),
    type = character(),
    stringsAsFactors = FALSE
  )
  lenv <- as.list(env)
  if (!is.null(name)) {
    orgs <- names(lenv)
    nms <- unique(unlist(lapply(name, function(nm) {
      orgs[startsWith(tolower(orgs), tolower(nm))]
    }), use.names = FALSE))
    lenv <- lenv[nms]
  }
  if (length(lenv) == 0L) return(err)
  collect <- function(x, source = NULL) {
    if (!is.null(source)) {
      nms <- names(x)
      srcs <- unique(unlist(lapply(source, function(src) {
        nms[startsWith(tolower(nms), tolower(src))]
      }), use.names = FALSE))
      x <- x[srcs]
    }
    if (!is.list(x) || length(x) == 0L)
      return(matrix(NA_character_, nrow = 3, ncol = 0))
    vapply(
      X = x,
      FUN = function(y) {
        if (is.list(y) && all(nst %in% names(y))) {
          z <- y[nst]
          if (all(vapply(z, is.character, logical(1L))) && all(lengths(z) == 1L))
            return(unlist(z, use.names = FALSE))
        }
        rep.int(NA_character_, 3L)
      },
      FUN.VALUE = character(3L)
    )
  }
  res <- lapply(lenv, collect, source = source)
  mat <- do.call(cbind, res)
  if (is.null(mat) || NCOL(mat) == 0L) return(err)
  res <- as.data.frame(t(mat), stringsAsFactors = FALSE)
  res <- stats::setNames(res, nst)
  res <- res[rowSums(is.na(res)) < 3L, , drop = FALSE]
  if (!is.null(type)) {
    type <- match.arg(
      type, c("sequential", "diverging", "qualitative"), several.ok = TRUE
    )
    res <- res[res$type %in% type, , drop = FALSE]
  }
  if (nrow(res) == 0L) return(err)
  res <- res[order(res$type, res$name, res$source), , drop = FALSE]
  rownames(res) <- NULL
  res
}


#' @rdname colorthemes
#' @export register_colortheme
register_colortheme <- function(
    kernel, kernel.args = list(), options = list(), name = "newtheme",
    source = "custom", type = NULL, env = NULL, overwrite = TRUE
) {
  env <- env %||% colortheme_registry()
  if (is.null(kernel)) {
    old <- if (exists(name, envir = env, inherits = FALSE)) {
      env[[name]][[source]]
    } else NULL
    env[[name]][[source]] <- NULL
    if (length(env[[name]]) == 0L) remove(list = name, envir = env)
    return(invisible(old))
  }
  if (is_colortheme(kernel)) {
    args <- as.list(kernel)[c("kernel", "kernel.args", "options", "type")]
    args$name <- name %||% kernel$name
    args$source <- source %||% kernel$source
    args$env <- env
    args$overwrite <- overwrite
    return(do.call(register_colortheme, args))
  }
  if (!is.character(name) || length(name) != 1L)
    stop("'name' must be a character string of length 1", call. = FALSE)
  if (grepl("(/|_r$|@|\\?)", name))
    stop("'name' must not contain the reserved characters: '/', '_r', '@', or '?'", call. = FALSE)
  if (!is.character(source) || length(source) != 1L)
    stop("'source' must be a character string of length 1", call. = FALSE)
  old <- if (exists(name, envir = env, inherits = FALSE)) {
    env[[name]][[source]]
  } else NULL
  if (!isTRUE(overwrite) && !is.null(old)) {
    return(invisible(old))
  }
  lazy_load_kernel(kernel, args = kernel.args)
  if (!is.list(kernel.args))
    stop("'kernel.args' must be a list", call. = FALSE)
  if (!is.list(options))
    stop("'options' must be a list", call. = FALSE)
  type <- match.arg(type, c("sequential", "diverging", "qualitative"))
  new <- list(
    kernel = kernel, kernel.args = kernel.args,
    options = options, name = name, source = source, type = type
  )
  env[[name]][[source]] <- new
  invisible(old)
}


#' @rdname colorthemes
#' @export colortheme_options
colortheme_options <- function(...) {
  args <- list(...)
  if (length(args) == 0L) {
    opts <- options()
    opts <- opts[grep("^colortheme\\.", names(opts))]
    if (length(opts) == 0L) return(NULL)
    names(opts) <- sub("^colortheme\\.", "", names(opts))
    return(opts)
  }
  if (length(args) == 1L && is.list(args[[1L]]) && !is.null(names(args[[1L]]))) {
    args <- args[[1L]]
  }
  if (is.null(names(args)) && all(vapply(args, is.character, logical(1L)))) {
    nms <- unlist(args)
    req <- paste0("colortheme.", nms)
    res <- lapply(req, getOption)
    names(res) <- nms
    return(res)
  }
  if (is.null(names(args)) || any(names(args) == "")) {
    stop("options must be specified as 'name = value'", call. = FALSE)
  }
  valid <- c("registry", "sequential", "diverging", "qualitative")
  new <- list()
  for (nm in names(args)) {
    if (!nm %in% valid) {
      warning(
        sprintf("option '%s' might be a typo: expected one of %s",
                nm, paste(paste0("'", valid, "'"), collapse = ", ")),
        call. = FALSE
      )
    }
    new[[paste0("colortheme.", nm)]] <- args[[nm]]
  }
  old <- options(new)
  names(old) <- sub("^colortheme\\.", "", names(old))
  invisible(old)
}


# internal initialization helpers
init_colortheme <- function(
    overwrite.options = FALSE, env = NULL, clear.env = FALSE
) {
  set_colortheme_options(overwrite = overwrite.options, env = env)
  env <- env %||% colortheme_registry()
  if (isTRUE(clear.env)) {
    rm(list = ls(envir = env, all.names = TRUE), envir = env)
  }
  import_colorthemes(source = NULL, env = env, overwrite = TRUE, quiet = TRUE)
  invisible(env)
}


set_colortheme_options <- function(overwrite = FALSE, env = NULL) {
  ops <- list(
    colortheme.registry    = env %||% colortheme_env,
    colortheme.sequential  = colortheme_default("sequential", use.options = FALSE),
    colortheme.diverging   = colortheme_default("diverging", use.options = FALSE),
    colortheme.qualitative = colortheme_default("qualitative", use.options = FALSE)
  )
  if (!overwrite) {
    toset <- !(names(ops) %in% names(options()))
    ops <- ops[toset]
  }
  if (length(ops) > 0L) options(ops)
  invisible(ops)
}


#' @rdname colorthemes
#' @export import_colorthemes
import_colorthemes <- function(
    source = NULL, env = NULL, overwrite = TRUE, quiet = TRUE
) {
  env <- env %||% colortheme_registry()
  all_sources <- c(
    "colortheme",
    "grDevices",
    "viridisLite",
    "RColorBrewer",
    "scico",
    "khroma",
    "MetBrewer"
  )
  if (is.null(source)) {
    source <- all_sources
  } else {
    idx <- unique(unlist(lapply(source, function(s) {
      which(startsWith(tolower(all_sources), tolower(s)))
    }), use.names = FALSE))
    if (length(idx) == 0L) {
      stop("no valid 'source' found; expected one of: ",
           paste(all_sources, collapse = ", "), call. = FALSE)
    }
    source <- all_sources[idx]
  }

  imported <- character(0L)
  for (src in source) {
    fn <- switch(
      src,
      colortheme   = import_themes_colortheme,
      grDevices    = import_themes_grDevices,
      viridisLite  = import_themes_viridisLite,
      RColorBrewer = import_themes_RColorBrewer,
      khroma       = import_themes_khroma,
      scico        = import_themes_scico,
      MetBrewer    = import_themes_MetBrewer
    )
    ok <- tryCatch(
      isTRUE(fn(env = env, overwrite = overwrite, quiet = quiet)),
      error = function(e) {
        if (!quiet) {
          warning(
            sprintf("failed to import themes from '%s': %s", src, conditionMessage(e)),
            call. = FALSE
          )
        }
        FALSE
      }
    )
    if (ok) {
      imported <- c(imported, src)
    }
  }
  invisible(imported)
}

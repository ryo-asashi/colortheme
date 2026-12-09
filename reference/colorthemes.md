# List, Register, Import, and Configure Color Themes

`colorthemes()` returns a data frame listing available color themes in
the registry. `register_colortheme()` registers a single custom color
theme into the registry. `import_colorthemes()` imports pre-defined
themes from colortheme and optional external packages.
`colortheme_options()` sets or retrieves global package options.

## Usage

``` r
colorthemes(name = NULL, source = NULL, type = NULL, env = NULL)

register_colortheme(
  kernel,
  kernel.args = list(),
  options = list(),
  name = "newtheme",
  source = "custom",
  type = NULL,
  env = NULL,
  overwrite = TRUE
)

colortheme_options(...)

import_colorthemes(source = NULL, env = NULL, overwrite = TRUE, quiet = TRUE)
```

## Arguments

- name:

  for `colorthemes()`, a character vector of theme names to match
  (case-insensitive prefix matching). For `register_colortheme()`, a
  single string for the new theme name.

- source:

  for `colorthemes()` and `import_colorthemes()`, a character vector of
  sources to match (case-insensitive prefix matching). For
  `register_colortheme()`, a single string for the source name.

- type:

  a character string or vector specifying the theme type(s):
  `"sequential"`, `"diverging"`, or `"qualitative"`.

- env:

  an environment where color themes are registered. Defaults to the
  package registry (`getOption("colortheme.registry")`).

- kernel:

  a color vector, a palette function, a ramp function, a `"colortheme"`
  object, or a length-2 character vector/list for lazy evaluation. If
  `NULL`, the theme is removed.

- kernel.args:

  a list of arguments passed to the color kernel.

- options:

  a list of option values controlling the color theme's behavior.

- overwrite:

  for `register_colortheme()` and `import_colorthemes()`, logical. If
  `FALSE`, existing themes with the same `name` and `source` in `env`
  are not overwritten.

- ...:

  for `colortheme_options()`, options to be defined in `name = value`
  form, a single named list of options, or character strings specifying
  option names to retrieve.

- quiet:

  logical. If `FALSE`, informs the user if an optional package is not
  installed or fails to import.

## Value

- `colorthemes()`: A data frame with columns `"name"`, `"source"`, and
  `"type"`.

- `register_colortheme()`: Invisibly returns the metadata of the
  previous theme that was overwritten (or `NULL` if none existed;
  returns the existing metadata if `overwrite = FALSE` and the theme
  already exists).

- `import_colorthemes()`: Invisibly returns a character vector of source
  names that were imported.

- `colortheme_options()`: A named list of current option values (when
  called with no arguments or character strings), or invisibly a named
  list of previous values (when setting options).

## Details

`colorthemes()` extracts metadata from the registry environment and
structures it into a data frame, allowing users to discover themes by
`name`, `source`, and `type` (with case-insensitive prefix matching).

`register_colortheme()` takes a color vector, a color-generating
function, or an existing `"colortheme"` object and registers it under a
specified `name` and `source` (defaulting to `"custom/newtheme"`). To
keep the registry lightweight, the `kernel` argument supports lazy
loading: pass a character vector or list of length 2 where the first
element is an R expression returning a kernel (e.g., `"rainbow"`) and
the second is the namespace (e.g., `"grDevices"`).

`import_colorthemes()` batch-imports themes from supported sources
(`"colortheme"`, `"grDevices"`, `"viridisLite"`, `"RColorBrewer"`,
`"khroma"`, `"scico"`, and `"MetBrewer"`) into `env`.

`colortheme_options()` provides a scoped interface to R's global
[`options()`](https://rdrr.io/r/base/options.html), automatically
prefixing option names with `colortheme.`. Supported options are
`"sequential"`, `"diverging"`, `"qualitative"` (default theme names or
objects), and `"registry"` (the active registry environment).

## See also

[`colortheme`](https://ryo-asashi.github.io/colortheme/reference/colortheme.md)

## Examples

``` r
# List all available themes
head(colorthemes())
#>         name    source      type
#> 1   ArmyRose grDevices diverging
#> 2 Benedictus MetBrewer diverging
#> 3     Berlin grDevices diverging
#> 4   Blue-Red grDevices diverging
#> 5 Blue-Red 2 grDevices diverging
#> 6 Blue-Red 3 grDevices diverging

# Case-insensitive prefix matching
colorthemes(name = "ma")
#>      name      source       type
#> 1 managua      khroma  diverging
#> 2 managua       scico  diverging
#> 3 Magenta   grDevices sequential
#> 4    Mako   grDevices sequential
#> 5   Manet   MetBrewer sequential
#> 6   magma viridisLite sequential
#> 7    mako viridisLite sequential

# Register a custom theme and remove it afterward
register_colortheme(
  kernel = c("#264653", "#2a9d8f", "#e9c46a", "#f4a261", "#e76f51"),
  name = "sand", source = "custom", type = "sequential"
)
colorthemes(name = "sand")
#>   name source       type
#> 1 sand custom sequential
register_colortheme(NULL, name = "sand", source = "custom")

# View, modify, and restore global options
colortheme_options()
#> $diverging
#> [1] "azurerose"
#> 
#> $qualitative
#> [1] "hcl"
#> 
#> $registry
#> <environment: 0x5b5b3e9bd6e0>
#> 
#> $sequential
#> [1] "bluescale"
#> 
old <- colortheme_options(sequential = "Viridis")
colortheme_options("sequential")
#> $sequential
#> [1] "Viridis"
#> 
colortheme_options(old)
```

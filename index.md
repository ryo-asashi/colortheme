# colortheme

**colortheme** is a lightweight R package providing a unified interface
for managing, customizing, and applying qualitative, sequential, and
diverging color themes.

It acts as a versatile bridge between base R graphics, custom color
definitions, and popular palette collections (**grDevices**,
**viridisLite**, **RColorBrewer**, **khroma**, **scico**, and
**MetBrewer**), while offering seamless scale integration for
**ggplot2**.

## Cheatsheets

![](reference/figures/colortheme_cheatsheet_1.png)![](reference/figures/colortheme_cheatsheet_2.png)

## Features

1.  **Unified Dispatcher
    ([`colortheme()`](https://ryo-asashi.github.io/colortheme/reference/colortheme.md))**:
    Effortlessly retrieve registered themes by name, build themes from
    color vectors or functions, or modify existing themes on the fly.
2.  **Compact Query Syntax**: Customize themes instantly using query
    strings (e.g., reversing order with `_r`, specifying types with
    `@qual`, discretizing gradients with `?ramp.steps=5`, or adjusting
    transparency with `?alpha=0.5;na.color='gray'`).
3.  **Dual Functional Interface**: Extract discrete palette functions
    (`$palette(n)`) or continuous/stepped color ramp functions
    (`$ramp(x)`) from any theme.
4.  **Base R Data Mapping
    ([`map_to_colors()`](https://ryo-asashi.github.io/colortheme/reference/map_to_colors.md))**:
    Directly map discrete or continuous vectors into hexadecimal color
    codes for base R plots.
5.  **Seamless ggplot2 Scales**: Automatically apply discrete or
    continuous scales using
    [`scale_color_theme()`](https://ryo-asashi.github.io/colortheme/reference/scale_color_theme.md)
    and
    [`scale_fill_theme()`](https://ryo-asashi.github.io/colortheme/reference/scale_color_theme.md),
    complete with proper midpoint handling for diverging palettes.

## Installation

You can install the development version from GitHub:

``` r

# install.packages("pak")
pak::pak("ryo-asashi/colortheme")
```

## Quick Start & Core Concepts

### 1. Discovering and Retrieving Themes

[`colorthemes()`](https://ryo-asashi.github.io/colortheme/reference/colorthemes.md)
helps to find a color theme. You can filter the registry by name,
source, or type using case-insensitive prefix matching.

``` r

library(colortheme)

# Find color themes matching "ma"
colorthemes("ma")
#>      name      source       type
#> 1 managua      khroma  diverging
#> 2 managua       scico  diverging
#> 3 Magenta   grDevices sequential
#> 4   magma viridisLite sequential
#> 5    mako viridisLite sequential
#> 6    Mako   grDevices sequential
#> 7   Manet   MetBrewer sequential

# Find qualitative color themes from a specific source
colorthemes(source = "RColorBrewer", type = "qualitative")
#>      name       source        type
#> 1  Accent RColorBrewer qualitative
#> 2   Dark2 RColorBrewer qualitative
#> 3  Paired RColorBrewer qualitative
#> 4 Pastel1 RColorBrewer qualitative
#> 5 Pastel2 RColorBrewer qualitative
#> 6    Set1 RColorBrewer qualitative
#> 7    Set2 RColorBrewer qualitative
#> 8    Set3 RColorBrewer qualitative
```

Once you find a theme,
[`colortheme()`](https://ryo-asashi.github.io/colortheme/reference/colortheme.md)
serves as the central interface to load and use it. You can retrieve
pre-defined palettes or apply the compact query syntax to reverse
colors, change types, or inject options.

``` r

# Retrieve a built-in sequential theme and generate colors
ct <- colortheme("Viridis")
plot(ct, text = "Viridis")
```

![](reference/figures/README-colortheme-1.png)

``` r

ct$ramp(seq.int(0, 1, length.out = 5))
#> [1] "#4B0055" "#00588B" "#009B95" "#53CC67" "#FDE333"

# Use query syntax for on-the-fly modifications
ct_custom <- colortheme("grDevices/Zissou 1_r@qual?kernel.size=7")
plot(ct_custom, text = "Zissou 1 (customized)")
```

![](reference/figures/README-colortheme-2.png)

``` r

ct_custom$palette(7L)
#> [1] "#F5191C" "#E87700" "#E8A419" "#EACB2B" "#9FC095" "#56B29E" "#3B99B1"
```

### 2. Extracting Palette and Ramp Functions

Using
[`as_palette()`](https://ryo-asashi.github.io/colortheme/reference/as_palette.md)
and
[`as_ramp()`](https://ryo-asashi.github.io/colortheme/reference/as_palette.md),
you can easily extract clean color-generating functions for custom
graphics workflows.

``` r

# Extract a discrete palette function taking n
pal <- as_palette("Okabe-Ito")
pal(6L)
#> [1] "#000000" "#E69F00" "#56B4E9" "#009E73" "#F0E442" "#0072B2"

# Extract a continuous ramp function taking x in [0, 1]
ramp <- as_ramp("bluescale")
ramp(c(0, 0.5, 1.0))
#> [1] "#132B43" "#336A98" "#56B1F7"
```

### 3. Direct Mapping for Base R Graphics (`map_to_colors()`)

[`map_to_colors()`](https://ryo-asashi.github.io/colortheme/reference/map_to_colors.md)
automatically handles factor/character variables (qualitative) and
numeric vectors (sequential/diverging) with proper scaling and `NA`
management.

``` r

# Continuous mapping (Sequential & Step-wise sequential)
par(mfrow = c(1L, 2L), mar = c(3, 3, 1, 1))
plot(cars, col = map_to_colors(cars$speed), pch = 19, cex = 1.2)
plot(cars, col = map_to_colors(cars$speed, "ukiyoe@seq"), pch = 19, cex = 1.2)
```

![](reference/figures/README-plot_graphics-1.png)

``` r


# Discrete mapping (Qualitative)
plot(iris$Sepal.Length, iris$Sepal.Width,
     col = map_to_colors(iris$Species), pch = 19, cex = 1.2)
plot(iris$Sepal.Length, iris$Sepal.Width,
     col = map_to_colors(iris$Species, "muted"), pch = 19, cex = 1.2)
```

![](reference/figures/README-plot_graphics-2.png)

### 4. Integration with **ggplot2**

[`scale_color_theme()`](https://ryo-asashi.github.io/colortheme/reference/scale_color_theme.md)
automatically detects whether the theme is qualitative or continuous,
configuring appropriate **ggplot2** scales under the hood. Diverging
themes automatically leverage
[`scales::rescale_mid()`](https://scales.r-lib.org/reference/rescale_mid.html)
when a midpoint is specified.

``` r

library(ggplot2)

# Qualitative scale
ggplot(iris, aes(Sepal.Length, Sepal.Width, colour = Species)) +
  geom_point(size = 3) +
  scale_color_theme("Set2")
```

![](reference/figures/README-plot_ggplot2-1.png)

``` r


# Continuous diverging scale with custom midpoint
ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_tile() +
  scale_fill_theme("Cividis", middle = 0.02)
```

![](reference/figures/README-plot_ggplot2-2.png)

### 5. Highlighting & Step Coloring

You can emphasize specific categories or quantize continuous gradients
into discrete intervals directly through the query string—without
modifying your data or switching scale functions.

- **Discrete Highlighting (`"highlight"`)**: Emphasizes target
  categories specified by `which` using `accent` colors while keeping
  others in `base` gray. Supports negative indices (e.g., `-1` for the
  last category) and [`list()`](https://rdrr.io/r/base/list.html) inputs
  to group multiple categories under the same accent color.

``` r

# Discrete highlighting (emphasize the 1st category)
ggplot(iris, aes(Sepal.Length, Sepal.Width, colour = Species)) +
  geom_point(size = 3) +
  scale_color_theme("highlight")
```

![](reference/figures/README-programmable-themes-1.png)

``` r


# Discrete highlighting (emphasize the 2nd category and the 3rd category)
ggplot(iris, aes(Sepal.Length, Sepal.Width, colour = Species)) +
  geom_point(size = 3) +
  scale_color_theme("highlight_r?which=list(2L, -1L)")
```

![](reference/figures/README-programmable-themes-2.png)

- **Stepped / Binned Ramps (`?ramp.steps=...`)**: Any theme can be
  converted into a stepped ramp by setting `ramp.steps` to an integer
  $`k`$ (for $`k`$ equal bins) or a numeric vector of cutoffs in
  $`(0, 1)`$.

``` r

# Step-wise diverging scale (quantize 'Temps' into 12 discrete bands)
ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_tile() +
  scale_fill_theme("Temps?ramp.steps=12L", middle = 0.02)
```

![](reference/figures/README-stepwise-themes-1.png)

``` r


# Step-wise qualitative scale (use 'ukiyoe' colors as discrete bands)
ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_tile() +
  scale_fill_theme("ukiyoe@s")
```

![](reference/figures/README-stepwise-themes-2.png)

## Function Reference

- **Theme Construction & Modification**:
  [`colortheme()`](https://ryo-asashi.github.io/colortheme/reference/colortheme.md),
  [`as_palette()`](https://ryo-asashi.github.io/colortheme/reference/as_palette.md),
  [`as_ramp()`](https://ryo-asashi.github.io/colortheme/reference/as_palette.md)
- **Registry & Discovery**:
  [`colorthemes()`](https://ryo-asashi.github.io/colortheme/reference/colorthemes.md),
  [`register_colortheme()`](https://ryo-asashi.github.io/colortheme/reference/colorthemes.md),
  [`colortheme_options()`](https://ryo-asashi.github.io/colortheme/reference/colorthemes.md),
  [`import_colorthemes()`](https://ryo-asashi.github.io/colortheme/reference/colorthemes.md)
- **Base R Mapping**:
  [`map_to_colors()`](https://ryo-asashi.github.io/colortheme/reference/map_to_colors.md)
- **ggplot2 Scales**:
  [`scale_color_theme()`](https://ryo-asashi.github.io/colortheme/reference/scale_color_theme.md),
  [`scale_colour_theme()`](https://ryo-asashi.github.io/colortheme/reference/scale_color_theme.md),
  [`scale_fill_theme()`](https://ryo-asashi.github.io/colortheme/reference/scale_color_theme.md)

# EM-DAT R Tutorial 1: Basic Operations and Plotting

This tutorial shows basic examples on how to load, handle, and plot the
EM-DAT data using the [`dplyr`](https://dplyr.tidyverse.org/) data
manipulation package and the [`ggplot2`](https://ggplot2.tidyverse.org/)
plotting library, both part of the
[tidyverse](https://www.tidyverse.org/).

## Load Packages

The appropriate package versions are defined in the `renv.lock` file of
the project root directory. Refer to the project README.md file for the
installation instructions. After loading the packages, we set a default
theme for `ggplot2` outputs. This step is not necessary but ensures
consistency across plots, without the need to specify the use of
`theme_minimal()` for each plot recipe.

    # automatic in rstudio or positron
    # renv::activate()
    # renv::restore()
    library(readxl) # read Excel files
    library(dplyr) # data manipulation
    library(tidyr) # data reshaping
    library(ggplot2) # plotting library
    set_theme(theme_minimal())

> **Note**: As the `scales` package will also be punctually called, it
> is also part of the environment installation. For example when calling
> the `scales::label_number()` function, we directly access hte package
> without loading all of its contents in the R session.

## Load EM-DAT

To load EM-DAT:

- Download the EM-DAT data at <https://public.emdat.be/> (registration
  is required, see the EM-DAT Documentation page on [Data
  Accessibility](https://doc.emdat.be/docs/data-accessibility/)). This
  tutorial uses the [EM-DAT Archive published on
  Dataverse](https://doi.org/10.14428/DVN/I0LTPH), which covers the
  years 1900 to 2024;
- Use the
  [`read_excel`](https://readxl.tidyverse.org/reference/read_excel.html)
  function to load and parse the data into a `tibble`, R’s modern take
  on the `data.frame`;
- Check if the data has been successfully parsed with the
  [`glimpse`](https://dplyr.tidyverse.org/reference/glimpse.html)
  function from the `dplyr` library.

> **Notes**:
>
> 1.  We set `guess_max = Inf` so that `read_excel` scans every row
>     before deciding each column’s type. By default it only inspects
>     the first 1000 rows, which would mistype the sparsely populated
>     columns at the end of the table.
> 2.  Another option is to export the `.xlsx` file into a `.csv`, and
>     use the
>     [`read_csv`](https://readr.tidyverse.org/reference/read_delim.html)
>     function from the `readr` package;
> 3.  If not in the same folder as the R script, replace the filename
>     with the relative path or the full path, e.g.,
>     `E:/MyDATa/260430_emdat_archive.xlsx`.

    # modify file name or path as needed
    df <- read_excel("data/260430_emdat_archive.xlsx", guess_max = Inf)

    ## Warning: `guess_max` is a very large value, setting to `21474836` to avoid exhausting memory

    glimpse(df, width = 80)

    ## Rows: 26,946
    ## Columns: 47
    ## $ DisNo.                                      <chr> "1900-0003-USA", "1900-000…
    ## $ Historic                                    <chr> "Yes", "Yes", "Yes", "Yes"…
    ## $ `Classification Key`                        <chr> "nat-met-sto-tro", "tec-in…
    ## $ `Disaster Group`                            <chr> "Natural", "Technological"…
    ## $ `Disaster Subgroup`                         <chr> "Meteorological", "Industr…
    ## $ `Disaster Type`                             <chr> "Storm", "Fire (Industrial…
    ## $ `Disaster Subtype`                          <chr> "Tropical cyclone", "Fire …
    ## $ `External IDs`                              <chr> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Event Name`                                <chr> NA, NA, NA, "Gastroenterit…
    ## $ ISO                                         <chr> "USA", "USA", "JAM", "JAM"…
    ## $ Country                                     <chr> "United States of America"…
    ## $ Subregion                                   <chr> "Northern America", "North…
    ## $ Region                                      <chr> "Americas", "Americas", "A…
    ## $ Location                                    <chr> "Galveston (Texas)", "Hobo…
    ## $ Origin                                      <chr> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Associated Types`                          <chr> "Avalanche (Snow, Debris)"…
    ## $ `OFDA/BHA Response`                         <chr> "No", "No", "No", "No", "N…
    ## $ Appeal                                      <chr> "No", "No", "No", "No", "N…
    ## $ Declaration                                 <chr> "No", "No", "No", "No", "N…
    ## $ `AID Contribution ('000 US$)`               <dbl> NA, NA, NA, NA, NA, NA, NA…
    ## $ Magnitude                                   <dbl> 220.0, NA, NA, NA, NA, 5.9…
    ## $ `Magnitude Scale`                           <chr> "Kph", "m3", "Km2", "Vacci…
    ## $ Latitude                                    <dbl> NA, NA, NA, NA, NA, 40.30,…
    ## $ Longitude                                   <dbl> NA, NA, NA, NA, NA, 43.1, …
    ## $ `River Basin`                               <chr> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Start Year`                                <dbl> 1900, 1900, 1900, 1900, 19…
    ## $ `Start Month`                               <dbl> 9, 6, 1, 1, 7, 7, NA, NA, …
    ## $ `Start Day`                                 <dbl> 8, 30, 6, 13, 7, 12, NA, N…
    ## $ `End Year`                                  <dbl> 1900, 1900, 1900, 1900, 19…
    ## $ `End Month`                                 <dbl> 9, 6, 1, 1, 7, 7, NA, NA, …
    ## $ `End Day`                                   <dbl> 8, 30, 6, 13, 7, 12, NA, N…
    ## $ `Total Deaths`                              <dbl> 6000, 300, 300, 30, 30, 14…
    ## $ `No. Injured`                               <dbl> NA, NA, NA, NA, NA, NA, NA…
    ## $ `No. Affected`                              <dbl> NA, NA, NA, NA, NA, NA, NA…
    ## $ `No. Homeless`                              <dbl> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Total Affected`                            <dbl> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Reconstruction Costs ('000 US$)`           <dbl> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Reconstruction Costs, Adjusted ('000 US$)` <dbl> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Insured Damage ('000 US$)`                 <dbl> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Insured Damage, Adjusted ('000 US$)`       <dbl> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Total Damage ('000 US$)`                   <dbl> 30000, NA, NA, NA, NA, NA,…
    ## $ `Total Damage, Adjusted ('000 US$)`         <dbl> 1131126, NA, NA, NA, NA, N…
    ## $ CPI                                         <dbl> 2.652223, 2.652223, 2.6522…
    ## $ `Admin Units`                               <chr> NA, NA, NA, NA, NA, NA, NA…
    ## $ `GADM Admin Units`                          <chr> NA, NA, NA, NA, NA, NA, NA…
    ## $ `Entry Date`                                <chr> "2004-10-18", "2003-07-01"…
    ## $ `Last Update`                               <chr> "2023-10-17", "2023-09-25"…

## Example 1: Japan Earthquake Data

### Filtering

In this first case, we will focus on the EM-DAT earthquakes in Japan
from the years 2000 to 2023. We first create a filter for the columns
`Disaster Type`, `ISO` and `Start Year`. In this first preview, we only
print the columns `Start Year`, `Magnitude`, `Total Deaths`, and
`Total Affected` for the first five entries using the
[`head`](https://rdrr.io/r/utils/head.html) function.

> **Notes**:
>
> 1.  Column names containing spaces or special characters must be
>     wrapped in backticks in R, e.g. `` `Start Year` ``.
> 2.  We use the native pipe operator `|>` to chain operations, passing
>     the result of the left-hand function as the first argument of the
>     next (on the right side of the pipe). Keep in mind that there are
>     [notable
>     differences](https://opensource.posit.co/blog/2023-04-21_base-vs-magrittr-pipe/)
>     between the R native pipe `|>` and other package-provided pipes
>     (from `dplyr` or `magrittr`).
> 3.  The archive file covers the years 1900 to 2024, so we set an
>     explicit lower bound on `Start Year`. For further details about
>     the columns, we refer to the EM-DAT Documentation page [EM-DAT
>     Public
>     Table](https://doc.emdat.be/docs/data-structure-and-content/emdat-public-table/).

    eq_jpn <- df |>
      filter(
        # must meet all the conditions (AND/conjunction)
        `Disaster Type` == "Earthquake",
        ISO == "JPN",
        `Start Year` >= 2000,
        `Start Year` <= 2023
      ) |>
      select(`Start Year`, Magnitude, `Total Deaths`, `Total Affected`)

    head(eq_jpn, 5)

    ## # A tibble: 5 × 4
    ##   `Start Year` Magnitude `Total Deaths` `Total Affected`
    ##          <dbl>     <dbl>          <dbl>            <dbl>
    ## 1         2000       6.1              1              100
    ## 2         2019       6.4             NA              460
    ## 3         2016       7               49           298432
    ## 4         2016       6.2             NA              493
    ## 5         2011       9.1          19846           368820

### Grouping

We then group the data to aggregate the number of earthquake events by
year and plot the results.

- Use the [`count`](https://dplyr.tidyverse.org/reference/count.html)
  function to tally the number of rows per group, providing a column
  name, `Start Year` in this case;
- Plot the results using
  [`ggplot2`](https://ggplot2.tidyverse.org/reference/ggplot.html) with
  a [`geom_col`](https://ggplot2.tidyverse.org/reference/geom_bar.html)
  layer. It renders individual values of the dataset passed to the
  `ggplot` function, which is fine here as we already aggregated our
  data per `Start Year`.

<!-- -->

    eq_cnt <- eq_jpn |> count(`Start Year`, name = "Count")

    ggplot(eq_cnt, aes(x = `Start Year`, y = Count)) +
      geom_col()

![](/home/watheletva/Projects/github.com/emdat/r_tutorials/preview/r_tutorial_1_basic_operations_and_plotting_files/figure-markdown_strict/unnamed-chunk-4-1.png)

### Customize Chart

A `ggplot` is built by adding layers with the `+` operator. To refine
the chart, we add labels for the axis and a plot title.

    ggplot(eq_cnt, aes(x = `Start Year`, y = Count)) +
      geom_col() +
      labs(
        x = "Year",
        y = "N° of Earthquakes",
        title = "EM-DAT Earthquakes in Japan (2000-2023)"
      )

![](/home/watheletva/Projects/github.com/emdat/r_tutorials/preview/r_tutorial_1_basic_operations_and_plotting_files/figure-markdown_strict/unnamed-chunk-5-1.png)

## Example 2: Comparing Regions (continents)

Let us compare earthquake death toll by continents. As before, we filter
the original tibble `df` according to our specific needs, including the
`Region` column.

    eq_all <- df |>
      filter(
        `Disaster Type` == "Earthquake",
        `Start Year` >= 2000,
        `Start Year` <= 2023
      ) |>
      select(`Start Year`, Magnitude, Region, `Total Deaths`)

    head(eq_all, 5)

    ## # A tibble: 5 × 4
    ##   `Start Year` Magnitude Region   `Total Deaths`
    ##          <dbl>     <dbl> <chr>             <dbl>
    ## 1         2000       5.3 Asia                  1
    ## 2         2000       4.9 Asia                 NA
    ## 3         2000       6.5 Americas              2
    ## 4         2000       4.5 Asia                  1
    ## 5         2000       6   Asia                  2

In this case,

- Use [`group_by`](https://dplyr.tidyverse.org/reference/group_by.html)
  to group based on the `Region` column;
- Use
  [`summarise`](https://dplyr.tidyverse.org/reference/summarise.html)
  with `sum` as the aggregation function for the `Total Deaths` field;
- Pass `na.rm = TRUE` to ignore missing values, which otherwise
  propagate and make the whole sum `NA` whenever a missing value is
  encountered.

<!-- -->

    eq_sum <- eq_all |>
      group_by(Region) |>
      summarise(`Total Deaths` = sum(`Total Deaths`, na.rm = TRUE))

    eq_sum

    ## # A tibble: 5 × 2
    ##   Region   `Total Deaths`
    ##   <chr>             <dbl>
    ## 1 Africa             6312
    ## 2 Americas         229066
    ## 3 Asia             552461
    ## 4 Europe              788
    ## 5 Oceania             641

Finally, let us make a horizontal bar chart of it.

- We map `Total Deaths` to the x axis and `Region` to the y axis to
  obtain horizontal bars;
- By default, the vertical axis would display the `Region` values in
  alphabetical order from bottom to top. Here we use
  [`scale_y_discrete`](https://ggplot2.tidyverse.org/reference/scale_discrete.html)
  with `limits = rev` to reverse the order in which they appear;
- use
  [`label_number`](https://scales.r-lib.org/reference/label_number.html)
  from the `scales` package to express the x axis in thousands of
  deaths.

<!-- -->

    ggplot(eq_sum, aes(x = `Total Deaths`, y = Region)) +
      geom_col() +
      scale_y_discrete(limits = rev) +
      scale_x_continuous(
        labels = scales::label_number(scale = 1e-3, suffix = "K")
      ) +
      labs(
        x = "Total Earthquake Deaths",
        y = NULL,
        title = "EM-DAT Earthquake Deaths by Regions (2000-2023)"
      )

![](/home/watheletva/Projects/github.com/emdat/r_tutorials/preview/r_tutorial_1_basic_operations_and_plotting_files/figure-markdown_strict/unnamed-chunk-8-1.png)

## Example 3: Multiple Grouping

At last, let us report the earthquake time series by continents. We
group by both `Region` and `Start Year`, and set `.groups = "drop"` so
that the result is returned as a plain, ungrouped tibble ready for
further processing. We could also use the `ungroup` function (from
`dplyr`) to do so.

    eq_region_year <- eq_all |>
      group_by(Region, `Start Year`) |>
      summarise(
        `Total Deaths` = sum(`Total Deaths`, na.rm = TRUE),
        .groups = "drop"
      )

    eq_region_year

    ## # A tibble: 97 × 3
    ##    Region `Start Year` `Total Deaths`
    ##    <chr>         <dbl>          <dbl>
    ##  1 Africa         2000              1
    ##  2 Africa         2001              0
    ##  3 Africa         2002             47
    ##  4 Africa         2003           2275
    ##  5 Africa         2004            943
    ##  6 Africa         2005             10
    ##  7 Africa         2006              8
    ##  8 Africa         2008             47
    ##  9 Africa         2009              4
    ## 10 Africa         2014              7
    ## # ℹ 87 more rows

Next, we apply the
[`pivot_wider`](https://tidyr.tidyverse.org/reference/pivot_wider.html)
function to restructure the table, spreading the regions across columns,
one row per `Start Year`.

> **Note**: Unlike many plotting libraries, `ggplot2` expects *long*
> data, where each row is one observation and grouping variables live in
> their own columns. The long `eq_region_year` table above is therefore
> already in the right shape for plotting. We still show the pivot here
> because the wide layout is convenient for reading the numbers as a
> table, and for exporting to a spreadsheet.

    eq_region_year_w <- eq_region_year |>
      pivot_wider(names_from = Region, values_from = `Total Deaths`)

    head(eq_region_year_w)

    ## # A tibble: 6 × 6
    ##   `Start Year` Africa Americas   Asia Europe Oceania
    ##          <dbl>  <dbl>    <dbl>  <dbl>  <dbl>   <dbl>
    ## 1         2000      1        9    205      0       2
    ## 2         2001      0     1317  20031      0       0
    ## 3         2002     47        0   1554     33       5
    ## 4         2003   2275       38  27300      3      NA
    ## 5         2004    943       10 226336      1      NA
    ## 6         2005     10       17  76213     NA       1

Let us plot the long table as a stacked bar chart, mapping `Region` to
the `fill` aesthetic.

    ggplot(
      eq_region_year,
      aes(x = `Start Year`, y = `Total Deaths`, fill = Region)
    ) +
      geom_col() +
      labs(y = "Total Deaths", title = "EM-DAT Earthquake Deaths by Regions")

![](/home/watheletva/Projects/github.com/emdat/r_tutorials/preview/r_tutorial_1_basic_operations_and_plotting_files/figure-markdown_strict/unnamed-chunk-11-1.png)

In order to be able to visualize the data in more detail, let us split
the chart into one panel per region using
[`facet_wrap`](https://ggplot2.tidyverse.org/reference/facet_wrap.html).
Setting `scales = "free_y"` lets each `Region` panel use its own y axis
range. Additionnaly, we pass a more generic scaler function than
previously, which works better over free scales.

    ggplot(
      eq_region_year,
      aes(x = `Start Year`, y = `Total Deaths`, fill = Region)
    ) +
      geom_col() +
      facet_wrap(~Region, ncol = 1, scales = "free_y") +
      scale_y_continuous(
        labels = scales::label_number(scale_cut = scales::cut_short_scale())
      ) +
      labs(y = "Total Deaths")

![](/home/watheletva/Projects/github.com/emdat/r_tutorials/preview/r_tutorial_1_basic_operations_and_plotting_files/figure-markdown_strict/unnamed-chunk-12-1.png)

We have just covered the most common manipulations applied to a
[`dplyr`](https://dplyr.tidyverse.org/) tibble containing the EM-DAT
data. We encourage you to continue your learning of
[dplyr](https://dplyr.tidyverse.org/) and
[ggplot2](https://ggplot2.tidyverse.org/) with the many resources
available online, starting with [R for Data
Science](https://r4ds.hadley.nz/).

If you are interested in learning the basics of making maps based on
EM-DAT data, you can also follow the [EM-DAT R Tutorial 2: Making
Maps](./r_tutorial_2_making_maps.Rmd).

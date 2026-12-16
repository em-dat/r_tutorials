# EM-DAT R Tutorial 2: Making Maps

If you have followed the [EM-DAT R Tutorial
1](./r_tutorial_1_basic_operations_and_plotting.Rmd) or are already
familiar with [`dplyr`](https://dplyr.tidyverse.org/) and
[`ggplot2`](https://ggplot2.tidyverse.org/), this second tutorial will
show you basic examples on how to make maps with the EM-DAT data using
the [`sf`](https://r-spatial.github.io/sf/) R package.

## Load Packages

The appropriate package versions are defined in the `renv.lock` file of
the project root directory. Refer to the project README.md file for the
installation instructions. After loading the packages, we set a default
theme for `ggplot2` outputs. This step is not necessary but ensures
consistency across plots, without the need to specify the use of
`theme_minimal()` for each plot recipe.

After loading the packages, we set a default theme for ggplot2 outputs.
This last step is not necessary but ensures consistency across plots,
without the need to specify the use of `theme_minimal()` for each
output.

    # automatic in rstudio or positron
    # renv::activate()
    # renv::restore()
    library(readxl) # read Excel files
    library(dplyr) # data manipulation
    library(tidyr) # data reshaping
    library(sf) # simple features: spatial vector data
    library(jsonlite) # parse JSON strings
    library(ggplot2) # plotting library
    set_theme(theme_minimal())

## Creating a World Map

To create a world map, we need the EM-DAT data and a shapefile
containing the country geometries.

**EM-DAT**: We download and load the EM-DAT data using `readxl`. As in
Tutorial 1, we use the [EM-DAT Archive
published](https://doi.org/10.14428/DVN/I0LTPH), hosted on the UCLouvain
Dataverse.

**Country Shapefile**: We download a country shapefile from [Natural
Earth Data](https://www.naturalearthdata.com/). For a world map, we
download the low resolution [1:110m Admin 0 -
Countries](https://www.naturalearthdata.com/downloads/110m-cultural-vectors/)
and unzip it.

### Load and Filter EM-DAT

Let us load EM-DAT and filter it to make a global map of Earthquake
disasters between 2000 and 2023. We calculate the number of unique
identifiers (`DisNo.`) per country (`ISO`). We refer to the standard
`ISO` column instead of the `Country` column of the [EM-DAT Public
Table](https://doc.emdat.be/docs/data-structure-and-content/emdat-public-table/)
to be able to make a join with the country shapefile.

    # modify file name or path as needed
    df <- read_excel("data/260430_emdat_archive.xlsx", guess_max = Inf)

    ## Warning: `guess_max` is a very large value, setting to `21474836` to avoid exhausting memory

    eq_cnt <- df |>
      filter(
        `Disaster Type` == "Earthquake",
        `Start Year` >= 2000,
        `Start Year` <= 2023
      ) |>
      count(ISO, name = "Earthquake Count")

    eq_cnt

    ## # A tibble: 91 × 2
    ##    ISO   `Earthquake Count`
    ##    <chr>              <int>
    ##  1 AFG                   20
    ##  2 ALB                    4
    ##  3 ARG                    2
    ##  4 ASM                    1
    ##  5 AZE                    3
    ##  6 BDI                    1
    ##  7 BGD                    5
    ##  8 BGR                    2
    ##  9 BIH                    1
    ## 10 BRA                    1
    ## # ℹ 81 more rows

### Load the Country Shapefile

We use the
[`st_read`](https://r-spatial.github.io/sf/reference/st_read.html)
function to load the country shapefile and parse it into an `sf` object.
An `sf` object is similar to a `data.frame`, except that it has a
geometry column.

We provide the `dsn` argument, which is either a file name if located in
the same directory as the running script, or a relative or absolute
path, if not. In our case the shapefile with the `.shp` extension is
located in the `ne_110m_admin_0_countries` folder.

Since the object contains 168 attribute columns, we only keep the one we
are interested in, i.e., `ISO_A3`. The `geometry` column is *sticky*:
`sf` keeps it automatically through a `select`, so it does not need to
be named.

> **Note**: We display `sf` objects with
> [`print`](https://r-spatial.github.io/sf/reference/print.html)
> throughout this tutorial. This gives the standard `sf` summary,
> reporting the number of features, the geometry type, the bounding box,
> and the coordinate reference system, all of which are worth checking
> after loading spatial data.

    ne_adm0 <- st_read(
      "data/ne_110m_admin_0_countries/ne_110m_admin_0_countries.shp", # <-- Change path if necessary
      quiet = TRUE
    )

    ne_adm0 <- ne_adm0 |> select(ISO_A3)
    print(ne_adm0)

    ## Simple feature collection with 177 features and 1 field
    ## Geometry type: MULTIPOLYGON
    ## Dimension:     XY
    ## Bounding box:  xmin: -180 ymin: -90 xmax: 180 ymax: 83.64513
    ## Geodetic CRS:  WGS 84
    ## First 10 features:
    ##    ISO_A3                       geometry
    ## 1     FJI MULTIPOLYGON (((180 -16.067...
    ## 2     TZA MULTIPOLYGON (((33.90371 -0...
    ## 3     ESH MULTIPOLYGON (((-8.66559 27...
    ## 4     CAN MULTIPOLYGON (((-122.84 49,...
    ## 5     USA MULTIPOLYGON (((-122.84 49,...
    ## 6     KAZ MULTIPOLYGON (((87.35997 49...
    ## 7     UZB MULTIPOLYGON (((55.96819 41...
    ## 8     PNG MULTIPOLYGON (((141.0002 -2...
    ## 9     IDN MULTIPOLYGON (((141.0002 -2...
    ## 10    ARG MULTIPOLYGON (((-68.63401 -...

> **Important**: Above, some geometries do not have a valid ISO code and
> are coded `-99` instead. Below, you will see that some ISO in EM-DAT
> are not matched with a geometry. Beyond this basic tutorial, we advise
> to carefully evaluate these correspondences and non-correspondences
> between ISO codes and to read the [EM-DAT Documentation about ISO
> codes and Spatial Information in
> general](https://doc.emdat.be/docs/data-structure-and-content/spatial-information/).

### Join the Two Datasets

Let us merge the two datasets with a full join, using the
[`full_join`](https://dplyr.tidyverse.org/reference/mutate-joins.html)
function. We prefer a full join to keep the geometries of countries for
which EM-DAT has no records.

> **Note**: The join keys have different names in the two tables, so we
> pair them with
> [`join_by`](https://dplyr.tidyverse.org/reference/join_by.html).
> Starting the pipe from `ne_adm0` matters: the result keeps the `sf`
> class, and stays plottable as a map.

    eq_ctn_w_geom <- ne_adm0 |>
      full_join(eq_cnt, by = join_by(ISO_A3 == ISO))

    print(eq_ctn_w_geom)

    ## Simple feature collection with 190 features and 2 fields (with 13 geometries empty)
    ## Geometry type: MULTIPOLYGON
    ## Dimension:     XY
    ## Bounding box:  xmin: -180 ymin: -90 xmax: 180 ymax: 83.64513
    ## Geodetic CRS:  WGS 84
    ## First 10 features:
    ##    ISO_A3 Earthquake Count                       geometry
    ## 1     FJI               NA MULTIPOLYGON (((180 -16.067...
    ## 2     TZA                6 MULTIPOLYGON (((33.90371 -0...
    ## 3     ESH               NA MULTIPOLYGON (((-8.66559 27...
    ## 4     CAN               NA MULTIPOLYGON (((-122.84 49,...
    ## 5     USA               10 MULTIPOLYGON (((-122.84 49,...
    ## 6     KAZ                1 MULTIPOLYGON (((87.35997 49...
    ## 7     UZB                1 MULTIPOLYGON (((55.96819 41...
    ## 8     PNG               11 MULTIPOLYGON (((141.0002 -2...
    ## 9     IDN               76 MULTIPOLYGON (((141.0002 -2...
    ## 10    ARG                2 MULTIPOLYGON (((-68.63401 -...

### Make the Map

To make the map, we use `ggplot2` together with the
[`geom_sf`](https://ggplot2.tidyverse.org/reference/ggsf.html) layer,
which understands the geometry column of an `sf` object and picks a
sensible map projection automatically.

We map the `Earthquake Count` column to the `fill` aesthetic, and use
[`scale_fill_distiller`](https://ggplot2.tidyverse.org/reference/scale_brewer.html)
to apply a sequential `Reds` colour palette. Countries without records
are drawn in grey via the `na.value` argument.

    ggplot(eq_ctn_w_geom) +
      geom_sf(aes(fill = `Earthquake Count`), colour = "white", linewidth = 0.1) +
      coord_sf(crs = 'EPSG:8857') + # Equal Earth (Greewnich) projection
      scale_fill_distiller(
        palette = "Reds",
        direction = 1,
        na.value = "grey",
        name = "Nb. of Events"
      ) +
      labs(
        title = "Earthquake Occurrence per Country (2000-2023)",
        x = "Longitude",
        y = "Latitude",
        caption = "Sources: EM-DAT, Natural Earth.\nCRS: WGS 84 / Equal Earth Greenwich (EPSG:8857)"
      )

![](/home/watheletva/Projects/github.com/emdat/r_tutorials/preview/r_tutorial_2_making_maps_files/figure-markdown_strict/unnamed-chunk-5-1.png)

Additonnaly, we

- Apply a coordinate system projection
  ([EPSG:8857](https://epsg.io/8857)) retaining the relative sizes of
  areas using
  [`coord_sf`](https://ggplot2.tidyverse.org/reference/ggsf.html).
- Set various text labels (title, caption, axis title) using
  [`labs()`](https://ggplot2.tidyverse.org/reference/labs.html).

> **Note**: `ggplot2` uses the palettes from the
> [`RColorBrewer`](https://cran.r-project.org/web/packages/RColorBrewer/refman/RColorBrewer.html)
> package. Call `RColorBrewer::display.brewer.all()` in the R console to
> see the available palettes.

## Creating a Map at Admin Level 1

We can create a more detailed map using the `GADM Admin Units` column in
the [EM-DAT Public
Table](https://doc.emdat.be/docs/data-structure-and-content/emdat-public-table/).
This column contains the identifiers of administrative units of level 1
or 2 as defined by the [Database of Global Administrative Areas (GADM),
version 4.1](https://gadm.org/), for countries impacted by
non-biological natural hazards.

> **Note**: EM-DAT also carries a legacy `Admin Units` column referring
> to the Global Administrative Unit Layer (GAUL). GAUL is no longer
> supported, and new work should use the `GADM Admin Units` column shown
> here.

Similarly to the country map, we need a file containing the GADM
geometries. GADM publishes one geopackage per country, so we only
download [the Japanese
one](https://geodata.ucdavis.edu/gadm/gadm4.1/gpkg/gadm41_JPN.gpkg) (~33
MB), since this tutorial focuses on Japanese earthquake occurrence in
EM-DAT.

### Load the GADM Geopackage

The file is a geopackage `.gpkg` that contains multiple layers. Let us
first describe these layers with the
[`st_layers`](https://r-spatial.github.io/sf/reference/st_layers.html)
function.

    print(st_layers("data/gadm41_JPN.gpkg"))

    ## Driver: GPKG 
    ## Available layers:
    ##   layer_name geometry_type features fields crs_name
    ## 1  ADM_ADM_0 Multi Polygon        1      2   WGS 84
    ## 2  ADM_ADM_1 Multi Polygon       47     11   WGS 84
    ## 3  ADM_ADM_2 Multi Polygon     1811     13   WGS 84

- The `ADM_ADM_0` layer contains the country geometry.
- The `ADM_ADM_1` layer contains the 47 Japanese prefectures. This is
  the level we map here.
- The `ADM_ADM_2` layer contains the 1811 municipalities.

GADM ships a ready-made administrative level 1 layer, so we can load it
directly. Let us keep only the identifier `GID_1` and the name `NAME_1`.

    gadm_adm1 <- st_read("data/gadm41_JPN.gpkg", layer = "ADM_ADM_1", quiet = TRUE)

    gadm_adm1 <- gadm_adm1 |> select(GID_1, NAME_1)
    print(head(gadm_adm1))

    ## Simple feature collection with 6 features and 2 fields
    ## Geometry type: MULTIPOLYGON
    ## Dimension:     XY
    ## Bounding box:  xmin: 132.0129 ymin: 32.8975 xmax: 141.6847 ymax: 41.55579
    ## Geodetic CRS:  WGS 84
    ##     GID_1 NAME_1                           geom
    ## 1 JPN.1_1  Aichi MULTIPOLYGON (((137.0974 34...
    ## 2 JPN.2_1  Akita MULTIPOLYGON (((140.7084 38...
    ## 3 JPN.3_1 Aomori MULTIPOLYGON (((140.9563 40...
    ## 4 JPN.4_1  Chiba MULTIPOLYGON (((139.8242 34...
    ## 5 JPN.5_1  Ehime MULTIPOLYGON (((132.5619 32...
    ## 6 JPN.6_1  Fukui MULTIPOLYGON (((135.7774 35...

We will also generate a dictionary (as a vector of named values) to
retrieve the `GID_1` from the `GID_2`, at a later stage.

    gadm_adm2 <- st_read("data/gadm41_JPN.gpkg", layer = "ADM_ADM_2", quiet = TRUE)

    if (any(duplicated(gadm_adm2$GID_2))) {
      warning("Duplicated keys found in GID_2 identifiers")
    }

    # applying the GID_2 value as name for each corresponding value of GID_1
    gid_2to1 <- with(gadm_adm2, setNames(GID_1, GID_2))

### Filter EM-DAT Data

    df_jpn <- df |>
      filter(
        ISO == "JPN",
        `Disaster Type` == "Earthquake",
        `Start Year` >= 2000,
        `Start Year` <= 2023
      ) |>
      select(`DisNo.`, `GADM Admin Units`)

    df_jpn

    ## # A tibble: 29 × 2
    ##    DisNo.        `GADM Admin Units`                                                                           
    ##    <chr>         <chr>                                                                                        
    ##  1 2000-0428-JPN  <NA>                                                                                        
    ##  2 2019-0322-JPN "[{\"gid_1\":\"JPN.15_1\",\"migration_date\":\"2025-12-20\",\"migration_method\":\"jaccard1\…
    ##  3 2016-0121-JPN "[{\"gid_1\":\"JPN.21_1\",\"migration_date\":\"2025-12-20\",\"migration_method\":\"jaccard1\…
    ##  4 2016-0492-JPN  <NA>                                                                                        
    ##  5 2011-0082-JPN "[{\"gid_1\":\"JPN.10_1\",\"migration_date\":\"2025-12-20\",\"migration_method\":\"jaccard1\…
    ##  6 2018-0183-JPN "[{\"gid_1\":\"JPN.13_1\",\"migration_date\":\"2025-12-20\",\"migration_method\":\"jaccard1\…
    ##  7 2018-0330-JPN "[{\"gid_2\":\"JPN.12.11_1\",\"migration_date\":\"2025-12-20\",\"migration_method\":\"jaccar…
    ##  8 2016-0107-JPN "[{\"gid_1\":\"JPN.21_1\",\"migration_date\":\"2025-12-20\",\"migration_method\":\"jaccard1\…
    ##  9 2004-0532-JPN  <NA>                                                                                        
    ## 10 2008-0275-JPN  <NA>                                                                                        
    ## # ℹ 19 more rows

> **Note**: Some events are not geolocated at a finer administrative
> level and have a missing (`NA`) value.

### Convert Admin 2 units to Admin 1 units

We create an R function, `gadm_to_admin1`, to extract the administrative
level 1 identifiers from the `GADM Admin Units` column.

The `GADM Admin Units` column holds a JSON array whose entries provide
either a level 1 identifier (`gid_1`) or a level 2 identifier (`gid_2`).
GADM identifiers are *hierarchical strings*: the level 2 identifier
`JPN.19.68_2` is nested under the level 1 identifier `JPN.19_1`. We
could therefore derive the parent unit by trimming the string, with no
spatial lookup required.

Yet, it is still preferable to avoid string manipulation and rely on
relational matches in automated settings, using the dictionary
previously generated.

    #' Convert a GADM Admin Units JSON string to administrative level 1 identifiers.
    #' @param json_str A JSON string representing administrative areas, or NA.
    #' @return A character vector of unique GADM level 1 (GID_1) identifiers.
    gadm_to_admin1 <- function(json_str) {
      if (is.na(json_str)) {
        return(character(0))
      }
      entries <- fromJSON(json_str, simplifyVector = FALSE)
      ids <- vapply(
        entries,
        function(entry) {
          if (!is.null(entry$gid_1)) {
            return(entry$gid_1)
          } else if (!is.null(entry$gid_2)) {
            # dictionary lookup from the GID_2
            gid_1 <- gid_2to1[entry$gid_2]
            if (!is.na(gid_1)) {
              return(gid_1)
            }
          }
          # fail if nothing was returned
          stop(
            "Administrative code is missing from the provided data or could not be matched against referential."
          )
        },
        character(1)
      )
      # we remove duplicates from the collection
      return(unique(ids))
    }

We apply the function to all elements of the `GADM Admin Units` column.
Because each event may span several administrative units, the function
returns a vector of varying length, which we store in a *list column*
using [`lapply`](https://rdrr.io/r/base/lapply.html). At the end, we
remove the duplicated values with the R-base `unique` function. These
are possible because of multiple admin 2 units sharing the same admin 1
parent. Without this step, our counts would be invalid and thus
misrepresent how many events might have impacted a given administrative
unit.

> **Note**: A list column holds a whole vector in each cell, so it has
> no fixed width and cannot be shown as an ordinary table. Below we
> collapse each list into a single comma-separated string purely for
> display; `df_jpn` itself keeps the list column, which is what the next
> step needs.

    df_jpn <- df_jpn |>
      mutate(GID_1 = lapply(`GADM Admin Units`, gadm_to_admin1))

    # Collapse the list column to a string, for display only
    df_jpn |>
      select(`DisNo.`, GID_1) |>
      mutate(GID_1 = sapply(GID_1, paste, collapse = ", "))

    ## # A tibble: 29 × 2
    ##    DisNo.        GID_1                                                                                        
    ##    <chr>         <chr>                                                                                        
    ##  1 2000-0428-JPN ""                                                                                           
    ##  2 2019-0322-JPN "JPN.15_1, JPN.24_1, JPN.29_1, JPN.45_1"                                                     
    ##  3 2016-0121-JPN "JPN.21_1, JPN.25_1, JPN.34_1"                                                               
    ##  4 2016-0492-JPN ""                                                                                           
    ##  5 2011-0082-JPN "JPN.10_1, JPN.12_1, JPN.14_1, JPN.16_1, JPN.19_1, JPN.24_1, JPN.26_1, JPN.2_1, JPN.35_1, JP…
    ##  6 2018-0183-JPN "JPN.13_1, JPN.22_1, JPN.28_1, JPN.33_1"                                                     
    ##  7 2018-0330-JPN "JPN.12_1"                                                                                   
    ##  8 2016-0107-JPN "JPN.21_1"                                                                                   
    ##  9 2004-0532-JPN ""                                                                                           
    ## 10 2008-0275-JPN ""                                                                                           
    ## # ℹ 19 more rows

### Count Earthquakes per Admin 1 Units

This can be done by applying the
[`unnest_longer`](https://tidyr.tidyverse.org/reference/unnest_longer.html)
function on the new `GID_1` list column. The function adds one row per
identifier contained in each list. Then the counting can be performed
using the former `count` approach.

> **Note**: Events with no administrative unit hold an empty vector and
> are dropped by `unnest_longer`.

    count_per_adm1 <- df_jpn |>
      unnest_longer(GID_1) |>
      count(GID_1, name = "Earthquake Count")

    head(count_per_adm1)

    ## # A tibble: 6 × 2
    ##   GID_1    `Earthquake Count`
    ##   <chr>                 <int>
    ## 1 JPN.10_1                  2
    ## 2 JPN.11_1                  2
    ## 3 JPN.12_1                  3
    ## 4 JPN.13_1                  3
    ## 5 JPN.14_1                  2
    ## 6 JPN.15_1                  3

### Reprojecting Japan Admin 1 Units

In the previous case, applied a projection onto our geometries using the
`coord_sf`, in the `ggplot2` call. We can also apply the reprojection to
our geometries to keep it across multiple plots without the need to
reapply for each map. For Japan, an appropriate choice would be [WGS 84
/ UTM zone 54N (EPSG:32654)](https://epsg.io/32654).

    reproj_gadm_adm1 <- st_transform(gadm_adm1, 'EPSG:32654')

### Join the Two Datasets

Again, we can use a join to bring the two datasets together, here on the
shared `GID_1` column. We use a
[`left_join`](https://dplyr.tidyverse.org/reference/mutate-joins.html)
starting from the geometries, so that every prefecture is kept on the
map, including those never affected.

    gdf_jpn_adm1_merged <- reproj_gadm_adm1 |>
      left_join(count_per_adm1, by = "GID_1")

    print(gdf_jpn_adm1_merged)

    ## Simple feature collection with 47 features and 3 fields
    ## Geometry type: MULTIPOLYGON
    ## Dimension:     XY
    ## Bounding box:  xmin: -1351382 ymin: 2679183 xmax: 1825564 ymax: 5041455
    ## Projected CRS: WGS 84 / UTM zone 54N
    ## First 10 features:
    ##       GID_1    NAME_1 Earthquake Count                           geom
    ## 1   JPN.1_1     Aichi                1 MULTIPOLYGON (((142280.8 38...
    ## 2   JPN.2_1     Akita                4 MULTIPOLYGON (((474724.9 43...
    ## 3   JPN.3_1    Aomori                3 MULTIPOLYGON (((496280.5 44...
    ## 4   JPN.4_1     Chiba                2 MULTIPOLYGON (((392595.1 38...
    ## 5   JPN.5_1     Ehime                1 MULTIPOLYGON (((-290212.3 3...
    ## 6   JPN.6_1     Fukui                1 MULTIPOLYGON (((25316.77 39...
    ## 7   JPN.7_1   Fukuoka                2 MULTIPOLYGON (((-444910.4 3...
    ## 8   JPN.8_1 Fukushima                4 MULTIPOLYGON (((434572.3 40...
    ## 9   JPN.9_1      Gifu                1 MULTIPOLYGON (((106145.3 39...
    ## 10 JPN.10_1     Gunma                2 MULTIPOLYGON (((314947 3995...

### Make the Map

    ggplot(gdf_jpn_adm1_merged) +
      geom_sf(aes(fill = `Earthquake Count`), linewidth = 0.1) +
      scale_fill_distiller(
        palette = "YlOrRd", # alternative palette see: RColorBrewer::display.brewer.all()
        direction = 1,
        na.value = "grey",
        name = "Nb. of Events",
      ) +
      labs(
        title = "Earthquake Occurrence per Prefecture (Japan, 2000-2023)",
        x = "Longitude",
        y = "Latitude",
        caption = "Sources: EM-DAT, GADM.\nCRS: WGS 84 / UTM zone 54N (EPSG:32654)"
      )

![](/home/watheletva/Projects/github.com/emdat/r_tutorials/preview/r_tutorial_2_making_maps_files/figure-markdown_strict/unnamed-chunk-15-1.png)

We have just covered the basics on how to join the EM-DAT data with an
[`sf`](https://r-spatial.github.io/sf/) spatial object to make maps. To
delve further into your analyses, we encourage you to continue your
learning of [`sf`](https://r-spatial.github.io/sf/) and
[`ggplot2`](https://ggplot2.tidyverse.org/), or, in particular,
[`tmap`](https://r-tmap.github.io/tmap/) for more advanced map
customization, with the many resources available online. The book
[Geocomputation with R](https://r.geocompx.org/) is a good place to
start.

# Dependencies

The application requires R and the R packages `shiny`, `ggplot2`, `plotly`, `DT` and `htmltools`, including their normal package dependencies. Tested with R 4.5.1 and the locally installed package versions; a reproducible lockfile is not included, so behavior with other versions has not been verified.

Run `source("install_packages.R")` explicitly if packages are missing. The script uses the CRAN cloud mirror and needs an internet connection; the application itself does not install packages. Then use `shiny::runApp(".")` from this directory.

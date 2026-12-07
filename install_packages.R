# Run explicitly in an R session when you choose to install dependencies.
packages <- c("shiny", "ggplot2", "plotly", "DT", "htmltools", "htmltools")
missing <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) install.packages(missing, repos = "https://cloud.r-project.org")
message(if (length(missing)) "Installed missing packages. Restart R before launching." else "All required packages are available.")

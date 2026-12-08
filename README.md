![ESG Strategy Lab banner](assets/banner.svg)

# ESG Strategy Lab

ESG Strategy Lab is an interactive R Shiny application for exploring firm-level ESG scores and financial indicators. Use your own firm-year CSV to examine ESG trends, compare ESG and valuation profiles, and test a simple change in ESG scores.

## Dashboard preview

![ESG Strategy Lab with the Executive Overview tab open and no CSV uploaded](assets/dashboard-empty.png)

*The local Shiny app at startup, before a CSV is uploaded. The preview contains no research data or empirical results.*

## Research workflow

![Upload a firm-year CSV, validate the inputs, then filter by sector and year. The selection feeds the Executive Overview, ESG Strategic Matrix, Firm Clustering, and Scenario Analysis.](assets/workflow.svg)

## Dashboard modules

| Module | What you can explore |
| --- | --- |
| **Executive Overview** | Review firm and observation counts, mean ESG and valuation ratios, annual E/S/G trends, and the underlying filtered records. |
| **ESG Strategic Matrix** | Compare firm-level mean ESG scores and valuation ratios in four quadrants. Set your own cutoffs or use sample medians. Use a linear axis or a logarithmic valuation axis for positive ratios. |
| **Firm Clustering** | Choose the number of K-means clusters to explore groups of firms with similar E/S/G and valuation profiles. View the groups on the first two principal components. |
| **Scenario Analysis** | Apply a fixed point change to the selected ESG scores, constrain the adjusted scores to the chosen scale, and compare their mean with the baseline. |

## Run locally

Open R in the project directory and run:

```r
source("install_packages.R") # Optional: install missing packages
shiny::runApp(".")
```

The app uses **R**, **Shiny**, **ggplot2**, **Plotly**, **DT**, and **htmltools**. See the [dependency and environment notes](DEPENDENCIES.md).

## Data requirements

Upload an authorized UTF-8 CSV with one row per firm and year. Choose the score scale that matches all four ESG score columns (0–10 or 0–100). See the [CSV data specification](DATA_SPEC.md) for required fields, units, missing values, and validation rules.

The app starts with no data. It requires no personal paths or external research files. Shiny uses temporary files for uploads, so use a trusted local environment for sensitive data.

## Methods and limitations

The strategic matrix and clustering use firm-level means across selected years. Median cutoffs use complete firm profiles in the current matrix view. Logarithmic mode excludes non-positive firm-level valuation ratios from that view only. K-means uses standardized E, S, G, and valuation inputs. PCA is used only to project the groups into two dimensions for display. The scenario is an arithmetic change to ESG scores and does not predict financial outcomes.

Results depend on the definitions, quality, and coverage of the uploaded data. ESG scores can differ in meaning across providers. Document the valuation ratio and use compatible units. The legacy CSV field name `tobin_q` does not establish that the measure is Tobin's Q.

The Dashboard supports descriptive and exploratory analysis. Its outputs do not establish causality or constitute validated investment forecasts or investment advice. This release does not reproduce the original project's regression results.

## Release scope

This release includes no datasets, empirical charts, research paper, or model output. Confirm data permissions, attribution, and ownership before publishing. No software license is asserted pending that review.
